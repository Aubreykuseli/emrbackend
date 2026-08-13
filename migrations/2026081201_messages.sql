-- Migration: 2026081201_messages
-- Purpose:   Enterprise internal messaging feature — every authenticated
--            staff member can message any other staff member 1:1 or in a
--            group, and admins (super_admin/system_admin/medical_director/
--            governance_officer — the same ADMIN_ROLES group used by the
--            notifications feature) can broadcast an announcement to
--            everyone, to a set of roles, or to a department.
--
--            Deliberately a separate feature from `notifications`:
--            notifications is a system-generated, read-only, per-user
--            event log (critical lab result, severe incident, etc).
--            Messages here is real two-way correspondence between people,
--            with its own inbox/thread UI. A broadcast is modeled as a
--            special read-only conversation so it shows up in the same
--            inbox instead of a second, parallel mailbox.
--
-- Safe to run multiple times — every statement is guarded with
-- IF NOT EXISTS / DO $$ ... $$ blocks.
--
-- Run this against your Supabase/Postgres database BEFORE deploying the
-- updated backend — every /api/messages/* route depends on these tables.

BEGIN;

-- 1. message_conversation_type enum ------------------------------------------
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'message_conversation_type') THEN
    CREATE TYPE public.message_conversation_type AS ENUM ('direct', 'group', 'broadcast');
  END IF;
END $$;

-- 2. message_conversations ----------------------------------------------------
-- One row per direct thread, group thread, or broadcast announcement.
-- `broadcast_audience` records how a broadcast's recipients were chosen
-- (role list / department / everyone) purely for admin-facing display —
-- the actual recipient set is frozen at send time as participant rows,
-- so a later role change never silently changes who can see an old
-- broadcast.
CREATE TABLE IF NOT EXISTS public.message_conversations (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL PRIMARY KEY,
    type public.message_conversation_type NOT NULL DEFAULT 'direct',
    title text,
    created_by uuid REFERENCES public.profiles(id),
    broadcast_audience jsonb,
    last_message_at timestamptz,
    last_message_preview text,
    created_at timestamptz DEFAULT now(),
    updated_at timestamptz DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_message_conversations_last_message
    ON public.message_conversations (last_message_at DESC);

-- 3. message_conversation_participants ----------------------------------------
-- membership + per-user read cursor (`last_read_at`). Unread count for a
-- conversation = count of messages with created_at > last_read_at (or all
-- messages, if last_read_at is null) from a sender other than the user.
CREATE TABLE IF NOT EXISTS public.message_conversation_participants (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL PRIMARY KEY,
    conversation_id uuid NOT NULL REFERENCES public.message_conversations(id) ON DELETE CASCADE,
    user_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    participant_role text NOT NULL DEFAULT 'member', -- 'owner' | 'member'
    last_read_at timestamptz,
    is_muted boolean DEFAULT false,
    joined_at timestamptz DEFAULT now(),
    left_at timestamptz,
    UNIQUE (conversation_id, user_id)
);

CREATE INDEX IF NOT EXISTS idx_message_participants_user
    ON public.message_conversation_participants (user_id);
CREATE INDEX IF NOT EXISTS idx_message_participants_conversation
    ON public.message_conversation_participants (conversation_id);

-- 4. messages ------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.messages (
    id uuid DEFAULT extensions.uuid_generate_v4() NOT NULL PRIMARY KEY,
    conversation_id uuid NOT NULL REFERENCES public.message_conversations(id) ON DELETE CASCADE,
    sender_id uuid REFERENCES public.profiles(id),
    body text NOT NULL,
    edited_at timestamptz,
    deleted_at timestamptz,
    deleted_by uuid REFERENCES public.profiles(id),
    created_at timestamptz DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_messages_conversation_created
    ON public.messages (conversation_id, created_at);
CREATE INDEX IF NOT EXISTS idx_messages_sender
    ON public.messages (sender_id);

COMMIT;
