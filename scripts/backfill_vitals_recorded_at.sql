-- Backfill recorded_at on existing vitals rows, in case there was never
-- a DB-level default for this column and it's been NULL since the app
-- started writing to this table (see the FIX comment in
-- vitals.controller.js's createVitals for why recorded_at is now set
-- explicitly on every new insert).
--
-- If recorded_at already had a working DB default, this is a no-op
-- (WHERE recorded_at IS NULL will simply match nothing).
--
-- vitals has no created_at column (confirmed: "column created_at does
-- not exist", hint pointed at updated_at instead) — so backfilling from
-- updated_at is the closest available timestamp for existing rows.
--
-- Run this once against the database (e.g. via the Supabase SQL editor
-- or psql against DATABASE_URL).

UPDATE vitals
SET recorded_at = updated_at
WHERE recorded_at IS NULL;
