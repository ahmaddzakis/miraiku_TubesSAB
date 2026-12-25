-- ============================================================================
-- MIRAIku — JLPT N5 Simulation History Table Migration (Format v2: /120)
-- File: supabase/migrations/20261215_simulation_history.sql
--
-- EXECUTION INSTRUCTIONS (RUN MANUALLY IN SUPABASE SQL EDITOR):
-- 1. Open Supabase Dashboard -> SQL Editor -> New Query.
-- 2. Paste the entire contents of this file and click "Run".
-- 3. Safe to re-run (fully idempotent: IF NOT EXISTS / ADD COLUMN IF NOT EXISTS).
--
-- PURPOSE:
-- - Stores structured JLPT N5 simulation history records supporting both
--   format v2 (60 questions, 20m + 40m, 120 max score = 50 + 70, pass 54)
--   and legacy v1 records (180 max score = 60 + 120, pass 80).
-- - Enforces strict per-user Row Level Security (`auth.uid() = user_id`).
-- - Keeps `public.delete_own_account()` atomic across all user tables.
-- ============================================================================

BEGIN;

-- ----------------------------------------------------------------------------
-- 1. CREATE TABLE (IDEMPOTENT)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.simulation_history (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  exam_id TEXT,
  format_version SMALLINT NOT NULL DEFAULT 2,
  completed_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  total_score SMALLINT NOT NULL DEFAULT 0,
  max_score SMALLINT NOT NULL DEFAULT 120,
  passing_score SMALLINT NOT NULL DEFAULT 54,
  is_passed BOOLEAN NOT NULL DEFAULT FALSE,
  part1_score SMALLINT NOT NULL DEFAULT 0,
  part1_max_score SMALLINT NOT NULL DEFAULT 50,
  part1_correct SMALLINT NOT NULL DEFAULT 0,
  part1_total SMALLINT NOT NULL DEFAULT 25,
  part2_score SMALLINT NOT NULL DEFAULT 0,
  part2_max_score SMALLINT NOT NULL DEFAULT 70,
  part2_correct SMALLINT NOT NULL DEFAULT 0,
  part2_total SMALLINT NOT NULL DEFAULT 35,
  time_spent_seconds INTEGER NOT NULL DEFAULT 0,
  part1_elapsed_seconds INTEGER,
  part2_elapsed_seconds INTEGER,
  question_ids JSONB,
  option_orders JSONB,
  user_answers JSONB,
  flagged_indices JSONB,
  type_breakdowns JSONB,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Ensure columns exist if an earlier table version was already created
ALTER TABLE public.simulation_history
  ADD COLUMN IF NOT EXISTS exam_id TEXT,
  ADD COLUMN IF NOT EXISTS format_version SMALLINT NOT NULL DEFAULT 2,
  ADD COLUMN IF NOT EXISTS completed_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  ADD COLUMN IF NOT EXISTS total_score SMALLINT NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS max_score SMALLINT NOT NULL DEFAULT 120,
  ADD COLUMN IF NOT EXISTS passing_score SMALLINT NOT NULL DEFAULT 54,
  ADD COLUMN IF NOT EXISTS is_passed BOOLEAN NOT NULL DEFAULT FALSE,
  ADD COLUMN IF NOT EXISTS part1_score SMALLINT NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS part1_max_score SMALLINT NOT NULL DEFAULT 50,
  ADD COLUMN IF NOT EXISTS part1_correct SMALLINT NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS part1_total SMALLINT NOT NULL DEFAULT 25,
  ADD COLUMN IF NOT EXISTS part2_score SMALLINT NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS part2_max_score SMALLINT NOT NULL DEFAULT 70,
  ADD COLUMN IF NOT EXISTS part2_correct SMALLINT NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS part2_total SMALLINT NOT NULL DEFAULT 35,
  ADD COLUMN IF NOT EXISTS time_spent_seconds INTEGER NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS part1_elapsed_seconds INTEGER,
  ADD COLUMN IF NOT EXISTS part2_elapsed_seconds INTEGER,
  ADD COLUMN IF NOT EXISTS question_ids JSONB,
  ADD COLUMN IF NOT EXISTS option_orders JSONB,
  ADD COLUMN IF NOT EXISTS user_answers JSONB,
  ADD COLUMN IF NOT EXISTS flagged_indices JSONB,
  ADD COLUMN IF NOT EXISTS type_breakdowns JSONB,
  ADD COLUMN IF NOT EXISTS created_at TIMESTAMPTZ NOT NULL DEFAULT NOW();

-- ----------------------------------------------------------------------------
-- 2. INDEXES
-- ----------------------------------------------------------------------------
CREATE INDEX IF NOT EXISTS idx_simulation_history_user_completed
  ON public.simulation_history (user_id, completed_at DESC);

-- ----------------------------------------------------------------------------
-- 3. ROW LEVEL SECURITY (STRICT PER-USER ACCESS)
-- ----------------------------------------------------------------------------
ALTER TABLE public.simulation_history ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "simulation_history_select_own"
  ON public.simulation_history;
CREATE POLICY "simulation_history_select_own"
  ON public.simulation_history
  FOR SELECT
  TO authenticated
  USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "simulation_history_insert_own"
  ON public.simulation_history;
CREATE POLICY "simulation_history_insert_own"
  ON public.simulation_history
  FOR INSERT
  TO authenticated
  WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "simulation_history_delete_own"
  ON public.simulation_history;
CREATE POLICY "simulation_history_delete_own"
  ON public.simulation_history
  FOR DELETE
  TO authenticated
  USING (auth.uid() = user_id);

-- ----------------------------------------------------------------------------
-- 4. UPDATE ATOMIC ACCOUNT DELETION RPC TO INCLUDE simulation_history
--    Preserves all exact steps from 20261128_delete_account_complete.sql
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.delete_own_account()
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, auth, storage
AS $$
DECLARE
  v_uid UUID := auth.uid();
BEGIN
  -- 1. Require authenticated caller from active JWT
  IF v_uid IS NULL THEN
    RAISE EXCEPTION 'AUTH_REQUIRED' USING ERRCODE = '42501';
  END IF;

  -- 2. Lock user's auth record to serialize concurrent requests
  PERFORM 1
  FROM auth.users
  WHERE id = v_uid
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'USER_NOT_FOUND' USING ERRCODE = 'P0002';
  END IF;

  -- 3. Remove JLPT N5 simulation history rows (if table exists)
  IF to_regclass('public.simulation_history') IS NOT NULL THEN
    EXECUTE 'DELETE FROM public.simulation_history WHERE user_id = $1'
      USING v_uid;
  END IF;

  -- 4. Remove Daily Omikuji claim history (if table exists)
  IF to_regclass('public.daily_omikuji_claims') IS NOT NULL THEN
    EXECUTE 'DELETE FROM public.daily_omikuji_claims WHERE user_id = $1'
      USING v_uid;
  END IF;

  -- 5. Remove unlocked/purchased avatar ownership records (if table exists)
  IF to_regclass('public.user_avatars') IS NOT NULL THEN
    EXECUTE 'DELETE FROM public.user_avatars WHERE user_id = $1'
      USING v_uid;
  END IF;

  -- 6. Safely remove or detach any uploaded avatar objects in storage.objects
  IF to_regclass('storage.objects') IS NOT NULL THEN
    BEGIN
      PERFORM set_config('storage.allow_delete_query', 'true', true);
      DELETE FROM storage.objects
      WHERE bucket_id = 'avatars'
        AND (
          owner = v_uid
          OR name LIKE v_uid::TEXT || '/%'
          OR name = v_uid::TEXT || '.jpg'
          OR name = v_uid::TEXT || '.png'
        );
    EXCEPTION WHEN OTHERS THEN
      NULL;
    END;

    BEGIN
      UPDATE storage.objects
      SET owner = NULL
      WHERE owner = v_uid;
    EXCEPTION WHEN OTHERS THEN
      NULL;
    END;
  END IF;

  -- 7. Remove Global Leaderboard / public profile row
  IF to_regclass('public.profiles') IS NOT NULL THEN
    DELETE FROM public.profiles
    WHERE id = v_uid;
  END IF;

  -- 8. Permanently delete the user from Supabase Auth
  DELETE FROM auth.users
  WHERE id = v_uid;
END;
$$;

REVOKE ALL ON FUNCTION public.delete_own_account() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.delete_own_account() TO authenticated;

NOTIFY pgrst, 'reload schema';

COMMIT;
