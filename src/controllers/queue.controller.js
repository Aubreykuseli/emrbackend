const { createClient } = require('@supabase/supabase-js');
const { AppError, ConflictError, DatabaseError, asyncHandler } = require('../utils/errors');
const { checkMutation, recordMutation } = require('../utils/mutationLedger');

const supabase = createClient(
  process.env.SUPABASE_URL,
  process.env.SUPABASE_SERVICE_ROLE_KEY
);

/**
 * Queue Management Controller
 * Patient queue tracking, check-in, status updates
 *
 * FIX SUMMARY (7 bugs):
 *  1. appointment_id (undefined var) → appointmentId  [CRASH on every check-in]
 *  2. req.user.id → req.user.userId                   [CRASH — middleware sets userId, not id]
 *  3. checkin_time → check_in_time                    [DB column name]
 *  4. called_time  → called_at                        [DB column name]
 *  5. in_consultation_time → consultation_start        [DB column name]
 *  6. completed_time → consultation_end                [DB column name]
 *  7. updateQueueStatus wrote 'in_progress'/'fast_tracked' to appointments
 *     table — appointment_status enum doesn't include 'fast_tracked'.
 *     Corrected mapping: in_consultation→in_progress, fast_tracked→no appt update
 */

async function upsertQueueEntryForCheckIn({
  supabaseClient,
  appointmentId,
  patientId,
  departmentId,
  userId,
}) {
  const { data: existingRows, error: selectError } = await supabaseClient
    .from('queue_entries')
    .select('id')
    .eq('appointment_id', appointmentId)
    .limit(1);

  if (selectError) throw new AppError(selectError.message, 500);

  const payload = {
    appointment_id: appointmentId,
    patient_id: patientId,
    department_id: departmentId || null,
    status: 'waiting',
    check_in_time: new Date().toISOString(),
    triaged_by: userId,
  };

  if (existingRows && existingRows.length > 0) {
    const { data, error } = await supabaseClient
      .from('queue_entries')
      .update(payload)
      .eq('id', existingRows[0].id)
      .select()
      .single();

    if (error) throw new AppError(error.message, 500);
    return data;
  }

  const { data, error } = await supabaseClient
    .from('queue_entries')
    .insert([payload])
    .select()
    .single();

  if (error) throw new AppError(error.message, 500);
  return data;
}

exports.upsertQueueEntryForCheckIn = upsertQueueEntryForCheckIn;

/**
 * POST /api/queue/checkin
 * Check in patient to queue
 * Body: { appointmentId, departmentId }
 */
exports.checkInPatient = asyncHandler(async (req, res) => {
  const { appointmentId, departmentId, mutationId } = req.validated;
  // FIX #2: middleware sets req.user.userId (not req.user.id)
  const user_id = req.user.userId;

  // Idempotent replay (Phase 3 — same pattern as registerPatient): a
  // repeated offline check-in for this mutationId returns the original
  // queue entry instead of creating/upserting a second time.
  if (mutationId) {
    const existingMutation = await checkMutation(mutationId);
    if (existingMutation.applied && existingMutation.entityId) {
      const { data: existingEntry } = await supabase
        .from('queue_entries')
        .select('*')
        .eq('id', existingMutation.entityId)
        .single();
      if (existingEntry) {
        return res.status(201).json({
          success: true,
          message: 'Patient checked in successfully',
          data: existingEntry,
        });
      }
    }
  }

  // FIX #1: validate appointmentId before use (schema marks it optional; controller requires it)
  if (!appointmentId) {
    throw new AppError('appointmentId is required for queue check-in', 400);
  }

  // Get appointment
  const { data: appointment } = await supabase
    .from('appointments')
    .select('patient_id, scheduled_at, status, department_id')
    .eq('id', appointmentId)
    .single();

  if (!appointment) {
    throw new AppError('Appointment not found', 404);
  }

  // FIX #9 (race condition): the app has two independent check-in code
  // paths that can both fire for the same appointment without knowing
  // about each other — QueueRepositoryImpl.checkIn() (offline-first,
  // queues a mutation and replays it later via SyncService, keyed on
  // mutationId) and queue_screen.dart's _submitCheckIn() (calls this same
  // endpoint directly online, with no mutationId and no awareness of any
  // queued mutation). When both end up submitting a check-in for the same
  // appointment — e.g. a leftover offline mutation flushes moments after
  // a direct online check-in already succeeded — the second call arrives
  // with a *different* mutationId, so the mutationId replay guard above
  // doesn't catch it, and the appointment is already 'checked_in' by the
  // time it runs.
  //
  // Re-checking in an already-'checked_in' appointment isn't actually an
  // error from the caller's point of view — the patient IS checked in,
  // which is what was asked for. Treat it as idempotent: return the
  // existing queue entry instead of failing. Only genuinely invalid
  // states (cancelled, completed, missed, in_progress, rescheduled) are
  // still rejected.
  if (appointment.status === 'checked_in') {
    const { data: existingQueueEntry } = await supabase
      .from('queue_entries')
      .select('*')
      .eq('appointment_id', appointmentId)
      .order('created_at', { ascending: false })
      .limit(1)
      .maybeSingle();

    if (existingQueueEntry) {
      return res.status(200).json({
        success: true,
        message: 'Patient already checked in',
        data: existingQueueEntry,
      });
    }
    // Appointment says checked_in but no queue entry exists (shouldn't
    // normally happen — e.g. manual data fix) — fall through and let the
    // upsert below create one rather than hard-failing the request.
  } else if (!['booked', 'confirmed', 'scheduled'].includes(appointment.status)) {
    // Status guard — only scheduled/booked/confirmed appointments can be checked in
    throw new AppError(
      `Cannot check in an appointment with status '${appointment.status}'. Only booked/confirmed appointments can be checked in.`,
      400
    );
  }

  // FIX #8: previously `departmentId || null` — if the client omitted
  // departmentId, the queue entry was written with department_id = null
  // and became permanently invisible to GET /api/queue (which always
  // filters .eq('department_id', dept)). Fall back to the appointment's
  // own department so a check-in can never silently orphan the queue
  // entry from every department view.
  const effectiveDeptId = departmentId || appointment.department_id || null;

  if (!effectiveDeptId) {
    throw new AppError(
      'Unable to determine a department for this check-in. The appointment has no department set — please specify departmentId explicitly.',
      400
    );
  }

  const queueEntry = await upsertQueueEntryForCheckIn({
    supabaseClient: supabase,
    appointmentId,
    patientId: appointment.patient_id,
    departmentId: effectiveDeptId,
    userId: user_id,
  });

  // Update appointment status
  // FIX #1: was 'appointment_id' (undefined var) — now appointmentId
  await supabase
    .from('appointments')
    .update({ status: 'checked_in' })
    .eq('id', appointmentId);

  // Audit log
  await supabase.from('audit_logs').insert([{
    user_id,
    action: 'QUEUE_CHECKIN',
    table_name: 'queue_entries',
    record_id: queueEntry.id,
    changes: { appointment_id: appointmentId, patient_id: appointment.patient_id },
    ip_address: null,
  }]);

  if (mutationId) {
    await recordMutation({
      mutationId,
      entityType: 'queue_entry',
      entityId: queueEntry.id,
      operation: 'create',
      appliedBy: user_id,
    });
  }

  res.status(201).json({
    success: true,
    message: 'Patient checked in successfully',
    data: queueEntry,
  });
});

/**
 * GET /api/queue
 * Get queue for a department
 * Query: ?dept=dept_id&status=waiting,called,in_consultation
 */
exports.getQueueByDepartment = asyncHandler(async (req, res) => {
  const { dept, status } = req.query;

  if (!dept) {
    throw new AppError('Department ID (dept parameter) is required', 400);
  }

  // Whitelist of valid queue_status enum values — reject anything else
  const VALID_QUEUE_STATUSES = ['waiting', 'called', 'in_consultation', 'completed', 'skipped', 'fast_tracked'];

  let query = supabase
    .from('queue_entries')
    .select(`
      id, appointment_id, patient_id, status, check_in_time, called_at,
      consultation_start, consultation_end,
      appointments(scheduled_at, appointment_type, reason),
      patients(hospital_no, first_name, last_name)
    `)
    .eq('department_id', dept);

  if (status) {
    const requested = status.split(',').map(s => s.trim()).filter(Boolean);
    // Strip any values not in the DB enum — silently ignore 'in_progress' etc.
    const safe = requested.filter(s => VALID_QUEUE_STATUSES.includes(s));
    if (safe.length === 0) {
      throw new AppError(`No valid queue statuses in: ${status}. Valid values: ${VALID_QUEUE_STATUSES.join(', ')}`, 400);
    }
    query = query.in('status', safe);
  }

  // FIX #3: order by check_in_time (DB column name)
  const { data: queueEntries, error } = await query.order('check_in_time', { ascending: true });

  if (error) throw new AppError(error.message, 500);

  // Add queue position and wait time
  const enriched = (queueEntries || []).map((entry, index) => ({
    ...entry,
    queue_position: index + 1,
    // FIX #4: called_at (DB column name, not called_time)
    wait_time_minutes: entry.called_at
      ? Math.round((new Date(entry.called_at) - new Date(entry.check_in_time)) / 60000)
      : null,
  }));

  res.status(200).json({
    success: true,
    department_id: dept,
    total_in_queue: enriched.length,
    data: enriched,
  });
});

/**
 * PUT /api/queue/:id/call
 * Call next patient from queue
 */
exports.callPatient = asyncHandler(async (req, res) => {
  const { id } = req.params;
  // FIX #2: req.user.userId
  const user_id = req.user.userId;

  // FIX #4: called_at (not called_time)
  const { data: queueEntry, error } = await supabase
    .from('queue_entries')
    .update({
      status: 'called',
      called_at: new Date().toISOString(), // FIX #4
    })
    .eq('id', id)
    .select()
    .single();

  if (error || !queueEntry) throw new AppError('Queue entry not found', 404);

  await supabase.from('audit_logs').insert([{
    user_id,
    action: 'QUEUE_CALL',
    table_name: 'queue_entries',
    record_id: id,
    changes: { status: 'called' },
    ip_address: null,
  }]);

  res.status(200).json({
    success: true,
    message: 'Patient called successfully',
    data: queueEntry,
  });
});

/**
 * PUT /api/queue/:id/status
 * Update queue entry status
 * Body: { status, notes }
 * Valid queue statuses: waiting, called, in_consultation, completed, skipped, fast_tracked
 */
exports.updateQueueStatus = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const { status, notes, mutationId, baseVersion } = req.validated;
  // FIX #2: req.user.userId
  const user_id = req.user.userId;

  const validStatuses = ['waiting', 'called', 'in_consultation', 'completed', 'skipped', 'fast_tracked'];
  if (!validStatuses.includes(status)) {
    throw new AppError(`Invalid status. Must be one of: ${validStatuses.join(', ')}`, 400);
  }

  // Idempotent replay (Phase 3 — same pattern as updatePatient).
  if (mutationId) {
    const existingMutation = await checkMutation(mutationId);
    if (existingMutation.applied) {
      const { data: existingEntry } = await supabase
        .from('queue_entries')
        .select('*')
        .eq('id', id)
        .single();
      if (existingEntry) {
        return res.status(200).json({
          success: true,
          message: `Queue status updated to ${status}`,
          data: existingEntry,
        });
      }
    }
  }

  // Optimistic concurrency check (Phase 3 — same pattern as updatePatient).
  // A queue entry moving through waiting → called → in_consultation →
  // completed is exactly the kind of record two clinicians on different
  // devices can race on (e.g. one device calls the patient while another,
  // still offline from ten minutes ago, tries to mark them skipped) — the
  // spec's non-negotiable ("never silently overwrite") applies here too,
  // not just to demographic fields.
  if (baseVersion !== undefined) {
    const { data: currentEntry, error: getError } = await supabase
      .from('queue_entries')
      .select('version')
      .eq('id', id)
      .single();

    if (getError || !currentEntry) throw new AppError('Queue entry not found', 404);

    if (currentEntry.version !== baseVersion) {
      if (mutationId) {
        await recordMutation({
          mutationId,
          entityType: 'queue_entry',
          entityId: id,
          operation: 'update',
          appliedBy: user_id,
          resultStatus: 'conflict',
        });
      }
      const conflictError = new ConflictError(
        `Queue entry was updated by someone else (server version ${currentEntry.version}, you had ${baseVersion}). Refresh and reapply your change.`
      );
      conflictError.details = {
        serverVersion: currentEntry.version,
        yourVersion: baseVersion,
      };
      throw conflictError;
    }
  }

  // FIX #5 & #6: use correct DB column names (consultation_start / consultation_end)
  // No 'updated_at' column on queue_entries — removed
  const updateData = {
    status,
    notes: notes || null,
  };

  if (status === 'in_consultation') {
    updateData.consultation_start = new Date().toISOString(); // FIX #5
  } else if (status === 'completed') {
    updateData.consultation_end = new Date().toISOString(); // FIX #6
  }

  const { data: queueEntry, error } = await supabase
    .from('queue_entries')
    .update(updateData)
    .eq('id', id)
    .select()
    .single();

  if (error || !queueEntry) throw new AppError('Queue entry not found', 404);

  // FIX #7: correct appointment status mapping
  // appointment_status enum: booked, confirmed, checked_in, in_progress, completed, cancelled, missed, rescheduled
  // 'fast_tracked' is NOT a valid appointment status — skip it
  // 'skipped' is NOT a valid appointment status — skip it
  if (queueEntry.appointment_id) {
    const appointmentStatusMap = {
      'in_consultation': 'in_progress',   // valid appointment_status
      'completed': 'completed',            // valid appointment_status
      // 'fast_tracked' → no appointment status update (not in enum)
      // 'skipped' → no appointment status update (not in enum)
      // 'called' → no appointment status update
      // 'waiting' → no appointment status update
    };

    const appointmentStatus = appointmentStatusMap[status];
    if (appointmentStatus) {
      await supabase
        .from('appointments')
        .update({ status: appointmentStatus })
        .eq('id', queueEntry.appointment_id);
    }
  }

  await supabase.from('audit_logs').insert([{
    user_id,
    action: 'QUEUE_STATUS_UPDATE',
    table_name: 'queue_entries',
    record_id: id,
    changes: { status, notes: notes || null },
    ip_address: null,
  }]);

  if (mutationId) {
    await recordMutation({
      mutationId,
      entityType: 'queue_entry',
      entityId: id,
      operation: 'update',
      appliedBy: user_id,
    });
  }

  res.status(200).json({
    success: true,
    message: `Queue status updated to ${status}`,
    data: queueEntry,
  });
});

/**
 * GET /api/queue/:id
 * Get single queue entry details
 */
exports.getQueueEntry = asyncHandler(async (req, res) => {
  const { id } = req.params;

  const { data: queueEntry, error } = await supabase
    .from('queue_entries')
    .select(`
      *,
      appointments(*),
      patients(*)
    `)
    .eq('id', id)
    .single();

  if (error || !queueEntry) throw new AppError('Queue entry not found', 404);

  res.status(200).json({
    success: true,
    data: queueEntry,
  });
});

/**
 * GET /api/queue/stats/:deptId
 * Get queue statistics for a department
 */
exports.getQueueStats = asyncHandler(async (req, res) => {
  const { deptId } = req.params;

  // FIX: select correct column names
  const { data: entries } = await supabase
    .from('queue_entries')
    .select('status, check_in_time, called_at, consultation_end')
    .eq('department_id', deptId);

  if (!entries || entries.length === 0) {
    return res.status(200).json({
      success: true,
      department_id: deptId,
      data: {
        total_waiting: 0,
        total_called: 0,
        total_in_consultation: 0,
        total_completed: 0,
        average_wait_time_minutes: null,
      },
    });
  }

  const calledWithWait = entries.filter(e => e.called_at && e.check_in_time);
  const avgWait = calledWithWait.length > 0
    ? calledWithWait.reduce(
        (sum, e) => sum + (new Date(e.called_at) - new Date(e.check_in_time)),
        0
      ) / calledWithWait.length / 60000
    : null;

  const stats = {
    total_waiting: entries.filter(e => e.status === 'waiting').length,
    total_called: entries.filter(e => e.status === 'called').length,
    total_in_consultation: entries.filter(e => e.status === 'in_consultation').length,
    total_completed: entries.filter(e => e.status === 'completed').length,
    average_wait_time_minutes: avgWait !== null ? Math.round(avgWait) : null,
  };

  res.status(200).json({
    success: true,
    department_id: deptId,
    data: stats,
  });
});

/**
 * GET /api/queue/changes
 * Delta pull for the offline sync engine — same shape as
 * GET /api/patients/changes, see that handler's doc comment for the full
 * rationale (keyset pagination, why is_merged-style filters are skipped).
 * Registered before GET /:id in queue.routes.js for the same routing
 * reason as patients.routes.js.
 */
exports.getQueueChanges = asyncHandler(async (req, res) => {
  const { since, cursor, limit } = req.validated;

  // Joins mirror getQueueByDepartment's select shape — without these, the
  // offline cache only has patient_id/appointment_id, and the Flutter
  // queue screen would show raw UUIDs instead of patient names. This was
  // missing in the first cut of this endpoint; fixed after it showed up
  // as blank/ID-only rows in the app.
  let query = supabase
    .from('queue_entries')
    .select(`
      *,
      patients(hospital_no, first_name, last_name),
      appointments(scheduled_at, appointment_type, reason)
    `)
    .order('updated_at', { ascending: true })
    .order('id', { ascending: true })
    .limit(limit);

  if (since) query = query.gte('updated_at', since);
  if (cursor) query = query.gt('id', cursor);

  const { data: entries, error } = await query;
  if (error) throw new DatabaseError(`Failed to fetch queue changes: ${error.message}`);

  const hasMore = entries.length === limit;
  const last = entries[entries.length - 1];

  res.status(200).json({
    success: true,
    data: entries.map((e) => ({
      ...e,
      patient_hospital_no: e.patients?.hospital_no ?? null,
      patient_first_name: e.patients?.first_name ?? null,
      patient_last_name: e.patients?.last_name ?? null,
      appointment_reason: e.appointments?.reason ?? null,
      appointment_type: e.appointments?.appointment_type ?? null,
      patients: undefined,
      appointments: undefined,
    })),
    pagination: {
      hasMore,
      nextCursor: hasMore ? last?.id ?? null : null,
      lastUpdatedAt: last?.updated_at ?? since ?? null,
    },
  });
});
