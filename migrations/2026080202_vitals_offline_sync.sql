-- Migration: 2026080202_vitals_offline_sync
-- Purpose:   Bring vitals up to the same shape as encounters/admissions/
--            emergency_registrations/icu_admissions so it can participate
--            in the Flutter app's offline sync engine (delta-pull via
--            updated_at, optimistic concurrency via version) — same
--            recipe as migrations/2026080201_encounters_offline_sync.sql.
--
-- Safe to run multiple times.
--
-- Run this against your Supabase/Postgres database BEFORE deploying the
-- updated backend — the new GET /api/vitals/changes endpoint will fail
-- without these columns.

BEGIN;

ALTER TABLE public.vitals
  ADD COLUMN IF NOT EXISTS updated_at timestamp with time zone DEFAULT now(),
  ADD COLUMN IF NOT EXISTS version integer DEFAULT 0;

UPDATE public.vitals
SET updated_at = COALESCE(updated_at, recorded_at, now())
WHERE updated_at IS NULL;

DROP TRIGGER IF EXISTS trg_vitals_updated ON public.vitals;
CREATE TRIGGER trg_vitals_updated
  BEFORE UPDATE ON public.vitals
  FOR EACH ROW EXECUTE FUNCTION public.fn_updated_at();

CREATE INDEX IF NOT EXISTS idx_vitals_updated_at
  ON public.vitals (updated_at, id);

COMMIT;
