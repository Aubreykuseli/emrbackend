-- =====================================================================
-- MUSTTEACH EMR — Fix "permission denied for table X" errors
-- =====================================================================
-- ROOT CAUSE:
-- 53 of the 78 tables in this database (including `beds`, `orders`,
-- `stock_items`, `vaccines`, `ward_transfers`, and 49 others) were
-- created via raw SQL migrations rather than Supabase's dashboard table
-- editor. Postgres does NOT automatically grant privileges to the
-- `service_role` / `anon` / `authenticated` roles when a table is
-- created that way — someone has to GRANT explicitly. That grant was
-- only ever done for 25 of the 78 tables, so the backend's service-role
-- Supabase client can query those 25 fine but gets a flat Postgres
-- privilege error (NOT a row-level-security error — this happens
-- before RLS is even evaluated) on any of the other 53, including
-- `beds`.
--
-- WHAT THIS SCRIPT DOES:
-- 1. Grants full privileges on every EXISTING table/sequence in the
--    public schema to service_role, so every endpoint your Node API
--    calls with the service-role key works immediately — not just
--    `beds`, but every other table hitting this same bug that you
--    just haven't clicked into yet.
-- 2. Re-affirms ALTER DEFAULT PRIVILEGES so any table created from now
--    on (via SQL editor or migration) is automatically granted too,
--    preventing this exact bug from recurring for future tables.
-- 3. Is 100% idempotent — safe to run multiple times, safe to run even
--    though some tables already have these grants.
--
-- HOW TO RUN:
-- Supabase Dashboard -> SQL Editor -> paste this whole file -> Run.
-- No backend restart, no downtime, no data changes. Takes effect on
-- the very next request.
-- =====================================================================

-- Schema-level usage (idempotent; some of this already exists in your
-- dump, repeating it here is harmless).
GRANT USAGE ON SCHEMA public TO service_role;
GRANT USAGE ON SCHEMA public TO authenticated;
GRANT USAGE ON SCHEMA public TO anon;

-- The actual fix: grant on every table/sequence/function that exists
-- right now, regardless of when or how it was created.
GRANT ALL ON ALL TABLES IN SCHEMA public TO service_role;
GRANT ALL ON ALL SEQUENCES IN SCHEMA public TO service_role;
GRANT ALL ON ALL FUNCTIONS IN SCHEMA public TO service_role;

-- Future-proofing: make sure default privileges are set for whichever
-- role actually owns/creates new objects going forward (covers both
-- the Supabase-managed `postgres` role and, defensively, the current
-- session role in case migrations are ever run as a different user).
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public
  GRANT ALL ON TABLES TO service_role;
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public
  GRANT ALL ON SEQUENCES TO service_role;
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public
  GRANT ALL ON FUNCTIONS TO service_role;

ALTER DEFAULT PRIVILEGES IN SCHEMA public
  GRANT ALL ON TABLES TO service_role;
ALTER DEFAULT PRIVILEGES IN SCHEMA public
  GRANT ALL ON SEQUENCES TO service_role;
ALTER DEFAULT PRIVILEGES IN SCHEMA public
  GRANT ALL ON FUNCTIONS TO service_role;

-- Sanity check: run this SELECT after the GRANTs above to confirm no
-- table in the public schema is missing a service_role grant anymore.
-- Expect this to return zero rows.
SELECT t.table_name
FROM information_schema.tables t
WHERE t.table_schema = 'public'
  AND t.table_type = 'BASE TABLE'
  AND NOT EXISTS (
    SELECT 1
    FROM information_schema.role_table_grants g
    WHERE g.table_schema = t.table_schema
      AND g.table_name = t.table_name
      AND g.grantee = 'service_role'
  );
