-- Migration: 2026071601_emergency_offline_sync
-- Purpose:   Bring emergency_registrations up to the same shape as
--            admissions/appointments/queue_entries so it can participate
--            in the Flutter app's offline sync engine (delta-pull via
--            updated_at, optimistic concurrency via version).
--
-- Safe to run multiple times — every statement is guarded with
-- IF NOT EXISTS / OR REPLACE / DROP...IF EXISTS so re-running this file
-- against a database that already has it applied is a no-op.
--
-- Run this against your Supabase/Postgres database (e.g. via the Supabase
-- SQL editor, or `psql "$DATABASE_URL" -f migrations/2026071601_emergency_offline_sync.sql`)
-- BEFORE deploying the updated backend — emergency.controller.js's
-- toRegistrationResponse doesn't currently read/return these columns, so
-- nothing breaks if you run this early, but the new
-- GET /api/emergency/changes endpoint will fail without them.

BEGIN;

-- 1. Add updated_at + version columns -----------------------------------
ALTER TABLE public.emergency_registrations
  ADD COLUMN IF NOT EXISTS updated_at timestamp with time zone DEFAULT now(),
  ADD COLUMN IF NOT EXISTS version integer DEFAULT 0;

-- Backfill existing rows so updated_at is never null for pre-existing data
-- (new rows already get the column default).
UPDATE public.emergency_registrations
SET updated_at = COALESCE(updated_at, created_at, now())
WHERE updated_at IS NULL;

-- 2. Attach the same fn_updated_at() trigger used by admissions/
--    appointments — bumps updated_at and version on every UPDATE.
--    (fn_updated_at() itself already exists in must_database.sql; this
--    migration only adds the trigger binding for this table.)
DROP TRIGGER IF EXISTS trg_emergency_registrations_updated ON public.emergency_registrations;
CREATE TRIGGER trg_emergency_registrations_updated
  BEFORE UPDATE ON public.emergency_registrations
  FOR EACH ROW EXECUTE FUNCTION public.fn_updated_at();

-- 3. Index to make the delta-pull query (ORDER BY updated_at, id) fast at
--    scale — mirrors the implicit primary-key-driven ordering admissions
--    already gets "for free" from being a smaller/newer table; emergency
--    departments generate a lot of rows quickly, so this is worth adding
--    explicitly.
CREATE INDEX IF NOT EXISTS idx_emergency_registrations_updated_at
  ON public.emergency_registrations (updated_at, id);

COMMIT;

-- ---------------------------------------------------------------------
-- NOT included in this migration (deliberately — see backend/README section
-- "Emergency offline sync" for the reasoning):
--
--   * resuscitation_records is NOT given updated_at/version here.
--     Resuscitation stays online-only for now — it's a fast-moving,
--     write-heavy, short-lived record during an active code, and isn't
--     something a clinician browses/edits while offline the way an ED
--     queue is. Extending offline sync to it later would follow the exact
--     same recipe as this file (add updated_at/version, attach
--     fn_updated_at(), add a matching Flutter LocalResuscitationRecords
--     table + sync adapter).
-- ---------------------------------------------------------------------
