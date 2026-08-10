-- Migration: 2026081001_notifications
-- Purpose: backs the new in-app notification bell + Notifications screen
-- (all roles). This is a per-user inbox, deliberately separate from the
-- existing public.alerts table:
--
--   - alerts is a broadcast clinical-safety log keyed to a patient/
--     encounter (severe incident, critical lab, ICU critical EWS,
--     immediate-triage), with its own acknowledge/escalate/resolve
--     workflow. Nothing reads it today.
--   - notifications is a personal inbox: one row per recipient, so
--     is_read is unambiguous per user. A "notify every nurse on duty"
--     event fans out into one row per matching profile at insert time
--     (see api/src/services/notifications.service.js) rather than one
--     shared row with shared read-state, which would let one nurse's
--     "mark as read" silently clear the badge for everyone else.
--
-- Some alert-generating code paths (incidents/lab/icu/emergency
-- controllers) now also call the notifications service alongside their
-- existing alerts insert, so alerts.id is kept as an optional link back
-- for "why was I notified" context — not a foreign key, since alerts
-- rows are never deleted but shouldn't block a notification from being
-- read/deleted independently.
--
-- Safe to run multiple times.

BEGIN;

DO $$ BEGIN
  CREATE TYPE public.notification_severity AS ENUM ('info', 'warning', 'critical');
EXCEPTION
  WHEN duplicate_object THEN NULL;
END $$;

CREATE TABLE IF NOT EXISTS public.notifications (
  id uuid DEFAULT extensions.uuid_generate_v4() PRIMARY KEY,
  recipient_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  type text NOT NULL,
  severity public.notification_severity NOT NULL DEFAULT 'info',
  title text NOT NULL,
  message text NOT NULL,
  -- Optional deep-link context so tapping a notification can open the
  -- record it's about. link is a client-side route hint (e.g.
  -- 'patient_detail'); related_id/related_type identify the record.
  link text,
  related_id uuid,
  related_type text,
  alert_id uuid,
  is_system_generated boolean NOT NULL DEFAULT true,
  triggered_by uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  is_read boolean NOT NULL DEFAULT false,
  read_at timestamp with time zone,
  created_at timestamp with time zone NOT NULL DEFAULT now()
);

-- Every list/unread-count query filters by recipient_id and usually
-- orders by created_at desc; the partial index on unread rows keeps the
-- bell's unread-count query (by far the highest-frequency one — it's
-- polled) cheap as the table grows.
CREATE INDEX IF NOT EXISTS idx_notifications_recipient_created
  ON public.notifications (recipient_id, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_notifications_recipient_unread
  ON public.notifications (recipient_id)
  WHERE is_read = false;

COMMIT;
