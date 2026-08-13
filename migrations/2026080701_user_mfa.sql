-- Migration: 2026080701_user_mfa
-- Purpose: dedicated MFA table, replacing the previous design that stored
-- TOTP secrets as rows in `system_config` under keys like
-- `mfa_secret_${userId}` — built with `req.user.id`, which doesn't exist
-- on the request object (see middleware/auth.js; the real field is
-- `req.user.userId`). Every MFA operation was therefore reading/writing
-- under the *literal* key `mfa_secret_temp_undefined` /
-- `mfa_secret_undefined` for every single user — a real cross-user
-- collision: two different accounts setting up MFA around the same time
-- would silently overwrite each other's secret, and any user could
-- potentially have their MFA checked against a stale secret left behind
-- by someone else's abandoned setup attempt.
--
-- This table scopes everything to `user_id` properly via a real FK.
--
-- Safe to run multiple times.

BEGIN;

CREATE TABLE IF NOT EXISTS public.user_mfa (
  user_id uuid PRIMARY KEY REFERENCES public.profiles(id) ON DELETE CASCADE,
  secret text,                          -- base32 TOTP secret (pending or active)
  is_enabled boolean NOT NULL DEFAULT false,
  -- SHA-256 hashes of one-time backup/recovery codes (never store plaintext).
  -- Each entry: { hash: string, used_at: timestamptz|null }
  backup_codes jsonb NOT NULL DEFAULT '[]'::jsonb,
  enabled_at timestamp with time zone,
  last_verified_at timestamp with time zone,
  failed_attempts integer NOT NULL DEFAULT 0,
  locked_until timestamp with time zone,
  version integer NOT NULL DEFAULT 0,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now()
);

DROP TRIGGER IF EXISTS trg_user_mfa_updated ON public.user_mfa;
CREATE TRIGGER trg_user_mfa_updated
  BEFORE UPDATE ON public.user_mfa
  FOR EACH ROW EXECUTE FUNCTION public.fn_updated_at();

-- One-time, best-effort migration of any pre-existing rows from the old
-- system_config hack, in case some users already went through the
-- (broken) old flow — this can only ever find rows under the literal
-- 'undefined' keys described above, but it costs nothing to include and
-- documents exactly why those keys look the way they do.
INSERT INTO public.user_mfa (user_id, secret, is_enabled)
SELECT p.id, sc.value, false
FROM public.system_config sc
JOIN public.profiles p ON sc.key = 'mfa_secret_' || p.id::text
ON CONFLICT (user_id) DO NOTHING;

DELETE FROM public.system_config WHERE key LIKE 'mfa_secret_%';

COMMIT;
