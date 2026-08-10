-- Migration: 2026072301_clinical_notes
-- Purpose:   Add the student/supervisor co-sign workflow to the EXISTING
--            clinical_notes table (created previously with
--            authored_by/co_signed_by/signed_at/is_amended columns and a
--            SOAP-style shape — subjective/objective/assessment/plan
--            etc). That table and its controller/routes already existed
--            before this migration; this does NOT recreate it. It adds
--            the columns needed for a real draft -> submit -> co-sign
--            state machine (the existing signNote endpoint let anyone
--            sign anything at any time, with no draft/final distinction
--            and no restriction on students co-signing their own note).
--
-- Safe to run multiple times — every statement is guarded with
-- IF NOT EXISTS / OR REPLACE / DROP...IF EXISTS.

BEGIN;

-- 1. clinical_notes — add the workflow columns ------------------------------
ALTER TABLE public.clinical_notes
  -- Snapshot of the author's role at write time. Existing rows get
  -- backfilled from profiles below; this determines whether a note goes
  -- through the mandatory co-sign gate (student) or is final on submit
  -- (every other role).
  ADD COLUMN IF NOT EXISTS author_role text,
  -- draft            -> only the author can see/edit it
  -- pending_cosign    -> student has submitted; awaiting supervisor
  -- cosigned          -> supervisor has co-signed a student note; final
  -- final             -> a non-student note, submitted, no co-sign needed
  ADD COLUMN IF NOT EXISTS status text NOT NULL DEFAULT 'final'
    CHECK (status IN ('draft', 'pending_cosign', 'cosigned', 'final')),
  -- The existing signNote endpoint had no comment field — separate from
  -- amendment_reason (which is for corrections, not approval feedback).
  ADD COLUMN IF NOT EXISTS cosign_comment text,
  -- Addendum chain — a cosigned/final note is never edited in place once
  -- submitted; a correction is a new note referencing the one it amends.
  ADD COLUMN IF NOT EXISTS amends_note_id uuid REFERENCES public.clinical_notes(id),
  ADD COLUMN IF NOT EXISTS submitted_at timestamp with time zone,
  ADD COLUMN IF NOT EXISTS updated_at timestamp with time zone DEFAULT now(),
  ADD COLUMN IF NOT EXISTS version integer DEFAULT 0;

-- Backfill author_role for existing rows from the author's current role
-- (best available signal — these rows predate the role-snapshot concept).
UPDATE public.clinical_notes cn
SET author_role = p.role
FROM public.profiles p
WHERE cn.authored_by = p.id AND cn.author_role IS NULL;

-- Existing rows predate the draft concept entirely — every row that
-- already exists was, in effect, final the moment it was created (the
-- old createNote endpoint had no draft state). Rows that were already
-- signed become 'cosigned' to preserve that they went through sign-off;
-- everything else stays 'final' (the column default).
UPDATE public.clinical_notes
SET status = 'cosigned'
WHERE status = 'final' AND signed_at IS NOT NULL;

UPDATE public.clinical_notes SET updated_at = COALESCE(updated_at, created_at, now()) WHERE updated_at IS NULL;

DROP TRIGGER IF EXISTS trg_clinical_notes_updated ON public.clinical_notes;
CREATE TRIGGER trg_clinical_notes_updated
  BEFORE UPDATE ON public.clinical_notes
  FOR EACH ROW EXECUTE FUNCTION public.fn_updated_at();

CREATE INDEX IF NOT EXISTS idx_clinical_notes_status ON public.clinical_notes (status);
CREATE INDEX IF NOT EXISTS idx_clinical_notes_author_status ON public.clinical_notes (authored_by, status);
CREATE INDEX IF NOT EXISTS idx_clinical_notes_updated_at ON public.clinical_notes (updated_at, id);

COMMENT ON COLUMN public.clinical_notes.author_role IS
  'Snapshot of profiles.role at write time — determines whether this note required a co-sign (student) or not. Does not change if the author''s role later changes.';
COMMENT ON COLUMN public.clinical_notes.status IS
  'draft -> pending_cosign -> cosigned (student path, mandatory co-sign) OR draft -> final (every other role, no co-sign step). Existing pre-migration rows are backfilled to final/cosigned since they predate the draft concept.';

-- 2. clinical_note_comments — new table --------------------------------------
-- Open comment thread on any note (not just student ones) — the co-sign
-- is the formal approval gate for students specifically; comments are a
-- free-form teaching/feedback channel on top, and don't block anything.
CREATE TABLE IF NOT EXISTS public.clinical_note_comments (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL PRIMARY KEY,
    note_id uuid NOT NULL REFERENCES public.clinical_notes(id) ON DELETE CASCADE,
    author_id uuid NOT NULL REFERENCES public.profiles(id),
    body text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);

ALTER TABLE public.clinical_note_comments OWNER TO postgres;

CREATE INDEX IF NOT EXISTS idx_clinical_note_comments_note ON public.clinical_note_comments (note_id, created_at);

COMMIT;
