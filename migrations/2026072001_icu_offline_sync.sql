-- Migration: 2026072001_icu_offline_sync
-- Purpose:   Bring icu_admissions/icu_observations/infusion_records up to
--            the same shape as admissions/appointments/emergency_registrations
--            so ICU can participate in the Flutter app's offline sync
--            engine (delta-pull via updated_at, optimistic concurrency via
--            version) — same recipe as
--            migrations/2026071601_emergency_offline_sync.sql.
--
-- Safe to run multiple times — every statement is guarded with
-- IF NOT EXISTS / OR REPLACE / DROP...IF EXISTS.
--
-- Run this against your Supabase/Postgres database BEFORE deploying the
-- updated backend — the new GET /icu/admissions/changes,
-- GET /icu/observations/changes, and GET /icu/infusions/changes endpoints
-- will fail without these columns.

BEGIN;

-- 1. icu_admissions ------------------------------------------------------
ALTER TABLE public.icu_admissions
  ADD COLUMN IF NOT EXISTS updated_at timestamp with time zone DEFAULT now(),
  ADD COLUMN IF NOT EXISTS version integer DEFAULT 0;

UPDATE public.icu_admissions
SET updated_at = COALESCE(updated_at, admitted_at, now())
WHERE updated_at IS NULL;

DROP TRIGGER IF EXISTS trg_icu_admissions_updated ON public.icu_admissions;
CREATE TRIGGER trg_icu_admissions_updated
  BEFORE UPDATE ON public.icu_admissions
  FOR EACH ROW EXECUTE FUNCTION public.fn_updated_at();

CREATE INDEX IF NOT EXISTS idx_icu_admissions_updated_at
  ON public.icu_admissions (updated_at, id);

-- 2. icu_observations ------------------------------------------------------
-- Append-only flowsheet today (no update endpoint), but given
-- updated_at/version regardless — costs nothing now and means a future
-- "edit observation" endpoint doesn't need its own migration later.
ALTER TABLE public.icu_observations
  ADD COLUMN IF NOT EXISTS created_at timestamp with time zone DEFAULT now(),
  ADD COLUMN IF NOT EXISTS updated_at timestamp with time zone DEFAULT now(),
  ADD COLUMN IF NOT EXISTS version integer DEFAULT 0;

UPDATE public.icu_observations
SET created_at = COALESCE(created_at, observed_at, now()),
    updated_at = COALESCE(updated_at, observed_at, now())
WHERE created_at IS NULL OR updated_at IS NULL;

DROP TRIGGER IF EXISTS trg_icu_observations_updated ON public.icu_observations;
CREATE TRIGGER trg_icu_observations_updated
  BEFORE UPDATE ON public.icu_observations
  FOR EACH ROW EXECUTE FUNCTION public.fn_updated_at();

CREATE INDEX IF NOT EXISTS idx_icu_observations_updated_at
  ON public.icu_observations (updated_at, id);
CREATE INDEX IF NOT EXISTS idx_icu_observations_admission
  ON public.icu_observations (icu_admission_id, observed_at);

-- 3. infusion_records ------------------------------------------------------
-- Needs updated_at for real this time — stopInfusion is a genuine UPDATE
-- (started_at doesn't change, so ordering by it would miss stop-state
-- changes on delta pull).
ALTER TABLE public.infusion_records
  ADD COLUMN IF NOT EXISTS created_at timestamp with time zone DEFAULT now(),
  ADD COLUMN IF NOT EXISTS updated_at timestamp with time zone DEFAULT now(),
  ADD COLUMN IF NOT EXISTS version integer DEFAULT 0;

UPDATE public.infusion_records
SET created_at = COALESCE(created_at, started_at, now()),
    updated_at = COALESCE(updated_at, stopped_at, started_at, now())
WHERE created_at IS NULL OR updated_at IS NULL;

DROP TRIGGER IF EXISTS trg_infusion_records_updated ON public.infusion_records;
CREATE TRIGGER trg_infusion_records_updated
  BEFORE UPDATE ON public.infusion_records
  FOR EACH ROW EXECUTE FUNCTION public.fn_updated_at();

CREATE INDEX IF NOT EXISTS idx_infusion_records_updated_at
  ON public.infusion_records (updated_at, id);
CREATE INDEX IF NOT EXISTS idx_infusion_records_admission
  ON public.infusion_records (admission_id, started_at);

COMMIT;
