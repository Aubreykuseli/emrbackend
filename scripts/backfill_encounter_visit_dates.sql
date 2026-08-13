-- Backfill visit_date on existing encounters.
--
-- createEncounter() never set visit_date on insert, so every encounter
-- created before this fix has visit_date = NULL. That's why the Reports
-- screen's Clinical Care > Encounters card (and the clinical dashboard's
-- "Patients Today" metric, the 7-day trend charts, and the
-- encounters_by_department distribution) all showed 0 despite real
-- encounters existing — every query that filters/groups on visit_date
-- was matching zero rows.
--
-- This is a one-time backfill for data created before the code fix.
-- New encounters will get visit_date set correctly going forward.
--
-- Run this once against the database (e.g. via the Supabase SQL editor
-- or psql against DATABASE_URL).

UPDATE encounters
SET visit_date = created_at::date
WHERE visit_date IS NULL;
