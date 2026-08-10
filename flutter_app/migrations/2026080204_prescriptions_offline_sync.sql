-- Migration: 2026080204_prescriptions_offline_sync
-- Purpose:   Bring prescriptions up to the same shape as lab_orders so it
--            can eventually participate in the Flutter app's Drift-based
--            offline sync engine — same recipe as
--            migrations/2026080203_lab_orders_offline_sync.sql.
--
-- Scope note: this migration + GET /api/prescriptions/changes below make
-- the backend fully ready for a proper EntitySyncAdapter-based
-- PrescriptionSyncAdapter, same as LabOrderSyncAdapter. That adapter isn't
-- wired up yet because it requires a new LocalPrescriptions Drift table,
-- which needs `dart run build_runner build` to generate — not runnable in
-- the environment this pass was built in (no Flutter/Dart SDK, no
-- pubspec.yaml present in the uploaded project). In the meantime, the
-- Flutter side uses a lighter, non-Drift offline queue (see
-- data/local/prescription_offline_store.dart) that does NOT depend on
-- this migration. This migration exists so the *next* pass — someone
-- with the actual Flutter toolchain — can finish real Drift-table parity
-- without needing another backend change.
--
-- Safe to run multiple times.

BEGIN;

ALTER TABLE public.prescriptions
  ADD COLUMN IF NOT EXISTS updated_at timestamp with time zone DEFAULT now(),
  ADD COLUMN IF NOT EXISTS version integer DEFAULT 0;

UPDATE public.prescriptions
SET updated_at = COALESCE(updated_at, created_at, now())
WHERE updated_at IS NULL;

DROP TRIGGER IF EXISTS trg_prescriptions_updated ON public.prescriptions;
CREATE TRIGGER trg_prescriptions_updated
  BEFORE UPDATE ON public.prescriptions
  FOR EACH ROW EXECUTE FUNCTION public.fn_updated_at();

CREATE INDEX IF NOT EXISTS idx_prescriptions_updated_at
  ON public.prescriptions (updated_at, id);

COMMIT;
