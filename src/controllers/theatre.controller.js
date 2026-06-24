const { supabase } = require('../config/supabase');
const {
  NotFoundError,
  DatabaseError,
  ValidationError,
  asyncHandler,
} = require('../utils/errors');

/**
 * Theatre & Procedures Controller
 */

/**
 * Book theatre slot
 * POST /api/theatre/bookings
 */
const bookTheatre = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const {
    patientId,
    encounterId,
    theatreRoomId,
    procedureName,
    scheduledDate,
    scheduledTime,
    estimatedDuration,
    surgeonId,
    anesthetistId,
    procedureCategory,
    priorityLevel,
    preOpChecklist,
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

  // Check theatre room availability
  const { data: existingBooking } = await supabase
    .from('theatre_bookings')
    .select('id')
    .eq('theatre_room_id', theatreRoomId)
    .eq('scheduled_date', scheduledDate)
    .in('status', ['scheduled', 'in_progress']);

  if (existingBooking && existingBooking.length > 0) {
    throw new ValidationError('Theatre room not available for selected time slot');
  }

  // Create booking
  const { data: booking, error } = await supabase
    .from('theatre_bookings')
    .insert([
      {
        patient_id: patientId,
        encounter_id: encounterId || null,
        theatre_room_id: theatreRoomId,
        procedure_name: procedureName,
        scheduled_date: scheduledDate,
        scheduled_time: scheduledTime,
        estimated_duration: estimatedDuration,
        surgeon_id: surgeonId,
        anesthetist_id: anesthetistId,
        procedure_category: procedureCategory,
        priority_level: priorityLevel || 'routine',
        pre_op_checklist_complete: preOpChecklist || false,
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
      action: 'BOOK_THEATRE',
      table_name: 'theatre_bookings',
      record_id: booking.id,
      changes: { procedure_name: procedureName, scheduled_date: scheduledDate },
      ip_address: req.ip,
    },
  ]);

  res.status(201).json({
    success: true,
    message: 'Theatre slot booked successfully',
    data: {
      bookingId: booking.id,
      patientId: booking.patient_id,
      procedureName: booking.procedure_name,
      scheduledDate: booking.scheduled_date,
      scheduledTime: booking.scheduled_time,
      estimatedDuration: booking.estimated_duration,
      status: booking.status,
      bookedAt: booking.created_at,
    },
  });
});

/**
 * Get theatre booking details
 * GET /api/theatre/bookings/:id
 */
const getTheatreBooking = asyncHandler(async (req, res) => {
  const { id } = req.params;

  const { data: booking, error } = await supabase
    .from('theatre_bookings')
    .select(`
      *,
      patients(hospital_no, first_name, last_name),
      profiles:surgeon_id(full_name, employee_no),
      anesthetist:profiles!theatre_bookings_anesthetist_id_fkey(full_name)
    `)
    .eq('id', id)
    .single();

  if (error || !booking) {
    throw new NotFoundError('Theatre booking not found');
  }

  res.json({
    success: true,
    data: booking,
  });
});

/**
 * Get theatre schedule/availability
 * GET /api/theatre/schedule
 */
const getTheatreSchedule = asyncHandler(async (req, res) => {
  const { theatreId, date } = req.query;

  let query = supabase
    .from('theatre_bookings')
    .select(`
      id, procedure_name, scheduled_time, estimated_duration, status,
      patients(first_name, last_name),
      theatre_rooms(room_number, theatre_name)
    `)
    .eq('status', 'scheduled');

  if (theatreId) {
    query = query.eq('theatre_room_id', theatreId);
  }

  if (date) {
    query = query.eq('scheduled_date', date);
  }

  const { data: bookings, error } = await query.order('scheduled_time');

  if (error) throw new DatabaseError(error.message);

  res.json({
    success: true,
    data: bookings,
    total: bookings.length,
  });
});

/**
 * Update theatre booking
 * PUT /api/theatre/bookings/:id
 */
const updateBooking = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const { id } = req.params;
  const { scheduledDate, scheduledTime, preOpChecklist, status } = req.validated;

  const { data: booking, error } = await supabase
    .from('theatre_bookings')
    .update({
      scheduled_date: scheduledDate || undefined,
      scheduled_time: scheduledTime || undefined,
      pre_op_checklist_complete: preOpChecklist !== undefined ? preOpChecklist : undefined,
      status: status || undefined,
    })
    .eq('id', id)
    .select()
    .single();

  if (error || !booking) {
    throw new NotFoundError('Theatre booking not found');
  }

  // Audit log
  await supabase.from('audit_logs').insert([
    {
      user_id: userId,
      action: 'UPDATE',
      table_name: 'theatre_bookings',
      record_id: id,
      changes: { scheduled_date: scheduledDate, status },
      ip_address: req.ip,
    },
  ]);

  res.json({
    success: true,
    message: 'Theatre booking updated successfully',
    data: booking,
  });
});

/**
 * Create procedure note
 * POST /api/theatre/procedures
 */
const createProcedureNote = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const {
    bookingId,
    incisionType,
    findings,
    procedurePerformed,
    complications,
    estimatedBloodLoss,
    swabsCount,
    instrumentsCount,
    closureType,
    postOpInstructions,
  } = req.validated;

  // Verify booking exists
  const { data: booking } = await supabase
    .from('theatre_bookings')
    .select('id, patient_id')
    .eq('id', bookingId)
    .single();

  if (!booking) {
    throw new NotFoundError('Theatre booking not found');
  }

  // Create procedure note
  const { data: note, error } = await supabase
    .from('procedure_notes')
    .insert([
      {
        theatre_booking_id: bookingId,
        patient_id: booking.patient_id,
        incision_type: incisionType,
        findings: findings,
        procedure_performed: procedurePerformed,
        complications: complications || null,
        estimated_blood_loss: estimatedBloodLoss,
        swabs_count: swabsCount,
        instruments_count: instrumentsCount,
        closure_type: closureType,
        post_op_instructions: postOpInstructions,
        surgeon_id: userId,
        note_status: 'completed',
      },
    ])
    .select()
    .single();

  if (error) throw new DatabaseError(error.message);

  // Update booking status
  await supabase
    .from('theatre_bookings')
    .update({ status: 'completed' })
    .eq('id', bookingId);

  // Audit log
  await supabase.from('audit_logs').insert([
    {
      user_id: userId,
      action: 'CREATE_PROCEDURE_NOTE',
      table_name: 'procedure_notes',
      record_id: note.id,
      changes: { booking_id: bookingId, complications },
      ip_address: req.ip,
    },
  ]);

  res.status(201).json({
    success: true,
    message: 'Procedure note created successfully',
    data: {
      noteId: note.id,
      bookingId: note.theatre_booking_id,
      procedurePerformed: note.procedure_performed,
      complications: note.complications,
      estimatedBloodLoss: note.estimated_blood_loss,
      status: note.note_status,
      createdAt: note.created_at,
    },
  });
});

/**
 * Get procedure note details
 * GET /api/theatre/procedures/:id
 */
const getProcedureNote = asyncHandler(async (req, res) => {
  const { id } = req.params;

  const { data: note, error } = await supabase
    .from('procedure_notes')
    .select(`
      *,
      theatre_bookings(procedure_name, scheduled_date),
      patients(hospital_no, first_name, last_name),
      profiles:surgeon_id(full_name, employee_no)
    `)
    .eq('id', id)
    .single();

  if (error || !note) {
    throw new NotFoundError('Procedure note not found');
  }

  res.json({
    success: true,
    data: note,
  });
});

/**
 * Record anesthesia details
 * POST /api/theatre/anesthesia
 */
const recordAnesthesia = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const {
    bookingId,
    anesthesiaType,
    inductionAgent,
    maintenanceAgent,
    airwayManagement,
    preOpAssessment,
    complications,
    totalDuration,
  } = req.validated;

  // Verify booking exists
  const { data: booking } = await supabase
    .from('theatre_bookings')
    .select('id, patient_id')
    .eq('id', bookingId)
    .single();

  if (!booking) {
    throw new NotFoundError('Theatre booking not found');
  }

  // Create anesthesia record
  const { data: anesthesia, error } = await supabase
    .from('anesthesia_records')
    .insert([
      {
        theatre_booking_id: bookingId,
        patient_id: booking.patient_id,
        anesthesia_type: anesthesiaType,
        induction_agent: inductionAgent,
        maintenance_agent: maintenanceAgent,
        airway_management: airwayManagement,
        pre_op_assessment: preOpAssessment,
        complications: complications || null,
        total_duration: totalDuration,
        anesthetist_id: userId,
        record_status: 'completed',
      },
    ])
    .select()
    .single();

  if (error) throw new DatabaseError(error.message);

  // Audit log
  await supabase.from('audit_logs').insert([
    {
      user_id: userId,
      action: 'RECORD_ANESTHESIA',
      table_name: 'anesthesia_records',
      record_id: anesthesia.id,
      changes: { anesthesia_type: anesthesiaType, complications },
      ip_address: req.ip,
    },
  ]);

  res.status(201).json({
    success: true,
    message: 'Anesthesia record created successfully',
    data: {
      anesthesiaId: anesthesia.id,
      bookingId: anesthesia.theatre_booking_id,
      anesthesiaType: anesthesia.anesthesia_type,
      totalDuration: anesthesia.total_duration,
      complications: anesthesia.complications,
      status: anesthesia.record_status,
      createdAt: anesthesia.created_at,
    },
  });
});

/**
 * Get anesthesia record
 * GET /api/theatre/anesthesia/:id
 */
const getAnesthesiaRecord = asyncHandler(async (req, res) => {
  const { id } = req.params;

  const { data: anesthesia, error } = await supabase
    .from('anesthesia_records')
    .select(`
      *,
      patients(hospital_no, first_name, last_name),
      theatre_bookings(procedure_name),
      profiles:anesthetist_id(full_name, employee_no)
    `)
    .eq('id', id)
    .single();

  if (error || !anesthesia) {
    throw new NotFoundError('Anesthesia record not found');
  }

  res.json({
    success: true,
    data: anesthesia,
  });
});

/**
 * Close theatre case
 * POST /api/theatre/close
 */
const closeTheatreCase = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const { bookingId, postOpDiagnosis, followUpNotes } = req.validated;

  const { data: booking, error } = await supabase
    .from('theatre_bookings')
    .update({
      status: 'closed',
      post_op_diagnosis: postOpDiagnosis,
      follow_up_notes: followUpNotes,
      closed_at: new Date().toISOString(),
      closed_by_id: userId,
    })
    .eq('id', bookingId)
    .select()
    .single();

  if (error || !booking) {
    throw new NotFoundError('Theatre booking not found');
  }

  // Audit log
  await supabase.from('audit_logs').insert([
    {
      user_id: userId,
      action: 'CLOSE_CASE',
      table_name: 'theatre_bookings',
      record_id: bookingId,
      changes: { status: 'closed', post_op_diagnosis: postOpDiagnosis },
      ip_address: req.ip,
    },
  ]);

  res.json({
    success: true,
    message: 'Theatre case closed successfully',
    data: {
      bookingId: booking.id,
      status: booking.status,
      closedAt: booking.closed_at,
      postOpDiagnosis: booking.post_op_diagnosis,
    },
  });
});

module.exports = {
  bookTheatre,
  getTheatreBooking,
  getTheatreSchedule,
  updateBooking,
  createProcedureNote,
  getProcedureNote,
  recordAnesthesia,
  getAnesthesiaRecord,
  closeTheatreCase,
};
