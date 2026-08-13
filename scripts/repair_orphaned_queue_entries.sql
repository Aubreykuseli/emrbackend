-- Repair script: backfill orphaned queue_entries.department_id
--
-- Root cause: POST /api/queue/checkin previously wrote
-- department_id = NULL whenever the caller didn't explicitly pass
-- departmentId, instead of falling back to the appointment's own
-- department. A queue entry with department_id = NULL can never match
-- GET /api/queue?dept=<id> (which always filters .eq('department_id', dept)),
-- so the patient silently vanishes from every department's queue view —
-- even though the Appointments tab still shows them as checked in,
-- because that comes from the appointments table, not queue_entries.
--
-- This has been fixed going forward (queue.controller.js now falls back
-- to appointments.department_id automatically). This script repairs rows
-- that were already written with the bug.

-- 1) See how many queue entries are currently orphaned (run this first):
select qe.id, qe.appointment_id, qe.patient_id, qe.status, qe.check_in_time,
       a.department_id as appointment_department_id
from queue_entries qe
join appointments a on a.id = qe.appointment_id
where qe.department_id is null;

-- 2) Backfill them from their appointment's department_id:
update queue_entries qe
set department_id = a.department_id
from appointments a
where qe.appointment_id = a.id
  and qe.department_id is null
  and a.department_id is not null;

-- 3) Confirm none remain (should return 0 rows, or only rows where the
--    appointment itself also has no department set — those need a
--    manual department assignment since there's nothing to backfill from):
select qe.id, qe.appointment_id, qe.patient_id, qe.status
from queue_entries qe
where qe.department_id is null;
