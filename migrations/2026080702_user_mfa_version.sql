-- Migration: 2026080702_user_mfa_version
-- Purpose: user_mfa's trigger (trg_user_mfa_updated) uses the shared
-- fn_updated_at() function, which sets both `updated_at` and `version`
-- on every UPDATE (same optimistic-concurrency pattern as vitals,
-- encounters, prescriptions, etc. — see migrations/2026080202_vitals_
-- offline_sync.sql). The original 2026080701_user_mfa.sql migration
-- created the table without a `version` column, so any UPDATE to
-- user_mfa fails with: record "new" has no field "version".
--
-- Safe to run multiple times.

BEGIN;

ALTER TABLE public.user_mfa
  ADD COLUMN IF NOT EXISTS version integer NOT NULL DEFAULT 0;

COMMIT;
