-- Migration: 2026080901_password_reset_otp
-- Purpose: backs the new "forgot password" flow (email OTP, verified the
-- same way login's MFA step verifies a TOTP code — see mfa.controller.js's
-- validateMFAToken / migrations/2026080701_user_mfa.sql for the pattern
-- this mirrors: a short-lived pending token issued only after the code
-- checks out, with per-user attempt counting and a lockout window).
--
-- One row per user (upsert on every forgot-password request, same as
-- user_mfa) rather than one row per request, so a lockout persists across
-- repeated "resend code" taps instead of being reset by a fresh row.
--
-- Safe to run multiple times.

BEGIN;

CREATE TABLE IF NOT EXISTS public.password_reset_otps (
  user_id uuid PRIMARY KEY REFERENCES public.profiles(id) ON DELETE CASCADE,
  -- SHA-256 hash of the 6-digit code — never store the code itself.
  otp_hash text NOT NULL,
  expires_at timestamp with time zone NOT NULL,
  failed_attempts integer NOT NULL DEFAULT 0,
  locked_until timestamp with time zone,
  consumed_at timestamp with time zone,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone NOT NULL DEFAULT now()
);

DROP TRIGGER IF EXISTS trg_password_reset_otps_updated ON public.password_reset_otps;
CREATE TRIGGER trg_password_reset_otps_updated
  BEFORE UPDATE ON public.password_reset_otps
  FOR EACH ROW EXECUTE FUNCTION public.fn_updated_at();

COMMIT;
