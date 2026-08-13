-- Migration: 2026080201_encounters_offline_sync
-- Purpose:   Bring encounters up to the same shape as admissions/
--            appointments/queue_entries/emergency_registrations/
--            icu_admissions so it can participate in the Flutter app's
--            offline sync engine (delta-pull via updated_at, optimistic
--            concurrency via version) — same recipe as
--            migrations/2026071601_emergency_offline_sync.sql and
--            migrations/2026072001_icu_offline_sync.sql.
--
-- Safe to run multiple times — every statement is guarded with
-- IF NOT EXISTS / OR REPLACE / DROP...IF EXISTS so re-running this file
-- against a database that already has it applied is a no-op.
--
-- Run this against your Supabase/Postgres database (e.g. via the Supabase
-- SQL editor, or `psql "$DATABASE_URL" -f migrations/2026080201_encounters_offline_sync.sql`)
-- BEFORE deploying the updated backend — the new GET /api/encounters/changes
-- endpoint will fail without these columns.

BEGIN;

-- 1. Add updated_at + version columns -----------------------------------
ALTER TABLE public.encounters
  ADD COLUMN IF NOT EXISTS updated_at timestamp with time zone DEFAULT now(),
  ADD COLUMN IF NOT EXISTS version integer DEFAULT 0;

-- Backfill existing rows so updated_at is never null for pre-existing data
-- (new rows already get the column default).
UPDATE public.encounters
SET updated_at = COALESCE(updated_at, created_at, now())
WHERE updated_at IS NULL;

-- 2. Attach the same fn_updated_at() trigger used by admissions/
--    appointments/emergency_registrations — bumps updated_at and version
--    on every UPDATE. (fn_updated_at() itself already exists in
--    must_database.sql; this migration only adds the trigger binding for
--    this table.)
DROP TRIGGER IF EXISTS trg_encounters_updated ON public.encounters;
CREATE TRIGGER trg_encounters_updated
  BEFORE UPDATE ON public.encounters
  FOR EACH ROW EXECUTE FUNCTION public.fn_updated_at();

-- 3. Index to make the delta-pull query (ORDER BY updated_at, id) fast at
--    scale — same reasoning as idx_emergency_registrations_updated_at.
CREATE INDEX IF NOT EXISTS idx_encounters_updated_at
  ON public.encounters (updated_at, id);

COMMIT;
