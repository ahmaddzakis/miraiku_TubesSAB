-- ============================================================================
-- MIRAIku — Daily Omikuji 00:00 UTC Day Boundary & Server Countdown Migration
-- File: supabase/migrations/20261129_daily_omikuji_utc.sql
--
-- PREREQUISITE / EXECUTION ORDER:
-- 1. Must be executed AFTER `supabase/migrations/20261126_daily_omikuji.sql`
--    and `supabase/migrations/20261127_xp_single_source_fix.sql`.
-- 2. Open Supabase Dashboard -> SQL Editor -> New Query.
-- 3. Paste the entire contents of this file and click "Run".
-- 4. Safe to re-run (idempotent).
--
-- WHAT THIS MIGRATION DOES:
-- 1. Switches the Daily Omikuji day boundary from `Asia/Jakarta` (UTC+7) to
--    `UTC` (`00:00:00 UTC`): `(NOW() AT TIME ZONE 'UTC')::DATE`.
-- 2. Safely migrates existing rows in `public.daily_omikuji_claims` by
--    recomputing `claim_date` from `created_at` (`TIMESTAMPTZ`) in UTC while
--    guarding against `UNIQUE (user_id, claim_date)` collisions so no existing
--    claim history or earned XP is lost.
-- 3. Extends `public.get_today_omikuji_status()` and `public.claim_daily_omikuji()`
--    responses with `server_now` and `next_reset_at` (ISO-8601 UTC timestamps)
--    so the client app can compute a tamper-proof `server_now` clock offset
--    for the Profile card's `00:00 UTC` countdown timer.
-- ============================================================================

BEGIN;

-- ----------------------------------------------------------------------------
-- 1. ENSURE TIMESTAMP COLUMN & SAFELY MIGRATE EXISTING `claim_date` TO UTC
-- ----------------------------------------------------------------------------
ALTER TABLE public.daily_omikuji_claims
  ADD COLUMN IF NOT EXISTS created_at TIMESTAMPTZ NOT NULL DEFAULT NOW();

DO $$
DECLARE
  v_row RECORD;
  v_utc_date DATE;
BEGIN
  FOR v_row IN
    SELECT id, user_id, claim_date, created_at
    FROM public.daily_omikuji_claims
    WHERE claim_date IS DISTINCT FROM (created_at AT TIME ZONE 'UTC')::DATE
    ORDER BY id ASC
  LOOP
    v_utc_date := (v_row.created_at AT TIME ZONE 'UTC')::DATE;

    -- Only shift claim_date to its UTC date if that (user_id, v_utc_date)
    -- slot is not already occupied by an earlier claim row.
    IF NOT EXISTS (
      SELECT 1
      FROM public.daily_omikuji_claims
      WHERE user_id = v_row.user_id
        AND claim_date = v_utc_date
        AND id <> v_row.id
    ) THEN
      UPDATE public.daily_omikuji_claims
      SET claim_date = v_utc_date
      WHERE id = v_row.id;
    END IF;
  END LOOP;
END;
$$;

-- ----------------------------------------------------------------------------
-- 2. READ-ONLY STATUS RPC: public.get_today_omikuji_status() (00:00 UTC)
--    Returns:
--    - server_date:   YYYY-MM-DD in UTC
--    - server_now:    ISO-8601 UTC timestamp (for client clock-offset calculation)
--    - next_reset_at: ISO-8601 UTC timestamp of the next 00:00:00 UTC reset
--    - claimed:       boolean
--    - tier:          'daikichi' | 'chukichi' | 'shokichi' | 'suekichi' | null
--    - xp_awarded:    integer (0 if unclaimed)
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.get_today_omikuji_status()
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, auth
AS $$
DECLARE
  v_uid UUID := auth.uid();
  v_now TIMESTAMPTZ := NOW();
  v_today DATE := (v_now AT TIME ZONE 'UTC')::DATE;
  v_next_reset TIMESTAMPTZ := ((v_today + 1)::TIMESTAMP AT TIME ZONE 'UTC');
  v_server_now_iso TEXT := to_char(v_now AT TIME ZONE 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"');
  v_next_reset_iso TEXT := to_char(v_next_reset AT TIME ZONE 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS"Z"');
  v_claim public.daily_omikuji_claims%ROWTYPE;
BEGIN
  IF v_uid IS NULL THEN
    RAISE EXCEPTION 'AUTH_REQUIRED' USING ERRCODE = '42501';
  END IF;

  SELECT *
  INTO v_claim
  FROM public.daily_omikuji_claims
  WHERE user_id = v_uid
    AND claim_date = v_today;

  IF FOUND THEN
    RETURN jsonb_build_object(
      'server_date', v_today::TEXT,
      'server_now', v_server_now_iso,
      'next_reset_at', v_next_reset_iso,
      'claimed', TRUE,
      'tier', v_claim.tier,
      'xp_awarded', v_claim.xp_awarded
    );
  END IF;

  RETURN jsonb_build_object(
    'server_date', v_today::TEXT,
    'server_now', v_server_now_iso,
    'next_reset_at', v_next_reset_iso,
    'claimed', FALSE,
    'tier', NULL,
    'xp_awarded', 0
  );
END;
$$;

REVOKE ALL ON FUNCTION public.get_today_omikuji_status() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_today_omikuji_status() TO authenticated;

-- ----------------------------------------------------------------------------
-- 3. ATOMIC, IDEMPOTENT CLAIM RPC: public.claim_daily_omikuji() (00:00 UTC)
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.claim_daily_omikuji()
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, auth
AS $$
DECLARE
  v_uid UUID := auth.uid();
  v_now TIMESTAMPTZ := NOW();
  v_today DATE := (v_now AT TIME ZONE 'UTC')::DATE;
  v_next_reset TIMESTAMPTZ := ((v_today + 1)::TIMESTAMP AT TIME ZONE 'UTC');
  v_server_now_iso TEXT := to_char(v_now AT TIME ZONE 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"');
  v_next_reset_iso TEXT := to_char(v_next_reset AT TIME ZONE 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS"Z"');
  v_user_meta JSONB;
  v_profile_xp INTEGER;
  v_meta_xp INTEGER;
  v_current_xp INTEGER;
  v_new_xp INTEGER;
  v_existing public.daily_omikuji_claims%ROWTYPE;
  v_roll INTEGER;
  v_tier TEXT;
  v_xp_awarded INTEGER;
  v_inserted_id BIGINT;
BEGIN
  -- 1. Require authenticated caller
  IF v_uid IS NULL THEN
    RAISE EXCEPTION 'AUTH_REQUIRED' USING ERRCODE = '42501';
  END IF;

  -- 2. Lock auth.users and public.profiles rows to serialize concurrent requests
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

  -- Resolve authoritative XP from public.profiles.gm_xp (falling back to
  -- auth.users metadata only if profiles.gm_xp is NULL or uninitialized at 0)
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

  -- 3. Idempotency check: if already claimed on this UTC date, return same result with NO extra XP
  SELECT *
  INTO v_existing
  FROM public.daily_omikuji_claims
  WHERE user_id = v_uid
    AND claim_date = v_today;

  IF FOUND THEN
    RETURN jsonb_build_object(
      'claim_date', v_existing.claim_date::TEXT,
      'server_now', v_server_now_iso,
      'next_reset_at', v_next_reset_iso,
      'tier', v_existing.tier,
      'xp_awarded', v_existing.xp_awarded,
      'new_xp', v_current_xp,
      'already_claimed', TRUE
    );
  END IF;

  -- 4. Server-side fair 8-slice weighted draw (0..7)
  --    0       -> daikichi (1/8 = 12.5%, +100 XP)
  --    1, 2    -> chukichi (2/8 = 25.0%, +85 XP)
  --    3, 4    -> shokichi (2/8 = 25.0%, +70 XP)
  --    5, 6, 7 -> suekichi (3/8 = 37.5%, +50 XP)
  v_roll := FLOOR(RANDOM() * 8)::INTEGER;
  IF v_roll = 0 THEN
    v_tier := 'daikichi';
    v_xp_awarded := 100;
  ELSIF v_roll IN (1, 2) THEN
    v_tier := 'chukichi';
    v_xp_awarded := 85;
  ELSIF v_roll IN (3, 4) THEN
    v_tier := 'shokichi';
    v_xp_awarded := 70;
  ELSE
    v_tier := 'suekichi';
    v_xp_awarded := 50;
  END IF;

  -- 5. Insert claim atomically (UNIQUE constraint guards any concurrent race)
  INSERT INTO public.daily_omikuji_claims (user_id, claim_date, tier, xp_awarded, created_at)
  VALUES (v_uid, v_today, v_tier, v_xp_awarded, v_now)
  ON CONFLICT (user_id, claim_date) DO NOTHING
  RETURNING id INTO v_inserted_id;

  IF v_inserted_id IS NULL THEN
    SELECT *
    INTO v_existing
    FROM public.daily_omikuji_claims
    WHERE user_id = v_uid
      AND claim_date = v_today;

    RETURN jsonb_build_object(
      'claim_date', COALESCE(v_existing.claim_date, v_today)::TEXT,
      'server_now', v_server_now_iso,
      'next_reset_at', v_next_reset_iso,
      'tier', COALESCE(v_existing.tier, v_tier),
      'xp_awarded', COALESCE(v_existing.xp_awarded, 0),
      'new_xp', v_current_xp,
      'already_claimed', TRUE
    );
  END IF;

  -- 6. Award XP atomically to BOTH public.profiles and auth.users metadata
  v_new_xp := v_current_xp + v_xp_awarded;

  UPDATE public.profiles
  SET gm_xp = v_new_xp
  WHERE id = v_uid;

  UPDATE auth.users
  SET raw_user_meta_data =
    jsonb_set(
      jsonb_set(
        COALESCE(raw_user_meta_data, '{}'::JSONB),
        '{gm_xp}',
        to_jsonb(v_new_xp),
        TRUE
      ),
      '{gm_last_daily_claim}',
      to_jsonb(v_today::TEXT),
      TRUE
    )
  WHERE id = v_uid;

  RETURN jsonb_build_object(
    'claim_date', v_today::TEXT,
    'server_now', v_server_now_iso,
    'next_reset_at', v_next_reset_iso,
    'tier', v_tier,
    'xp_awarded', v_xp_awarded,
    'new_xp', v_new_xp,
    'already_claimed', FALSE
  );
END;
$$;

REVOKE ALL ON FUNCTION public.claim_daily_omikuji() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.claim_daily_omikuji() TO authenticated;

COMMIT;
