-- =====================================================================
-- MUSTTEACH EMR - Create interop_exports table (interoperability screen)
-- =====================================================================
-- WHY:
-- The interoperability screen's list (search/filter/sort/paginate) calls
-- GET /api/interop/exports, and every FHIR/HL7/MoH export action now logs
-- a row here (see interop.controller.js's logInteropExport helper). That
-- table doesn't exist yet - this script creates it.
--
-- This project creates tables via raw SQL run directly in the Supabase
-- SQL Editor rather than a migrations runner (see
-- scripts/fix_table_permissions.sql for why that matters: tables created
-- this way don't automatically get privileges for service_role/anon/
-- authenticated unless explicitly granted). This script grants them
-- explicitly so the backend's service-role Supabase client can use the
-- table immediately - no separate permissions-fix step required.
--
-- HOW TO RUN:
-- Supabase Dashboard -> SQL Editor -> paste this whole file -> Run.
-- Idempotent - safe to run more than once.
-- =====================================================================

-- 1. Enum types for type/status ----------------------------------------
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'interop_export_type') THEN
    CREATE TYPE public.interop_export_type AS ENUM ('moh', 'hl7', 'fhir');
  END IF;
END $$;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'interop_export_status') THEN
    CREATE TYPE public.interop_export_status AS ENUM ('pending', 'completed', 'failed');
  END IF;
END $$;

-- 2. interop_exports table ----------------------------------------------
CREATE TABLE IF NOT EXISTS public.interop_exports (
    id uuid DEFAULT gen_random_uuid() NOT NULL PRIMARY KEY,
    type public.interop_export_type NOT NULL,
    status public.interop_export_status NOT NULL DEFAULT 'completed',
    -- Free-text search field (query used, resource name, etc.) plus a
    -- human note; kept separate so the search box can match either
    -- without needing a full-text index.
    query text,
    notes text,
    patient_id uuid REFERENCES public.patients(id) ON DELETE SET NULL,
    -- Snapshot of what was exported / any error detail - optional, not
    -- shown in the list view but available via the record's detail
    -- dialog on the interoperability screen.
    payload jsonb,
    requested_by uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);

COMMENT ON TABLE public.interop_exports IS
  'Audit log / CRUD-managed record of interoperability exports (FHIR, HL7, MoH/DHIS2) driving the interoperability screen. Rows are written automatically by interop.controller.js export handlers, and can additionally be created/edited by data_manager+ and deleted by admins.';

CREATE INDEX IF NOT EXISTS idx_interop_exports_type ON public.interop_exports (type);
CREATE INDEX IF NOT EXISTS idx_interop_exports_status ON public.interop_exports (status);
CREATE INDEX IF NOT EXISTS idx_interop_exports_created_at ON public.interop_exports (created_at DESC);
CREATE INDEX IF NOT EXISTS idx_interop_exports_requested_by ON public.interop_exports (requested_by);
CREATE INDEX IF NOT EXISTS idx_interop_exports_patient_id ON public.interop_exports (patient_id);

-- 3. updated_at trigger ---------------------------------------------------
CREATE OR REPLACE FUNCTION public.set_interop_exports_updated_at()
RETURNS trigger AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_interop_exports_updated_at ON public.interop_exports;
CREATE TRIGGER trg_interop_exports_updated_at
  BEFORE UPDATE ON public.interop_exports
  FOR EACH ROW
  EXECUTE FUNCTION public.set_interop_exports_updated_at();

-- 4. Explicit grants ------------------------------------------------------
-- Same fix as scripts/fix_table_permissions.sql, applied directly to this
-- new table so it works immediately rather than hitting the
-- "permission denied for table interop_exports" bug that script
-- documents for every other raw-SQL-created table.
GRANT USAGE ON SCHEMA public TO service_role;
GRANT ALL ON public.interop_exports TO service_role;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO service_role;
