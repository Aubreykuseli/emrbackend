-- Migration: 2026080901_billing_adjustments
-- Purpose:   billing.controller.js's addAdjustment endpoint has always
--            written to a `billing_adjustments` table that does not exist
--            anywhere in must_database.sql — every call 500'd outright.
--            It currently returns an honest 503 instead (see the billing
--            screen work earlier in this project). This migration adds
--            the missing table so that endpoint can be wired up for real:
--            a credit/debit adjustment against an invoice's total_amount,
--            separate from a payment (a payment is money that changed
--            hands; an adjustment corrects what's owed — a billing error,
--            a goodwill credit, a late fee, a partial waiver).
--
--            'waiver' adjustments additionally populate
--            invoices.waiver_approved_by / waiver_reason, which already
--            existed on the invoices table with nothing populating them.
--
-- Safe to run multiple times — every statement is guarded with
-- IF NOT EXISTS / DO $$ ... $$ blocks.
--
-- Run this against your Supabase/Postgres database BEFORE deploying the
-- updated backend — POST /api/billing/adjustments will fail without it.

BEGIN;

-- 1. adjustment_type enum ----------------------------------------------------
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'billing_adjustment_type') THEN
    CREATE TYPE public.billing_adjustment_type AS ENUM ('credit', 'debit', 'waiver');
  END IF;
END $$;

-- 2. billing_adjustments — new table ------------------------------------------
-- Mirrors payments' shape (immutable audit record — invoice_id/patient_id
-- denormalized for query convenience, no updated_at/version since these
-- are never edited in place, only ever added).
CREATE TABLE IF NOT EXISTS public.billing_adjustments (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL PRIMARY KEY,
    invoice_id uuid NOT NULL REFERENCES public.invoices(id) ON DELETE CASCADE,
    patient_id uuid REFERENCES public.patients(id),
    adjustment_type public.billing_adjustment_type NOT NULL,
    -- Always stored positive; adjustment_type determines the direction
    -- applied to invoices.total_amount (credit/waiver subtract, debit adds).
    amount numeric(12,2) NOT NULL CHECK (amount > 0),
    reason text,
    adjusted_by uuid REFERENCES public.profiles(id),
    created_at timestamp with time zone DEFAULT now() NOT NULL
);

ALTER TABLE public.billing_adjustments OWNER TO postgres;

CREATE INDEX IF NOT EXISTS idx_billing_adjustments_invoice
  ON public.billing_adjustments (invoice_id, created_at);

CREATE INDEX IF NOT EXISTS idx_billing_adjustments_patient
  ON public.billing_adjustments (patient_id, created_at);

COMMENT ON TABLE public.billing_adjustments IS
  'Credit/debit/waiver corrections to an invoice''s total_amount, distinct from payments (which record money actually received). Applied by billing.controller.js''s addAdjustment, which also updates invoices.total_amount and, for waivers, invoices.waiver_approved_by/waiver_reason.';
COMMENT ON COLUMN public.billing_adjustments.amount IS
  'Always positive — adjustment_type (credit/waiver vs debit) determines whether this was subtracted from or added to the invoice total, not the sign of this column.';

COMMIT;
