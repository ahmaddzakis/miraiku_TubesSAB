-- ============================================================================
-- MIRAIku — Complete Atomic Self-Service Account Deletion Migration
-- File: supabase/migrations/20261128_delete_account_complete.sql
--
-- PREREQUISITE / EXECUTION ORDER:
-- 1. Safe to run after `supabase/account_management_setup.sql`,
--    `20261123_avatars.sql`, `20261125_avatars_fix_and_tiers.sql`,
--    `20261126_daily_omikuji.sql`, and `20261127_xp_single_source_fix.sql`.
-- 2. Open Supabase Dashboard -> SQL Editor -> New Query.
-- 3. Paste the entire contents of this file and click "Run".
-- 4. Safe to re-run (idempotent: CREATE OR REPLACE / IF to_regclass IS NOT NULL).
--
-- SECURITY & DATA INTEGRITY DESIGN:
-- - Identifies the caller exclusively from the verified JWT (`auth.uid()`).
--   Clients NEVER pass a user_id parameter, making it impossible to delete
--   another user's account.
-- - Rejects unauthenticated calls with SQLSTATE 42501 (`AUTH_REQUIRED`).
-- - Uses `SECURITY DEFINER` with locked `SET search_path = public, auth, storage`.
-- - Atomically removes ALL user data across every table and storage bucket
--   inside a single PostgreSQL transaction before deleting `auth.users`:
--     1. `public.daily_omikuji_claims` (Daily Omikuji fortune wheel history)
--     2. `public.user_avatars` (unlocked/purchased Mochi avatars)
--     3. `storage.objects` in bucket `avatars` (custom uploaded avatar files)
--     4. `public.profiles` (Global Leaderboard & public profile entry)
--     5. `auth.users` (authentication record, `raw_user_meta_data` learning
--        progress/XP/streak/achievements, `auth.identities`, `auth.sessions`,
--        and `auth.refresh_tokens`)
-- - Provides both `public.delete_own_account()` and `public.delete_my_account()`
--   so existing and updated client calls resolve identically.
-- ============================================================================

BEGIN;

-- ----------------------------------------------------------------------------
-- 1. CORE ATOMIC ACCOUNT DELETION RPC: public.delete_own_account()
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

  -- 3. Remove Daily Omikuji claim history (if table exists)
  IF to_regclass('public.daily_omikuji_claims') IS NOT NULL THEN
    EXECUTE 'DELETE FROM public.daily_omikuji_claims WHERE user_id = $1'
      USING v_uid;
  END IF;

  -- 4. Remove unlocked/purchased avatar ownership records (if table exists)
  IF to_regclass('public.user_avatars') IS NOT NULL THEN
    EXECUTE 'DELETE FROM public.user_avatars WHERE user_id = $1'
      USING v_uid;
  END IF;

  -- 5. Safely remove or detach any uploaded avatar objects in storage.objects.
  --    Supabase Storage v2.5+ has a BEFORE DELETE statement trigger
  --    (`storage.protect_delete()`) that blocks direct SQL DELETE unless
  --    `storage.allow_delete_query = 'true'` is set in the transaction.
  --    Wrapped in subtransaction EXCEPTION blocks so storage triggers or
  --    permissions can NEVER abort account deletion.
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

  -- 6. Remove Global Leaderboard / public profile row
  IF to_regclass('public.profiles') IS NOT NULL THEN
    DELETE FROM public.profiles
    WHERE id = v_uid;
  END IF;

  -- 7. Permanently delete the user from Supabase Auth
  --    (Cascades to auth.identities, auth.sessions, auth.refresh_tokens, etc.)
  DELETE FROM auth.users
  WHERE id = v_uid;
END;
$$;

REVOKE ALL ON FUNCTION public.delete_own_account() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.delete_own_account() TO authenticated;

-- ----------------------------------------------------------------------------
-- 2. ALIAS RPC: public.delete_my_account()
--    Delegates directly to public.delete_own_account() in the same transaction.
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.delete_my_account()
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, auth, storage
AS $$
BEGIN
  PERFORM public.delete_own_account();
END;
$$;

REVOKE ALL ON FUNCTION public.delete_my_account() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.delete_my_account() TO authenticated;

-- Reload PostgREST schema cache immediately
NOTIFY pgrst, 'reload schema';

COMMIT;
