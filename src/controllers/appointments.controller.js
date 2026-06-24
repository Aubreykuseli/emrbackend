const { supabase } = require('../config/supabase');
const {
  NotFoundError,
  DatabaseError,
  ValidationError,
  asyncHandler,
} = require('../utils/errors');

/**
 * Appointments & Queue Management Controller
 */

/**
 * Book appointment
 * POST /api/appointments
 */
const bookAppointment = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const {
    patientId,
    clinicId,
    clinicianId,
    appointmentDate,
    appointmentTime,
    reason,
    appointmentType,
  } = req.validated;

  // Verify patient exists
  const { data: patient } = await supabase
    .from('patients')
    .select('id, hospital_no')
    .eq('id', patientId)
    .single();

  if (!patient) {
    throw new NotFoundError('Patient not found');
  }

  // Create appointment
  const { data: appointment, error } = await supabase
    .from('appointments')
    .insert([
      {
        patient_id: patientId,
        clinic_id: clinicId,
        clinician_id: clinicianId || null,
        appointment_date: appointmentDate,
        appointment_time: appointmentTime,
        reason: reason || null,
        appointment_type: appointmentType || 'consultation',
        booked_by_id: userId,
        status: 'scheduled',
      },
    ])
    .select()
    .single();

  if (error) throw new DatabaseError(error.message);

  // Audit log
  await supabase.from('audit_logs').insert([
    {
      user_id: userId,
      action: 'CREATE',
      table_name: 'appointments',
      record_id: appointment.id,
      changes: { appointment_date: appointmentDate, patient_id: patientId },
      ip_address: req.ip,
    },
  ]);

  res.status(201).json({
    success: true,
    message: 'Appointment booked successfully',
    data: {
      appointmentId: appointment.id,
      patientId: appointment.patient_id,
      appointmentDate: appointment.appointment_date,
      appointmentTime: appointment.appointment_time,
      reason: appointment.reason,
      status: appointment.status,
      bookedAt: appointment.created_at,
    },
  });
});

/**
 * Get appointment details
 * GET /api/appointments/:id
 */
const getAppointment = asyncHandler(async (req, res) => {
  const { id } = req.params;

  const { data: appointment, error } = await supabase
    .from('appointments')
    .select(`
      *,
      patients(hospital_no, first_name, last_name),
      profiles:clinician_id(full_name, employee_no)
    `)
    .eq('id', id)
    .single();

  if (error || !appointment) {
    throw new NotFoundError('Appointment not found');
  }

  res.json({
    success: true,
    data: appointment,
  });
});

/**
 * Get patient's appointments
 * GET /api/appointments/patient/:patientId
 */
const getPatientAppointments = asyncHandler(async (req, res) => {
  const { patientId } = req.params;
  const { page = 1, limit = 20 } = req.query;
  const offset = (page - 1) * limit;

  const { data: appointments, error, count } = await supabase
    .from('appointments')
    .select(
      `
      id, appointment_date, appointment_time, reason, appointment_type, status, created_at,
      profiles:clinician_id(full_name)
    `,
      { count: 'exact' }
    )
    .eq('patient_id', patientId)
    .order('appointment_date', { ascending: true })
    .range(offset, offset + limit - 1);

  if (error) throw new DatabaseError(error.message);

  res.json({
    success: true,
    data: appointments,
    pagination: {
      page: parseInt(page),
      limit: parseInt(limit),
      total: count,
      pages: Math.ceil(count / limit),
    },
  });
});

/**
 * Update appointment
 * PUT /api/appointments/:id
 */
const updateAppointment = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const { id } = req.params;
  const { appointmentDate, appointmentTime, reason } = req.validated;

  const { data: appointment, error } = await supabase
    .from('appointments')
    .update({
      appointment_date: appointmentDate || undefined,
      appointment_time: appointmentTime || undefined,
      reason: reason || undefined,
    })
    .eq('id', id)
    .select()
    .single();

  if (error || !appointment) {
    throw new NotFoundError('Appointment not found');
  }

  // Audit log
  await supabase.from('audit_logs').insert([
    {
      user_id: userId,
      action: 'UPDATE',
      table_name: 'appointments',
      record_id: id,
      changes: { appointment_date: appointmentDate, appointment_time: appointmentTime },
      ip_address: req.ip,
    },
  ]);

  res.json({
    success: true,
    message: 'Appointment updated successfully',
    data: appointment,
  });
});

/**
 * Cancel appointment
 * POST /api/appointments/:id/cancel
 */
const cancelAppointment = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const { id } = req.params;
  const { cancellationReason } = req.validated;

  const { data: appointment, error } = await supabase
    .from('appointments')
    .update({
      status: 'cancelled',
      cancellation_reason: cancellationReason || null,
      cancelled_at: new Date().toISOString(),
      cancelled_by_id: userId,
    })
    .eq('id', id)
    .select()
    .single();

  if (error || !appointment) {
    throw new NotFoundError('Appointment not found');
  }

  // Audit log
  await supabase.from('audit_logs').insert([
    {
      user_id: userId,
      action: 'CANCEL',
      table_name: 'appointments',
      record_id: id,
      changes: { status: 'cancelled', cancellation_reason: cancellationReason },
      ip_address: req.ip,
    },
  ]);

  res.json({
    success: true,
    message: 'Appointment cancelled successfully',
    data: {
      appointmentId: appointment.id,
      status: appointment.status,
      cancelledAt: appointment.cancelled_at,
    },
  });
});

/**
 * Get clinic queue
 * GET /api/appointments/clinic/:clinicId/queue
 */
const getClinicQueue = asyncHandler(async (req, res) => {
  const { clinicId } = req.params;

  const { data: queue, error } = await supabase
    .from('appointments')
    .select(`
      id, appointment_time, status, checked_in_at,
      patients(hospital_no, first_name, last_name)
    `)
    .eq('clinic_id', clinicId)
    .in('status', ['scheduled', 'checked_in'])
    .order('appointment_time', { ascending: true });

  if (error) throw new DatabaseError(error.message);

  res.json({
    success: true,
    data: queue,
    total: queue.length,
  });
});

/**
 * Check in patient
 * POST /api/appointments/check-in
 */
const checkInPatient = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const { appointmentId } = req.validated;

  const { data: appointment, error } = await supabase
    .from('appointments')
    .update({
      status: 'checked_in',
      checked_in_at: new Date().toISOString(),
      checked_in_by_id: userId,
    })
    .eq('id', appointmentId)
    .select()
    .single();

  if (error || !appointment) {
    throw new NotFoundError('Appointment not found');
  }

  // Audit log
  await supabase.from('audit_logs').insert([
    {
      user_id: userId,
      action: 'CHECK_IN',
      table_name: 'appointments',
      record_id: appointmentId,
      changes: { status: 'checked_in', checked_in_at: appointment.checked_in_at },
      ip_address: req.ip,
    },
  ]);

  res.json({
    success: true,
    message: 'Patient checked in successfully',
    data: {
      appointmentId: appointment.id,
      status: appointment.status,
      checkedInAt: appointment.checked_in_at,
    },
  });
});

/**
 * Complete appointment
 * POST /api/appointments/complete
 */
const completeAppointment = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const { appointmentId } = req.validated;

  const { data: appointment, error } = await supabase
    .from('appointments')
    .update({
      status: 'completed',
      completed_at: new Date().toISOString(),
      completed_by_id: userId,
    })
    .eq('id', appointmentId)
    .select()
    .single();

  if (error || !appointment) {
    throw new NotFoundError('Appointment not found');
  }

  // Audit log
  await supabase.from('audit_logs').insert([
    {
      user_id: userId,
      action: 'COMPLETE',
      table_name: 'appointments',
      record_id: appointmentId,
      changes: { status: 'completed', completed_at: appointment.completed_at },
      ip_address: req.ip,
    },
  ]);

  res.json({
    success: true,
    message: 'Appointment completed successfully',
    data: {
      appointmentId: appointment.id,
      status: appointment.status,
      completedAt: appointment.completed_at,
    },
  });
});

/**
 * Update queue status
 * PUT /api/appointments/queue/:queueId/status
 * Update queue entry status: called, fast-tracked, skipped, completed, in_consultation
 */
const updateQueueStatus = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const { queueId } = req.params;
  const { status, notes } = req.validated;

  // Validate status
  const validStatuses = ['waiting', 'called', 'in_consultation', 'completed', 'skipped', 'fast_tracked'];
  if (!validStatuses.includes(status)) {
    throw new ValidationError(`Invalid status. Valid options: ${validStatuses.join(', ')}`);
  }

  // Build update object
  const updateData = { status };
  
  if (status === 'called') {
    updateData.called_at = new Date().toISOString();
  } else if (status === 'in_consultation') {
    updateData.consultation_start = new Date().toISOString();
  } else if (status === 'completed') {
    updateData.consultation_end = new Date().toISOString();
  }

  if (notes) {
    updateData.notes = notes;
  }

  const { data: queueEntry, error } = await supabase
    .from('queue_entries')
    .update(updateData)
    .eq('id', queueId)
    .select()
    .single();

  if (error || !queueEntry) {
    throw new NotFoundError('Queue entry not found');
  }

  // Audit log
  await supabase.from('audit_logs').insert([
    {
      user_id: userId,
      action: 'UPDATE_QUEUE_STATUS',
      table_name: 'queue_entries',
      record_id: queueId,
      new_data: queueEntry,
      ip_address: req.ip,
    },
  ]);

  res.json({
    success: true,
    message: `Queue status updated to ${status}`,
    data: queueEntry,
  });
});

module.exports = {
  bookAppointment,
  getAppointment,
  getPatientAppointments,
  updateAppointment,
  cancelAppointment,
  getClinicQueue,
  checkInPatient,
  completeAppointment,
  updateQueueStatus,
};
