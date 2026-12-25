-- ============================================================================
-- MIRAIku — XP Single-Source Synchronization & Avatar Purchase Persistence Fix
-- File: supabase/migrations/20261127_xp_single_source_fix.sql
--
-- PREREQUISITE / EXECUTION ORDER:
-- 1. Must be executed AFTER `supabase/account_management_setup.sql`,
--    `supabase/migrations/20261123_avatars.sql`, and
--    `supabase/migrations/20261125_avatars_fix_and_tiers.sql`.
-- 2. Open Supabase Dashboard -> SQL Editor -> New Query.
-- 3. Paste the entire contents of this file and click "Run".
-- 4. Safe to re-run (idempotent).
--
-- WHAT THIS MIGRATION FIXES:
-- 1. Extends `public.sync_profile_from_auth_metadata()` trigger so that when
--    `auth.users.raw_user_meta_data['gm_xp']` changes (e.g. lesson XP,
--    simulation ticket 100 XP, hearts, Streak Shield), `public.profiles.gm_xp`
--    is synchronized automatically. This eliminates drift between the two
--    tables and keeps Global Leaderboard XP accurate.
--    Note: Function is `SECURITY DEFINER`, so `current_user` is the function
--    owner (not `authenticated`/`anon`), preserving the direct-client tamper
--    guard in `trg_guard_profiles_protected_columns`.
-- 2. Backfills existing `public.profiles.gm_xp` rows from `auth.users` where
--    `auth.users` holds a valid non-negative numeric `gm_xp` that differs from
--    `public.profiles.gm_xp`.
-- 3. Updates `public.acquire_avatar(p_avatar_id)` to resolve `v_current_xp`
--    authoritatively from `public.profiles.gm_xp` (falling back to metadata
--    only when `profiles.gm_xp` is NULL or uninitialized at 0) instead of
--    `GREATEST(v_profile_xp, v_meta_xp)` which could resurrect spent XP.
-- ============================================================================

BEGIN;

-- ----------------------------------------------------------------------------
-- 1. SYNC display_name, avatar_url, AND gm_xp FROM auth.users -> public.profiles
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.sync_profile_from_auth_metadata()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_display_name TEXT;
  v_avatar_url TEXT;
  v_has_gm_xp BOOLEAN;
  v_gm_xp INTEGER;
BEGIN
  v_display_name := NULLIF(BTRIM(NEW.raw_user_meta_data ->> 'display_name'), '');
  v_avatar_url := COALESCE(NEW.raw_user_meta_data ->> 'avatar_url', '');
  v_has_gm_xp := (NEW.raw_user_meta_data ? 'gm_xp')
    AND ((NEW.raw_user_meta_data ->> 'gm_xp') ~ '^[0-9]+(\.[0-9]+)?$');
  v_gm_xp := CASE
    WHEN v_has_gm_xp THEN GREATEST(0, FLOOR((NEW.raw_user_meta_data ->> 'gm_xp')::NUMERIC)::INTEGER)
    ELSE NULL
  END;

  UPDATE public.profiles
  SET
    display_name = COALESCE(v_display_name, display_name),
    avatar_url = CASE
      WHEN NEW.raw_user_meta_data ? 'avatar_url' THEN v_avatar_url
      ELSE avatar_url
    END,
    gm_xp = CASE
      WHEN v_has_gm_xp THEN v_gm_xp
      ELSE gm_xp
    END
  WHERE id = NEW.id
    AND (
      display_name IS DISTINCT FROM COALESCE(v_display_name, display_name)
      OR (NEW.raw_user_meta_data ? 'avatar_url' AND avatar_url IS DISTINCT FROM v_avatar_url)
      OR (v_has_gm_xp AND gm_xp IS DISTINCT FROM v_gm_xp)
    );

  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_metadata_updated ON auth.users;
CREATE TRIGGER on_auth_user_metadata_updated
  AFTER UPDATE OF raw_user_meta_data ON auth.users
  FOR EACH ROW
  EXECUTE FUNCTION public.sync_profile_from_auth_metadata();

-- ----------------------------------------------------------------------------
-- 2. ONE-TIME BACKFILL: ALIGN public.profiles.gm_xp WITH auth.users METADATA
-- ----------------------------------------------------------------------------
UPDATE public.profiles AS p
SET gm_xp = GREATEST(0, FLOOR((u.raw_user_meta_data ->> 'gm_xp')::NUMERIC)::INTEGER)
FROM auth.users AS u
WHERE p.id = u.id
  AND (u.raw_user_meta_data ? 'gm_xp')
  AND ((u.raw_user_meta_data ->> 'gm_xp') ~ '^[0-9]+(\.[0-9]+)?$')
  AND p.gm_xp IS DISTINCT FROM GREATEST(0, FLOOR((u.raw_user_meta_data ->> 'gm_xp')::NUMERIC)::INTEGER);

-- ----------------------------------------------------------------------------
-- 3. UPDATE ATOMIC, IDEMPOTENT RPC: public.acquire_avatar(p_avatar_id TEXT)
--    Resolves authoritative XP from public.profiles.gm_xp without GREATEST()
--    resurrecting previously spent XP, then updates BOTH tables atomically.
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.acquire_avatar(p_avatar_id TEXT)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, auth
AS $$
DECLARE
  v_uid UUID := auth.uid();
  v_avatar public.avatars%ROWTYPE;
  v_user_meta JSONB;
  v_profile_xp INTEGER;
  v_meta_xp INTEGER;
  v_current_xp INTEGER;
  v_new_xp INTEGER;
  v_inserted_id TEXT;
  v_u1_stars INTEGER;
  v_u2_stars INTEGER;
  v_u3_stars INTEGER;
  v_u4_stars INTEGER;
  v_ach_mirai BOOLEAN;
BEGIN
  -- 1. Require authenticated caller
  IF v_uid IS NULL THEN
    RAISE EXCEPTION 'AUTH_REQUIRED' USING ERRCODE = '42501';
  END IF;

  -- 2. Validate avatar exists and is active (server-authoritative price & tier)
  SELECT *
  INTO v_avatar
  FROM public.avatars
  WHERE id = BTRIM(COALESCE(p_avatar_id, ''))
    AND is_active = TRUE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'AVATAR_NOT_FOUND' USING ERRCODE = 'P0002';
  END IF;

  -- 3. Lock user's auth record & profile row to prevent double-spend races
  SELECT COALESCE(raw_user_meta_data, '{}'::JSONB)
  INTO v_user_meta
  FROM auth.users
  WHERE id = v_uid
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'AUTH_REQUIRED' USING ERRCODE = '42501';
  END IF;

  SELECT gm_xp
  INTO v_profile_xp
  FROM public.profiles
  WHERE id = v_uid
  FOR UPDATE;

  -- Resolve authoritative XP from public.profiles.gm_xp.
  -- Fall back to auth.users metadata only if profiles.gm_xp is NULL or
  -- uninitialized (0 while metadata > 0) so spent XP is never resurrected.
  v_meta_xp := CASE
    WHEN (v_user_meta ->> 'gm_xp') ~ '^[0-9]+(\.[0-9]+)?$'
      THEN FLOOR((v_user_meta ->> 'gm_xp')::NUMERIC)::INTEGER
    ELSE NULL
  END;
  v_current_xp := GREATEST(
    0,
    CASE
      WHEN v_profile_xp IS NULL THEN COALESCE(v_meta_xp, 0)
      WHEN v_profile_xp = 0 AND COALESCE(v_meta_xp, 0) > 0 THEN v_meta_xp
      ELSE v_profile_xp
    END
  );

  -- 4. Idempotency check: if already owned, return cleanly WITHOUT deducting XP
  IF EXISTS (
    SELECT 1
    FROM public.user_avatars
    WHERE user_id = v_uid
      AND avatar_id = v_avatar.id
  ) THEN
    RETURN jsonb_build_object(
      'avatar_id', v_avatar.id,
      'new_xp', v_current_xp,
      'price_paid', 0,
      'already_owned', TRUE
    );
  END IF;

  -- 5. Special rule for 'mirai' tier: cannot be bought with XP; requires completing Unit 1–4
  IF v_avatar.tier = 'mirai' THEN
    v_u1_stars := CASE WHEN (v_user_meta ->> 'u1_test_stars') ~ '^[0-9]+(\.[0-9]+)?$' THEN FLOOR((v_user_meta ->> 'u1_test_stars')::NUMERIC)::INTEGER ELSE 0 END;
    v_u2_stars := CASE WHEN (v_user_meta ->> 'u2_test_stars') ~ '^[0-9]+(\.[0-9]+)?$' THEN FLOOR((v_user_meta ->> 'u2_test_stars')::NUMERIC)::INTEGER ELSE 0 END;
    v_u3_stars := CASE WHEN (v_user_meta ->> 'u3_test_stars') ~ '^[0-9]+(\.[0-9]+)?$' THEN FLOOR((v_user_meta ->> 'u3_test_stars')::NUMERIC)::INTEGER ELSE 0 END;
    v_u4_stars := CASE WHEN (v_user_meta ->> 'u4_test_stars') ~ '^[0-9]+(\.[0-9]+)?$' THEN FLOOR((v_user_meta ->> 'u4_test_stars')::NUMERIC)::INTEGER ELSE 0 END;
    v_ach_mirai := COALESCE((v_user_meta ->> 'ach_mirai')::BOOLEAN, FALSE);

    IF NOT (v_ach_mirai OR (v_u1_stars >= 1 AND v_u2_stars >= 1 AND v_u3_stars >= 1 AND v_u4_stars >= 1)) THEN
      RAISE EXCEPTION 'MIRAI_UNITS_INCOMPLETE' USING ERRCODE = 'P0001';
    END IF;
  END IF;

  -- 6. Verify sufficient XP balance against server catalog price (for XP-priced avatars)
  IF v_avatar.price_xp > 0 AND v_current_xp < v_avatar.price_xp THEN
    RAISE EXCEPTION 'INSUFFICIENT_XP:%:%', v_current_xp, v_avatar.price_xp
      USING ERRCODE = 'P0001';
  END IF;

  -- 7. Insert ownership (ON CONFLICT protects against any concurrent insert)
  INSERT INTO public.user_avatars (user_id, avatar_id)
  VALUES (v_uid, v_avatar.id)
  ON CONFLICT (user_id, avatar_id) DO NOTHING
  RETURNING avatar_id INTO v_inserted_id;

  IF v_inserted_id IS NULL THEN
    RETURN jsonb_build_object(
      'avatar_id', v_avatar.id,
      'new_xp', v_current_xp,
      'price_paid', 0,
      'already_owned', TRUE
    );
  END IF;

  -- 8. Deduct XP atomically and synchronize BOTH public.profiles and auth.users metadata
  v_new_xp := v_current_xp - v_avatar.price_xp;

  UPDATE public.profiles
  SET gm_xp = v_new_xp
  WHERE id = v_uid;

  UPDATE auth.users
  SET raw_user_meta_data = jsonb_set(
    COALESCE(raw_user_meta_data, '{}'::JSONB),
    '{gm_xp}',
    to_jsonb(v_new_xp),
    TRUE
  )
  WHERE id = v_uid;

  RETURN jsonb_build_object(
    'avatar_id', v_avatar.id,
    'new_xp', v_new_xp,
    'price_paid', v_avatar.price_xp,
    'already_owned', FALSE
  );
END;
$$;

REVOKE ALL ON FUNCTION public.acquire_avatar(TEXT) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.acquire_avatar(TEXT) TO authenticated;

COMMIT;
