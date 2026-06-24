const { createClient } = require('@supabase/supabase-js');
const { AppError, asyncHandler } = require('../utils/errors');

const supabase = createClient(
  process.env.SUPABASE_URL,
  process.env.SUPABASE_SERVICE_ROLE_KEY
);

/**
 * Queue Management Controller
 * Patient queue tracking, check-in, status updates
 */

/**
 * POST /api/queue/checkin
 * Check in patient to queue
 * Body: { appointment_id, department_id }
 */
exports.checkInPatient = asyncHandler(async (req, res) => {
  const { appointmentId, departmentId } = req.validated;
  const user_id = req.user.id;

  if (!appointmentId) {
    throw new AppError('appointmentId is required', 400);
  }

  // Get appointment
  const { data: appointment } = await supabase
    .from('appointments')
    .select('patient_id, appointment_time, status')
    .eq('id', appointmentId)
    .single();

  if (!appointment) {
    throw new AppError('Appointment not found', 404);
  }

  if (appointment.status !== 'scheduled') {
    throw new AppError('Appointment is not in scheduled status', 400);
  }

  // Create or update queue entry
  const { data: queueEntry, error } = await supabase
    .from('queue_entries')
    .upsert([{
      appointment_id: appointmentId,
      patient_id: appointment.patient_id,
      department_id: departmentId,
      status: 'waiting',
      checkin_time: new Date().toISOString(),
      created_by: user_id,
    }], {
      onConflict: 'appointment_id',
    })
    .select()
    .single();

  if (error) throw new AppError(error.message, 500);

  // Update appointment status
  await supabase
    .from('appointments')
    .update({ status: 'checked_in', updated_at: new Date().toISOString() })
    .eq('id', appointment_id);

  // Audit log
  await supabase.from('audit_logs').insert([{
    user_id,
    entity_type: 'queue_entry',
    entity_id: queueEntry.id,
    action: 'checkin',
    description: `Patient checked in to queue: ${appointment.patient_id}`,
    timestamp: new Date().toISOString(),
  }]);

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

  let query = supabase
    .from('queue_entries')
    .select(`
      id, appointment_id, patient_id, status, checkin_time, called_time, 
      in_consultation_time, completed_time,
      appointments(appointment_time),
      patients(hospital_no, first_name, last_name)
    `)
    .eq('department_id', dept);

  if (status) {
    const statuses = status.split(',');
    query = query.in('status', statuses);
  }

  const { data: queueEntries, error } = await query.order('checkin_time', { ascending: true });

  if (error) throw new AppError(error.message, 500);

  // Add queue position
  const enriched = queueEntries.map((entry, index) => ({
    ...entry,
    queue_position: index + 1,
    wait_time_minutes: entry.called_time 
      ? Math.round((new Date(entry.called_time) - new Date(entry.checkin_time)) / 60000)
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
 * Body: {} (marks as 'called')
 */
exports.callPatient = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const user_id = req.user.id;

  const { data: queueEntry, error } = await supabase
    .from('queue_entries')
    .update({
      status: 'called',
      called_time: new Date().toISOString(),
      called_by: user_id,
    })
    .eq('id', id)
    .select()
    .single();

  if (error) throw new AppError('Queue entry not found', 404);

  // Audit log
  await supabase.from('audit_logs').insert([{
    user_id,
    entity_type: 'queue_entry',
    entity_id: id,
    action: 'call',
    description: `Patient called from queue`,
    timestamp: new Date().toISOString(),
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
 * Status: waiting, called, in_consultation, completed, skipped, fast_tracked
 */
exports.updateQueueStatus = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const { status, notes } = req.validated;
  const user_id = req.user.id;

  const validStatuses = ['waiting', 'called', 'in_consultation', 'completed', 'skipped', 'fast_tracked'];
  if (!validStatuses.includes(status)) {
    throw new AppError(`Invalid status. Must be one of: ${validStatuses.join(', ')}`, 400);
  }

  const updateData = {
    status,
    notes: notes || null,
    updated_at: new Date().toISOString(),
  };

  // Add timestamp based on status
  if (status === 'in_consultation') {
    updateData.in_consultation_time = new Date().toISOString();
  } else if (status === 'completed') {
    updateData.completed_time = new Date().toISOString();
  }

  const { data: queueEntry, error } = await supabase
    .from('queue_entries')
    .update(updateData)
    .eq('id', id)
    .select()
    .single();

  if (error) throw new AppError('Queue entry not found', 404);

  // Update appointment status
  if (queueEntry.appointment_id) {
    const appointmentStatus = {
      'in_consultation': 'in_progress',
      'completed': 'completed',
      'skipped': 'skipped',
      'fast_tracked': 'fast_tracked',
    }[status];

    if (appointmentStatus) {
      await supabase
        .from('appointments')
        .update({ status: appointmentStatus, updated_at: new Date().toISOString() })
        .eq('id', queueEntry.appointment_id);
    }
  }

  // Audit log
  await supabase.from('audit_logs').insert([{
    user_id,
    entity_type: 'queue_entry',
    entity_id: id,
    action: 'status_update',
    description: `Queue status changed to: ${status}`,
    timestamp: new Date().toISOString(),
  }]);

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

  if (error) throw new AppError('Queue entry not found', 404);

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

  const { data: entries } = await supabase
    .from('queue_entries')
    .select('status, checkin_time, called_time, completed_time')
    .eq('department_id', deptId);

  if (!entries) {
    throw new AppError('No queue data for department', 404);
  }

  const stats = {
    total_in_queue: entries.filter(e => e.status === 'waiting').length,
    total_called: entries.filter(e => e.status === 'called').length,
    total_in_consultation: entries.filter(e => e.status === 'in_consultation').length,
    total_completed: entries.filter(e => e.status === 'completed').length,
    average_wait_time: entries
      .filter(e => e.called_time && e.checkin_time)
      .reduce((sum, e) => sum + (new Date(e.called_time) - new Date(e.checkin_time)), 0) / entries.length / 60000,
  };

  res.status(200).json({
    success: true,
    department_id: deptId,
    data: stats,
  });
});
