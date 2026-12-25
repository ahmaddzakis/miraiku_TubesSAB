-- ============================================================================
-- MIRAIku Account Management — Supabase SQL Setup
-- Run this script once in Supabase Dashboard -> SQL Editor.
--
-- Includes:
-- 1. Automatic sync trigger: auth.users metadata (display_name, avatar_url)
--    -> public.profiles (so Edit Profile updates appear on Global Leaderboard)
-- 2. Secure RPC function: public.delete_own_account()
--    (enables two-step self-service account deletion from Settings > Delete Account)
-- ============================================================================

-- 1. SYNC display_name & avatar_url FROM auth.users TO public.profiles
CREATE OR REPLACE FUNCTION public.sync_profile_from_auth_metadata()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_display_name TEXT;
  v_avatar_url TEXT;
BEGIN
  v_display_name := NULLIF(BTRIM(NEW.raw_user_meta_data ->> 'display_name'), '');
  v_avatar_url := COALESCE(NEW.raw_user_meta_data ->> 'avatar_url', '');

  UPDATE public.profiles
  SET
    display_name = COALESCE(v_display_name, display_name),
    avatar_url = CASE
      WHEN NEW.raw_user_meta_data ? 'avatar_url' THEN v_avatar_url
      ELSE avatar_url
    END
  WHERE id = NEW.id;

  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_metadata_updated ON auth.users;
CREATE TRIGGER on_auth_user_metadata_updated
  AFTER UPDATE OF raw_user_meta_data ON auth.users
  FOR EACH ROW
  EXECUTE FUNCTION public.sync_profile_from_auth_metadata();

-- 2. SELF-SERVICE PERMANENT ACCOUNT DELETION RPC
CREATE OR REPLACE FUNCTION public.delete_own_account()
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, auth, storage
AS $$
DECLARE
  v_uid UUID := auth.uid();
BEGIN
  IF v_uid IS NULL THEN
    RAISE EXCEPTION 'AUTH_REQUIRED' USING ERRCODE = '42501';
  END IF;

  PERFORM 1
  FROM auth.users
  WHERE id = v_uid
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'USER_NOT_FOUND' USING ERRCODE = 'P0002';
  END IF;

  -- Remove Daily Omikuji claim history (if table exists)
  IF to_regclass('public.daily_omikuji_claims') IS NOT NULL THEN
    EXECUTE 'DELETE FROM public.daily_omikuji_claims WHERE user_id = $1'
      USING v_uid;
  END IF;

  -- Remove unlocked/purchased avatar ownership records (if table exists)
  IF to_regclass('public.user_avatars') IS NOT NULL THEN
    EXECUTE 'DELETE FROM public.user_avatars WHERE user_id = $1'
      USING v_uid;
  END IF;

  -- Safely remove or detach uploaded avatar objects owned by this user.
  -- Sets `storage.allow_delete_query = 'true'` for Supabase Storage v2.5+
  -- `storage.protect_delete()` trigger and wraps in EXCEPTION blocks so
  -- storage triggers never abort account deletion.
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

  -- Remove leaderboard / public profile row
  IF to_regclass('public.profiles') IS NOT NULL THEN
    DELETE FROM public.profiles
    WHERE id = v_uid;
  END IF;

  -- Permanently delete the user from Supabase Auth
  DELETE FROM auth.users
  WHERE id = v_uid;
END;
$$;

REVOKE ALL ON FUNCTION public.delete_own_account() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.delete_own_account() TO authenticated;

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

NOTIFY pgrst, 'reload schema';
