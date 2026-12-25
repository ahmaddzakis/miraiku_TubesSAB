-- ============================================================================
-- MIRAIku — Avatar Purchase XP Resolution Fix & 4-Tier Rarity System Migration
-- File: supabase/migrations/20261125_avatars_fix_and_tiers.sql
--
-- PREREQUISITE / EXECUTION ORDER:
-- 1. Must be executed AFTER `supabase/migrations/20261123_avatars.sql`.
-- 2. Open Supabase Dashboard -> SQL Editor -> New Query.
-- 3. Paste the entire contents of this file and click "Run".
-- 4. Safe to re-run (idempotent).
--
-- WHAT THIS MIGRATION DOES:
-- 1. Updates `public.avatars` to the 4-tier rarity system (`common`, `rare`,
--    `epic`, `mirai`) and new aligned pricing:
--    - common: free1.png (0 XP, Claim Free) & premium5.png (100 XP)
--    - rare:   premium3.png (250 XP)
--    - epic:   premium2.png (500 XP) & premium4.png (500 XP)
--    - mirai:  premium1.png (0 XP — Exclusive reward for completing all 4
--              Learning Path units / Mirai Achievement)
-- 2. Fixes `public.acquire_avatar(p_avatar_id)`:
--    - Resolves XP using `GREATEST(0, COALESCE(v_profile_xp, 0), COALESCE(v_meta_xp, 0))`
--      so default `0` in `public.profiles.gm_xp` never masks earned XP in `auth.users`.
--    - Enforces that `tier = 'mirai'` avatars can ONLY be acquired if the user
--      has completed all 4 Learning Path unit tests (`u1_test_stars`..`u4_test_stars` >= 1)
--      or already claimed `ach_mirai`.
-- ============================================================================

BEGIN;

-- ----------------------------------------------------------------------------
-- 1. UPDATE `public.avatars` TIER CHECK CONSTRAINT & DATA (4-TIER SYSTEM)
-- ----------------------------------------------------------------------------

DO $$
DECLARE
  v_con RECORD;
BEGIN
  FOR v_con IN
    SELECT conname
    FROM pg_constraint
    WHERE conrelid = 'public.avatars'::regclass
      AND contype = 'c'
      AND pg_get_constraintdef(oid) ILIKE '%tier%'
  LOOP
    EXECUTE format('ALTER TABLE public.avatars DROP CONSTRAINT IF EXISTS %I', v_con.conname);
  END LOOP;
END;
$$;

INSERT INTO public.avatars (
  id, name_id, name_en, tier, price_xp, asset_path, sort_order, is_active
) VALUES
  ('free1',    'Mochi Matcha', 'Matcha Mochi', 'common', 0,   'assets/images/free1.png',    1, TRUE),
  ('premium5', 'Mochi Onsen',  'Onsen Mochi',  'common', 100, 'assets/images/premium5.png', 2, TRUE),
  ('premium3', 'Mochi Emas',   'Gold Mochi',   'rare',   250, 'assets/images/premium3.png', 3, TRUE),
  ('premium2', 'Mochi Sakura', 'Sakura Mochi', 'epic',   500, 'assets/images/premium2.png', 4, TRUE),
  ('premium4', 'Mochi Ninja',  'Ninja Mochi',  'epic',   500, 'assets/images/premium4.png', 5, TRUE),
  ('premium1', 'Mochi Shogun', 'Shogun Mochi', 'mirai',  0,   'assets/images/premium1.png', 6, TRUE)
ON CONFLICT (id) DO UPDATE SET
  name_id    = EXCLUDED.name_id,
  name_en    = EXCLUDED.name_en,
  tier       = EXCLUDED.tier,
  price_xp   = EXCLUDED.price_xp,
  asset_path = EXCLUDED.asset_path,
  sort_order = EXCLUDED.sort_order,
  is_active  = EXCLUDED.is_active;

UPDATE public.avatars
SET tier = 'common'
WHERE tier NOT IN ('common', 'rare', 'epic', 'mirai');

ALTER TABLE public.avatars
  ADD CONSTRAINT avatars_tier_check
  CHECK (tier IN ('common', 'rare', 'epic', 'mirai'));

-- ----------------------------------------------------------------------------
-- 2. FIX ATOMIC, IDEMPOTENT RPC: public.acquire_avatar(p_avatar_id TEXT)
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

  -- Resolve authoritative current XP balance across BOTH auth.users metadata and public.profiles
  v_meta_xp := CASE
    WHEN (v_user_meta ->> 'gm_xp') ~ '^[0-9]+(\.[0-9]+)?$'
      THEN FLOOR((v_user_meta ->> 'gm_xp')::NUMERIC)::INTEGER
    ELSE 0
  END;
  v_current_xp := GREATEST(0, COALESCE(v_profile_xp, 0), COALESCE(v_meta_xp, 0));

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
