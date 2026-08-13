const { supabase } = require('../config/supabase');
const { upsertQueueEntryForCheckIn } = require('./queue.controller');
const {
  NotFoundError,
  DatabaseError,
  ValidationError,
  ConflictError,
  asyncHandler,
} = require('../utils/errors');
const { checkMutation, recordMutation } = require('../utils/mutationLedger');

/**
 * Appointments & Queue Management Controller
 *
 * FIX SUMMARY:
 *  1. Past-date guard on bookAppointment
 *  2. Status guards on checkInPatient, completeAppointment, cancelAppointment, updateAppointment
 *  3. Patient name search via .or() into joined table doesn't work in PostgREST;
 *     replaced with a two-query pattern: search patients by name first, then filter appointments
 *  4. updateQueueStatus: 'fast_tracked' is not a valid appointment_status enum value —
 *     removed from the appointment update map
 */

// ── helpers ────────────────────────────────────────────────────────────────────

/** Valid statuses that allow rescheduling / edits */
const EDITABLE_STATUSES = ['booked', 'confirmed'];
/** Valid statuses that allow check-in */
const CHECKIN_STATUSES = ['booked', 'confirmed'];
/** Valid statuses that allow completion */
const COMPLETABLE_STATUSES = ['checked_in', 'in_progress'];
/** Valid statuses that allow cancellation */
const CANCELLABLE_STATUSES = ['booked', 'confirmed', 'checked_in'];

const APPOINTMENT_CONFLICT_WINDOW_MINUTES = 30;

const appointmentHasConflict = async ({ providerId, scheduledAt, excludeAppointmentId }) => {
  const start = new Date(scheduledAt);
  const end = new Date(start.getTime() + APPOINTMENT_CONFLICT_WINDOW_MINUTES * 60 * 1000);

  let query = supabase
    .from('appointments')
    .select('id')
    .eq('provider_id', providerId)
    .in('status', ['booked', 'confirmed', 'checked_in'])
    .gte('scheduled_at', start.toISOString())
    .lt('scheduled_at', end.toISOString())
    .limit(1);

  if (excludeAppointmentId) {
    query = query.neq('id', excludeAppointmentId);
  }

  const { data } = await query;
  return data && data.length > 0;
};

// ── bookAppointment ────────────────────────────────────────────────────────────

/**
 * Book appointment
 * POST /api/appointments
 */
const bookAppointment = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const {
    patientId,
    departmentId,
    clinicId,
    providerId,
    clinicianId,
    scheduledAt,
    appointmentDate,
    appointmentTime,
    reason,
    appointmentType,
    mutationId,
  } = req.validated;

  // Idempotent replay (Phase 3 — see registerPatient for the pattern).
  if (mutationId) {
    const existingMutation = await checkMutation(mutationId);
    if (existingMutation.applied && existingMutation.entityId) {
      const { data: existingAppt } = await supabase
        .from('appointments')
        .select('*')
        .eq('id', existingMutation.entityId)
        .single();
      if (existingAppt) {
        const s = existingAppt.scheduled_at ? new Date(existingAppt.scheduled_at) : null;
        return res.status(201).json({
          success: true,
          message: 'Appointment booked successfully',
          data: {
            appointmentId: existingAppt.id,
            patientId: existingAppt.patient_id,
            clinicId: existingAppt.department_id,
            clinicianId: existingAppt.provider_id,
            appointmentDate: s ? s.toISOString().split('T')[0] : null,
            appointmentTime: s ? s.toISOString().split('T')[1].slice(0, 5) : null,
            scheduledAt: existingAppt.scheduled_at,
            reason: existingAppt.reason,
            status: existingAppt.status,
            bookedAt: existingAppt.created_at,
          },
        });
      }
    }
  }

  const appointmentDepartmentId = departmentId || clinicId || null;
  const appointmentProviderId = providerId || clinicianId || null;
  const scheduledDateString = scheduledAt ||
    (appointmentDate && appointmentTime ? `${appointmentDate}T${appointmentTime}:00Z` : null);

  if (!scheduledDateString) {
    throw new ValidationError('scheduledAt is required');
  }

  // FIX: past-date guard
  const scheduledParsed = new Date(scheduledDateString);
  if (isNaN(scheduledParsed.getTime())) {
    throw new ValidationError('scheduledAt is not a valid date');
  }
  if (scheduledParsed < new Date()) {
    throw new ValidationError('Appointment date cannot be in the past');
  }

  // Verify patient exists
  const { data: patient } = await supabase
    .from('patients')
    .select('id, hospital_no')
    .eq('id', patientId)
    .single();

  if (!patient) {
    throw new NotFoundError('Patient');
  }

  // FIX: duplicate slot detection — check if provider already has an appointment at this time
  if (appointmentProviderId && scheduledDateString) {
    const hasConflict = await appointmentHasConflict({
      providerId: appointmentProviderId,
      scheduledAt: scheduledDateString,
    });
    if (hasConflict) {
      throw new ValidationError(
        'The selected clinician already has an appointment at this time slot. Please choose a different time.'
      );
    }
  }

  // Create appointment
  const { data: appointment, error } = await supabase
    .from('appointments')
    .insert([
      {
        patient_id: patientId,
        department_id: appointmentDepartmentId,
        provider_id: appointmentProviderId,
        scheduled_at: scheduledDateString,
        reason: reason || null,
        appointment_type: appointmentType || 'new',
        booked_by: userId,
        status: 'booked',
      },
    ])
    .select()
    .single();

  if (error) throw new DatabaseError(error.message);

  await supabase.from('audit_logs').insert([
    {
      user_id: userId,
      action: 'CREATE',
      table_name: 'appointments',
      record_id: appointment.id,
      changes: { scheduled_at: scheduledDateString, patient_id: patientId },
      ip_address: req.ip,
    },
  ]);

  const scheduled = appointment.scheduled_at ? new Date(appointment.scheduled_at) : null;

  if (mutationId) {
    await recordMutation({
      mutationId,
      entityType: 'appointment',
      entityId: appointment.id,
      operation: 'create',
      appliedBy: userId,
    });
  }

  res.status(201).json({
    success: true,
    message: 'Appointment booked successfully',
    data: {
      appointmentId: appointment.id,
      patientId: appointment.patient_id,
      clinicId: appointment.department_id,
      clinicianId: appointment.provider_id,
      appointmentDate: scheduled ? scheduled.toISOString().split('T')[0] : null,
      appointmentTime: scheduled ? scheduled.toISOString().split('T')[1].slice(0, 5) : null,
      scheduledAt: appointment.scheduled_at,
      reason: appointment.reason,
      status: appointment.status,
      bookedAt: appointment.created_at,
    },
  });
});

// ── getAppointment ─────────────────────────────────────────────────────────────

const getAppointment = asyncHandler(async (req, res) => {
  const { id } = req.params;

  const { data: appointment, error } = await supabase
    .from('appointments')
    .select(`
      *,
      patients(hospital_no, first_name, last_name),
      profiles:provider_id(full_name, employee_no),
      departments(name, code)
    `)
    .eq('id', id)
    .single();

  if (error || !appointment) {
    throw new NotFoundError('Appointment');
  }

  // FIX: surface a resolved department name (clinicName) so the frontend
  // can display it without a second lookup — same shape as clinicianName.
  res.json({
    success: true,
    data: {
      ...appointment,
      clinicId: appointment.department_id,
      clinicName: appointment.departments?.name ?? null,
      clinicianName: appointment.profiles?.full_name ?? null,
      patientName: appointment.patients
        ? `${appointment.patients.first_name} ${appointment.patients.last_name}`.trim()
        : null,
    },
  });
});

// ── getPatientAppointments ─────────────────────────────────────────────────────

const getPatientAppointments = asyncHandler(async (req, res) => {
  const { patientId } = req.params;
  const { page = 1, limit = 20 } = req.query;
  const offset = (page - 1) * limit;

  const { data: appointments, error, count } = await supabase
    .from('appointments')
    .select(
      `id, scheduled_at, reason, appointment_type, status, created_at,
      patients(hospital_no),
      profiles:provider_id(full_name)`,
      { count: 'exact' }
    )
    .eq('patient_id', patientId)
    .order('scheduled_at', { ascending: true })
    .range(offset, offset + limit - 1);

  if (error) throw new DatabaseError(error.message);

  const normalized = (appointments || []).map((appt) => {
    const scheduled = appt.scheduled_at ? new Date(appt.scheduled_at) : null;
    return {
      ...appt,
      appointmentDate: scheduled ? scheduled.toISOString().split('T')[0] : null,
      appointmentTime: scheduled ? scheduled.toISOString().split('T')[1].slice(0, 5) : null,
      clinicId: appt.department_id,
      clinicianName: appt.profiles?.full_name,
    };
  });

  res.json({
    success: true,
    data: normalized,
    pagination: {
      page: parseInt(page),
      limit: parseInt(limit),
      total: count,
      pages: Math.ceil(count / limit),
    },
  });
});

// ── updateAppointment ──────────────────────────────────────────────────────────

const updateAppointment = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const { id } = req.params;
  const { scheduledAt, departmentId, clinicId, providerId, clinicianId, reason, mutationId, baseVersion } = req.validated;
  const appointmentDepartmentId = departmentId || clinicId || undefined;
  const appointmentProviderId = providerId || clinicianId || undefined;

  // FIX: status guard — fetch first, then check
  const { data: existing } = await supabase
    .from('appointments')
    .select('id, status, provider_id, scheduled_at, version')
    .eq('id', id)
    .single();

  if (!existing) throw new NotFoundError('Appointment');

  // Idempotent replay (Phase 3 — see updatePatient for the pattern).
  if (mutationId) {
    const existingMutation = await checkMutation(mutationId);
    if (existingMutation.applied) {
      const { data: currentAppt } = await supabase.from('appointments').select('*').eq('id', id).single();
      const s = currentAppt?.scheduled_at ? new Date(currentAppt.scheduled_at) : null;
      return res.json({
        success: true,
        message: 'Appointment updated successfully',
        data: {
          ...currentAppt,
          appointmentDate: s ? s.toISOString().split('T')[0] : null,
          appointmentTime: s ? s.toISOString().split('T')[1].slice(0, 5) : null,
          clinicId: currentAppt?.department_id,
          clinicianId: currentAppt?.provider_id,
        },
      });
    }
  }

  // Optimistic concurrency check (Phase 3 — see updatePatient for the
  // pattern). A rescheduled/edited appointment is exactly the kind of
  // administrative-but-mutable record the spec's version-conflict path is
  // for — two ward staff editing the same appointment offline must not
  // silently clobber each other.
  if (baseVersion !== undefined && existing.version !== baseVersion) {
    if (mutationId) {
      await recordMutation({
        mutationId,
        entityType: 'appointment',
        entityId: id,
        operation: 'update',
        appliedBy: userId,
        resultStatus: 'conflict',
      });
    }
    const conflictError = new ConflictError(
      `Appointment was modified by someone else (server version ${existing.version}, you had ${baseVersion}). Refresh and reapply your change.`
    );
    conflictError.details = { serverVersion: existing.version, yourVersion: baseVersion };
    throw conflictError;
  }

  if (!EDITABLE_STATUSES.includes(existing.status)) {
    throw new ValidationError(
      `Cannot update an appointment with status '${existing.status}'. Only booked or confirmed appointments can be edited.`
    );
  }

  // FIX: past-date guard on update
  if (scheduledAt) {
    const parsed = new Date(scheduledAt);
    if (isNaN(parsed.getTime())) throw new ValidationError('scheduledAt is not a valid date');
    if (parsed < new Date()) throw new ValidationError('Appointment date cannot be in the past');
  }

  const providerToCheck = appointmentProviderId || existing.provider_id;
  const scheduledToCheck = scheduledAt || existing.scheduled_at;
  if (providerToCheck && scheduledToCheck && (scheduledAt || appointmentProviderId)) {
    const hasConflict = await appointmentHasConflict({
      providerId: providerToCheck,
      scheduledAt: scheduledToCheck,
      excludeAppointmentId: id,
    });
    if (hasConflict) {
      throw new ValidationError(
        'The selected clinician already has an appointment at this time slot. Please choose a different time or clinician.'
      );
    }
  }

  const { data: appointment, error } = await supabase
    .from('appointments')
    .update({
      scheduled_at: scheduledAt || undefined,
      department_id: appointmentDepartmentId,
      provider_id: appointmentProviderId,
      reason: reason || undefined,
    })
    .eq('id', id)
    .select()
    .single();

  if (error || !appointment) throw new NotFoundError('Appointment');

  const changes = {};
  if (scheduledAt) changes.scheduled_at = scheduledAt;
  if (appointmentDepartmentId) changes.department_id = appointmentDepartmentId;
  if (appointmentProviderId) changes.provider_id = appointmentProviderId;
  if (reason) changes.reason = reason;

  await supabase.from('audit_logs').insert([{
    user_id: userId,
    action: 'UPDATE',
    table_name: 'appointments',
    record_id: id,
    changes,
    ip_address: req.ip,
  }]);

  if (mutationId) {
    await recordMutation({
      mutationId,
      entityType: 'appointment',
      entityId: id,
      operation: 'update',
      appliedBy: userId,
    });
  }

  const scheduled = appointment.scheduled_at ? new Date(appointment.scheduled_at) : null;
  res.json({
    success: true,
    message: 'Appointment updated successfully',
    data: {
      ...appointment,
      appointmentDate: scheduled ? scheduled.toISOString().split('T')[0] : null,
      appointmentTime: scheduled ? scheduled.toISOString().split('T')[1].slice(0, 5) : null,
      clinicId: appointment.department_id,
      clinicianId: appointment.provider_id,
    },
  });
});

// ── getClinicQueue ─────────────────────────────────────────────────────────────

const getClinicQueue = asyncHandler(async (req, res) => {
  const { clinicId } = req.params;

  const { data: queue, error } = await supabase
    .from('appointments')
    .select(`
      id, scheduled_at, status, created_at,
      patients(hospital_no, first_name, last_name)
    `)
    .eq('department_id', clinicId)
    .in('status', ['booked', 'confirmed', 'checked_in', 'in_progress'])
    .order('scheduled_at', { ascending: true });

  if (error) throw new DatabaseError(error.message);

  const normalized = (queue || []).map((item) => {
    const scheduled = item.scheduled_at ? new Date(item.scheduled_at) : null;
    return {
      ...item,
      appointmentDate: scheduled ? scheduled.toISOString().split('T')[0] : null,
      appointmentTime: scheduled ? scheduled.toISOString().split('T')[1].slice(0, 5) : null,
      patientName: item.patients
        ? `${item.patients.first_name} ${item.patients.last_name}`.trim()
        : null,
    };
  });

  res.json({ success: true, data: normalized, total: normalized.length });
});

// ── checkInPatient ─────────────────────────────────────────────────────────────

const checkInPatient = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const { appointmentId, mutationId } = req.validated;

  // Idempotent replay (Phase 3 — see registerPatient for the pattern).
  // Must run before the status guard below: a retried check-in would
  // otherwise see status already 'checked_in' and be rejected as invalid,
  // even though it's the exact same mutation succeeding a second time.
  if (mutationId) {
    const existingMutation = await checkMutation(mutationId);
    if (existingMutation.applied) {
      const { data: currentAppt } = await supabase
        .from('appointments')
        .select('*')
        .eq('id', appointmentId)
        .single();
      if (currentAppt) {
        const { data: existingQueueEntry } = await supabase
          .from('queue_entries')
          .select('id')
          .eq('appointment_id', appointmentId)
          .maybeSingle();
        return res.json({
          success: true,
          message: 'Patient checked in successfully',
          data: {
            appointmentId: currentAppt.id,
            status: currentAppt.status,
            queueEntryId: existingQueueEntry?.id ?? null,
          },
        });
      }
    }
  }

  // FIX: status guard — fetch current appointment with patient info
  const { data: existing } = await supabase
    .from('appointments')
    .select('id, status, patient_id, department_id')
    .eq('id', appointmentId)
    .single();

  if (!existing) throw new NotFoundError('Appointment');

  if (!CHECKIN_STATUSES.includes(existing.status)) {
    throw new ValidationError(
      `Cannot check in an appointment with status '${existing.status}'. Only booked or confirmed appointments can be checked in.`
    );
  }

  // Create or update a queue entry for this appointment so queue is the single source of truth
  const queueEntry = await upsertQueueEntryForCheckIn({
    supabaseClient: supabase,
    appointmentId,
    patientId: existing.patient_id,
    departmentId: existing.department_id || null,
    userId,
  });

  // Update appointment status to checked_in
  const { data: appointment, error } = await supabase
    .from('appointments')
    .update({ status: 'checked_in' })
    .eq('id', appointmentId)
    .select()
    .single();

  if (error || !appointment) throw new NotFoundError('Appointment');

  await supabase.from('audit_logs').insert([{
    user_id: userId,
    action: 'CHECK_IN',
    table_name: 'appointments',
    record_id: appointmentId,
    changes: { status: 'checked_in', queue_entry_id: queueEntry.id },
    ip_address: req.ip,
  }]);

  if (mutationId) {
    // Recorded against the appointment, not the queue_entry — this single
    // mutation touches both tables atomically (see upsertQueueEntryForCheckIn
    // above), and the appointment is what the client's mutationId/outbox
    // entry is keyed to (QueueRepositoryImpl.checkIn's real target is this
    // endpoint, not /queue/checkin — see note on appointmentActionSchema).
    await recordMutation({
      mutationId,
      entityType: 'appointment',
      entityId: appointmentId,
      operation: 'update',
      appliedBy: userId,
    });
  }

  res.json({
    success: true,
    message: 'Patient checked in successfully',
    data: {
      appointmentId: appointment.id,
      status: appointment.status,
      queueEntryId: queueEntry.id,
    },
  });
});

// ── completeAppointment ────────────────────────────────────────────────────────

const completeAppointment = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const { appointmentId } = req.validated;

  // FIX: status guard
  const { data: existing } = await supabase
    .from('appointments')
    .select('id, status')
    .eq('id', appointmentId)
    .single();

  if (!existing) throw new NotFoundError('Appointment');

  if (!COMPLETABLE_STATUSES.includes(existing.status)) {
    throw new ValidationError(
      `Cannot complete an appointment with status '${existing.status}'. Only checked-in or in-progress appointments can be completed.`
    );
  }

  const { data: appointment, error } = await supabase
    .from('appointments')
    .update({ status: 'completed' })
    .eq('id', appointmentId)
    .select()
    .single();

  if (error || !appointment) throw new NotFoundError('Appointment');

  const { error: queueError } = await supabase
    .from('queue_entries')
    .update({
      status: 'completed',
      consultation_end: new Date().toISOString(),
    })
    .eq('appointment_id', appointmentId)
    .in('status', ['waiting', 'called', 'in_consultation']);

  if (queueError) {
    throw new DatabaseError(`Failed to update matching queue entry: ${queueError.message}`);
  }

  await supabase.from('audit_logs').insert([{
    user_id: userId,
    action: 'COMPLETE',
    table_name: 'appointments',
    record_id: appointmentId,
    changes: { status: 'completed' },
    ip_address: req.ip,
  }]);

  res.json({
    success: true,
    message: 'Appointment completed successfully',
    data: { appointmentId: appointment.id, status: appointment.status },
  });
});

const cancelAppointment = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const { id } = req.params;
  const { cancellationReason } = req.validated;

  // FIX: status guard — don't let already-completed/cancelled appointments be cancelled
  const { data: existing } = await supabase
    .from('appointments')
    .select('id, status')
    .eq('id', id)
    .single();

  if (!existing) throw new NotFoundError('Appointment');

  if (!CANCELLABLE_STATUSES.includes(existing.status)) {
    throw new ValidationError(
      `Cannot cancel an appointment with status '${existing.status}'. Only booked, confirmed, or checked-in appointments can be cancelled.`
    );
  }

  const { data: appointment, error } = await supabase
    .from('appointments')
    .update({
      status: 'cancelled',
      reason: cancellationReason
        ? `[CANCELLED] ${cancellationReason}`
        : existing.reason
          ? `[CANCELLED] ${existing.reason}`
          : null,
    })
    .eq('id', id)
    .select()
    .single();

  if (error || !appointment) throw new NotFoundError('Appointment');

  const { error: queueError } = await supabase
    .from('queue_entries')
    .update({
      status: 'skipped',
      notes: cancellationReason ? `Cancelled: ${cancellationReason}` : 'Appointment cancelled',
      consultation_end: new Date().toISOString(),
    })
    .eq('appointment_id', id)
    .in('status', ['waiting', 'called', 'in_consultation']);

  if (queueError) {
    throw new DatabaseError(`Failed to update matching queue entry: ${queueError.message}`);
  }

  await supabase.from('audit_logs').insert([{
    user_id: userId,
    action: 'CANCEL',
    table_name: 'appointments',
    record_id: id,
    changes: { status: 'cancelled', cancellation_reason: cancellationReason },
    ip_address: req.ip,
  }]);

  res.json({
    success: true,
    message: 'Appointment cancelled successfully',
    data: {
      appointmentId: appointment.id,
      status: appointment.status,
    },
  });
});

// ── searchAppointments ─────────────────────────────────────────────────────────

const searchAppointments = asyncHandler(async (req, res) => {
  const {
    search,
    page = 1,
    limit = 20,
    orderBy = 'scheduled_at',
    orderDir = 'asc',
    status,
    clinicId,
    dateFrom,
    dateTo,
  } = req.validated;

  const offset = (page - 1) * limit;
  const columnMap = {
    scheduled_at: 'scheduled_at',
    appointment_date: 'scheduled_at',
    appointment_time: 'scheduled_at',
    status: 'status',
    created_at: 'created_at',
  };
  const orderColumn = columnMap[orderBy] || 'scheduled_at';

  // FIX: PostgREST .or() cannot filter on joined table columns (patients.first_name).
  // Strategy: if search looks like a patient name, look up matching patient IDs first,
  // then filter appointments by those IDs OR by reason/hospital_no on the appointment row.
  let patientIds = null;
  if (search && search.trim().length >= 2) {
    const like = `%${search.trim()}%`;
    const { data: matchedPatients } = await supabase
      .from('patients')
      .select('id')
      .or(`first_name.ilike.${like},last_name.ilike.${like},hospital_no.ilike.${like}`)
      .limit(200);
    patientIds = (matchedPatients || []).map((p) => p.id);
  }

  let query = supabase
    .from('appointments')
    .select(
      `id, scheduled_at, reason, appointment_type, status, created_at, department_id,
      patients(hospital_no, first_name, last_name),
      profiles:provider_id(full_name),
      departments(name, code)`,
      { count: 'exact' }
    );

  if (search && search.trim().length >= 2) {
    const like = `%${search.trim()}%`;
    if (patientIds && patientIds.length > 0) {
      // Match on patient IDs OR reason text
      query = query.or(
        `patient_id.in.(${patientIds.join(',')}),reason.ilike.${like}`
      );
    } else {
      // No matching patients — just search reason
      query = query.ilike('reason', like);
    }
  }

  // FIX: support comma-separated status filter (e.g. 'booked,confirmed'),
  // consistent with the queue controller's status filtering.
  if (status) {
    const statuses = status.split(',').map((s) => s.trim()).filter(Boolean);
    query = statuses.length > 1
      ? query.in('status', statuses)
      : query.eq('status', statuses[0]);
  }
  if (clinicId) query = query.eq('department_id', clinicId);

  // FIX: filter on scheduled_at by calendar date. dateTo is inclusive, so we
  // bound it at the start of the following day rather than using <= on the
  // raw timestamp (which would silently exclude same-day afternoon slots).
  if (dateFrom) query = query.gte('scheduled_at', `${dateFrom}T00:00:00.000Z`);
  if (dateTo) {
    const nextDay = new Date(`${dateTo}T00:00:00.000Z`);
    nextDay.setUTCDate(nextDay.getUTCDate() + 1);
    query = query.lt('scheduled_at', nextDay.toISOString());
  }

  const { data: appointments, error, count } = await query
    .order(orderColumn, { ascending: orderDir === 'asc' })
    .range(offset, offset + limit - 1);

  if (error) throw new DatabaseError(error.message);

  const normalized = (appointments || []).map((appt) => {
    const scheduled = appt.scheduled_at ? new Date(appt.scheduled_at) : null;
    return {
      ...appt,
      appointmentDate: scheduled ? scheduled.toISOString().split('T')[0] : null,
      appointmentTime: scheduled ? scheduled.toISOString().split('T')[1].slice(0, 5) : null,
      clinicId: appt.department_id,
      // FIX: resolve department name (clinicName) via the departments join,
      // same shape as clinicianName, so the edit dialog can pre-fill it.
      clinicName: appt.departments?.name ?? null,
      clinicianName: appt.profiles?.full_name,
      patientName: appt.patients
        ? `${appt.patients.first_name} ${appt.patients.last_name}`.trim()
        : null,
    };
  });

  res.json({
    success: true,
    data: normalized,
    pagination: {
      page: parseInt(page),
      limit: parseInt(limit),
      total: count,
      pages: Math.ceil(count / limit),
    },
  });
});

// ── exportAppointments ─────────────────────────────────────────────────────────

const exportAppointments = asyncHandler(async (req, res) => {
  // Support optional combined export: ?includeQueue=true&dept=...&status=...
  const includeQueue = (req.query.includeQueue || '').toString().toLowerCase() === 'true' ||
    req.query.includeQueue === '1';

  const { data: appointments, error } = await supabase
    .from('appointments')
    .select(
      `id, scheduled_at, appointment_type, status, reason, created_at, updated_at,
      patients(hospital_no, first_name, last_name),
      profiles:provider_id(full_name),
      departments(name, code)`
    )
    .order('scheduled_at', { ascending: true })
    .limit(10000);

  if (error) throw new DatabaseError(`Failed to fetch appointments: ${error.message}`);

  const csvParts = [];

  // Appointments section
  const header = [
    'appointmentId',
    'patientName',
    'hospitalNo',
    'appointmentDate',
    'appointmentTime',
    'scheduledAt',
    'appointmentType',
    'status',
    'clinicName',
    'clinicianName',
    'reason',
    'createdAt',
    'updatedAt',
  ];

  const rows = (appointments || []).map((appt) => {
    const scheduled = appt.scheduled_at ? new Date(appt.scheduled_at) : null;
    const patientName = appt.patients
      ? `${appt.patients.first_name} ${appt.patients.last_name}`.trim()
      : '';
    return [
      appt.id,
      patientName,
      appt.patients?.hospital_no || '',
      scheduled ? scheduled.toISOString().split('T')[0] : '',
      scheduled ? scheduled.toISOString().split('T')[1].slice(0, 5) : '',
      appt.scheduled_at || '',
      appt.appointment_type || '',
      appt.status || '',
      appt.departments?.name || '',
      appt.profiles?.full_name || '',
      appt.reason || '',
      appt.created_at || '',
      appt.updated_at || '',
    ];
  });

  csvParts.push('Appointments');
  csvParts.push(header.join(','));
  csvParts.push(...rows.map((row) => row.map((cell) => `"${String(cell).replace(/"/g, '""')}"`).join(',')));

  // Optionally append queue entries
  if (includeQueue) {
    const dept = req.query.dept;
    const status = req.query.status;

    let queueQuery = supabase
      .from('queue_entries')
      .select(`id, appointment_id, patient_id, status, check_in_time, called_at, consultation_start, consultation_end, appointments(scheduled_at, appointment_type, reason), patients(hospital_no, first_name, last_name)`);

    if (dept) queueQuery = queueQuery.eq('department_id', dept);
    if (status) {
      const statuses = status.split(',').map((s) => s.trim()).filter(Boolean);
      queueQuery = queueQuery.in('status', statuses);
    }

    const { data: queueEntries, error: qErr } = await queueQuery.order('check_in_time', { ascending: true }).limit(10000);
    if (qErr) throw new DatabaseError(`Failed to fetch queue entries: ${qErr.message}`);

    const qHeader = ['queueId','appointmentId','patientName','hospitalNo','checkInTime','calledAt','status','scheduledAt','appointmentType','reason'];
    const qRows = (queueEntries || []).map((qe) => {
      const scheduled = qe.appointments?.scheduled_at ? new Date(qe.appointments.scheduled_at) : null;
      const patientName = qe.patients ? `${qe.patients.first_name} ${qe.patients.last_name}`.trim() : '';
      return [
        qe.id,
        qe.appointment_id || '',
        patientName,
        qe.patients?.hospital_no || '',
        qe.check_in_time || '',
        qe.called_at || '',
        qe.status || '',
        scheduled ? scheduled.toISOString() : '',
        qe.appointments?.appointment_type || '',
        qe.appointments?.reason || '',
      ];
    });

    csvParts.push('');
    csvParts.push('QueueEntries');
    csvParts.push(qHeader.join(','));
    csvParts.push(...qRows.map((r) => r.map((c) => `"${String(c).replace(/"/g, '""')}"`).join(',')));
  }

  const csvLines = csvParts.join('\n');

  res.setHeader('Content-Type', 'text/csv');
  res.setHeader('Content-Disposition', 'attachment; filename="appointments_export.csv"');
  res.status(200).send(csvLines);
});

/**
 * GET /api/appointments/changes
 * Delta pull for the offline sync engine — same pattern as
 * GET /api/patients/changes / GET /api/queue/changes.
 */
const getAppointmentChanges = asyncHandler(async (req, res) => {
  const { since, cursor, limit } = req.validated;

  // Joins mirror searchAppointments's select shape — without these the
  // offline cache only has patient_id/provider_id/department_id, and the
  // appointments screen would show raw UUIDs instead of names. Missed in
  // the first cut of this endpoint; fixed after it surfaced as ID-only
  // rows in the app (same issue as getQueueChanges).
  let query = supabase
    .from('appointments')
    .select(`
      *,
      patients(hospital_no, first_name, last_name),
      profiles:provider_id(full_name),
      departments(name, code)
    `)
    .order('updated_at', { ascending: true })
    .order('id', { ascending: true })
    .limit(limit);

  if (since) query = query.gte('updated_at', since);
  if (cursor) query = query.gt('id', cursor);

  const { data: appointments, error } = await query;
  if (error) throw new DatabaseError(`Failed to fetch appointment changes: ${error.message}`);

  const hasMore = appointments.length === limit;
  const last = appointments[appointments.length - 1];

  res.status(200).json({
    success: true,
    data: appointments.map((a) => ({
      ...a,
      patient_hospital_no: a.patients?.hospital_no ?? null,
      patient_first_name: a.patients?.first_name ?? null,
      patient_last_name: a.patients?.last_name ?? null,
      provider_full_name: a.profiles?.full_name ?? null,
      department_name: a.departments?.name ?? null,
      department_code: a.departments?.code ?? null,
      patients: undefined,
      profiles: undefined,
      departments: undefined,
    })),
    pagination: {
      hasMore,
      nextCursor: hasMore ? last?.id ?? null : null,
      lastUpdatedAt: last?.updated_at ?? since ?? null,
    },
  });
});

module.exports = {
  bookAppointment,
  getAppointment,
  searchAppointments,
  getPatientAppointments,
  updateAppointment,
  cancelAppointment,
  getClinicQueue,
  checkInPatient,
  completeAppointment,
  exportAppointments,
  getAppointmentChanges,
};
