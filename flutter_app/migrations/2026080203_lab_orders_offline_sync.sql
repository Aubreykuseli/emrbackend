-- Migration: 2026080203_lab_orders_offline_sync
-- Purpose:   Bring lab_orders up to the same shape as encounters/vitals/
--            admissions so it can participate in the Flutter app's
--            offline sync engine — same recipe as
--            migrations/2026080202_vitals_offline_sync.sql.
--
-- Scope note: only lab_orders gets offline sync in this pass — lab_results
-- (entering/verifying a result) stays online-only, same design choice as
-- AdmissionRepositoryImpl's transferPatient/dischargePatient: a lab result
-- entry is a specialist action (usually performed by lab staff sitting at
-- a networked workstation, often alongside physical analyzer equipment)
-- rather than a bedside/ward action someone would need to do offline. If
-- that assumption turns out wrong in practice, lab_results can get the
-- same treatment later.
--
-- Safe to run multiple times.

BEGIN;

ALTER TABLE public.lab_orders
  ADD COLUMN IF NOT EXISTS updated_at timestamp with time zone DEFAULT now(),
  ADD COLUMN IF NOT EXISTS version integer DEFAULT 0;

UPDATE public.lab_orders
SET updated_at = COALESCE(updated_at, created_at, now())
WHERE updated_at IS NULL;

DROP TRIGGER IF EXISTS trg_lab_orders_updated ON public.lab_orders;
CREATE TRIGGER trg_lab_orders_updated
  BEFORE UPDATE ON public.lab_orders
  FOR EACH ROW EXECUTE FUNCTION public.fn_updated_at();

CREATE INDEX IF NOT EXISTS idx_lab_orders_updated_at
  ON public.lab_orders (updated_at, id);

COMMIT;
