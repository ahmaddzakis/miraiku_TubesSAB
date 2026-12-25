-- ============================================================================
-- MIRAIku — Login Email Status Lookup RPC Migration
-- File: supabase/migrations/20261130_get_email_status.sql
--
-- HOW TO RUN:
-- 1. Open Supabase Dashboard -> SQL Editor -> New Query.
-- 2. Paste the entire contents of this file and click "Run".
-- 3. Safe to re-run (idempotent: CREATE OR REPLACE FUNCTION).
--
-- PURPOSE & SECURITY DESIGN:
-- - Invoked by the client ONLY after `signInWithPassword` fails with
--   "Invalid login credentials", so the app can show a clear, actionable
--   dialog distinguishing between:
--     1. `'not_found'`   -> Email is not registered in `auth.users`.
--     2. `'password'`    -> Account has email/password credentials (including
--                           accounts linked to both email/password and Google).
--     3. `'google_only'` -> Account is registered exclusively via Google OAuth
--                           without an email/password identity.
-- - Uses `SECURITY DEFINER` with a locked `SET search_path = public` and
--   fully-qualified `auth.users` / `auth.identities` references.
-- - Returns ONLY one of the three status strings above; NEVER exposes user IDs,
--   timestamps, metadata, or raw provider details.
-- - Execution is revoked from `PUBLIC` and granted only to `anon` and
--   `authenticated`.
-- ============================================================================

BEGIN;

CREATE OR REPLACE FUNCTION public.get_email_status(p_email TEXT)
RETURNS TEXT
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_normalized_email TEXT := LOWER(BTRIM(COALESCE(p_email, '')));
  v_user_id UUID;
  v_has_encrypted_password BOOLEAN := FALSE;
  v_has_email_identity BOOLEAN := FALSE;
  v_has_google_identity BOOLEAN := FALSE;
BEGIN
  -- 1. Fast reject empty or malformed input without touching auth tables
  IF v_normalized_email = '' OR POSITION('@' IN v_normalized_email) <= 1 THEN
    RETURN 'not_found';
  END IF;

  -- 2. Look up active user by normalized email in auth.users
  SELECT
    u.id,
    (COALESCE(BTRIM(u.encrypted_password), '') <> '')
  INTO
    v_user_id,
    v_has_encrypted_password
  FROM auth.users AS u
  WHERE LOWER(BTRIM(u.email)) = v_normalized_email
    AND u.deleted_at IS NULL
  ORDER BY u.created_at ASC
  LIMIT 1;

  IF v_user_id IS NULL THEN
    RETURN 'not_found';
  END IF;

  -- 3. Inspect auth.identities for this user
  SELECT
    BOOL_OR(LOWER(i.provider) = 'email'),
    BOOL_OR(LOWER(i.provider) = 'google')
  INTO
    v_has_email_identity,
    v_has_google_identity
  FROM auth.identities AS i
  WHERE i.user_id = v_user_id;

  -- 4. If the user has an email identity or a non-empty encrypted_password
  --    (including accounts that have both email/password and Google), return 'password'
  IF COALESCE(v_has_email_identity, FALSE) OR COALESCE(v_has_encrypted_password, FALSE) THEN
    RETURN 'password';
  END IF;

  -- 5. If the user only has a Google identity, return 'google_only'
  IF COALESCE(v_has_google_identity, FALSE) THEN
    RETURN 'google_only';
  END IF;

  -- 6. Safe fallback for any other existing auth record
  RETURN 'password';
END;
$$;

REVOKE ALL ON FUNCTION public.get_email_status(TEXT) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.get_email_status(TEXT) TO anon, authenticated;

-- Reload PostgREST schema cache immediately
NOTIFY pgrst, 'reload schema';

COMMIT;
