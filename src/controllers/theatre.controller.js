const { supabase } = require('../config/supabase');
const {
  NotFoundError,
  DatabaseError,
  ValidationError,
  asyncHandler,
} = require('../utils/errors');

/**
 * Theatre & Procedures Controller
 *
 * FIX (theatre screen build-out): this whole file previously targeted
 * columns/tables that do not exist on the real schema — theatre_room_id
 * + a theatre_rooms join, procedure_category, priority_level,
 * pre_op_checklist_complete, booked_by_id, post_op_diagnosis,
 * follow_up_notes, closed_at/closed_by_id, and an anesthesia_records
 * table/columns that don't match anaesthesia_records. See
 * migrations/must_database.sql for the actual `theatre_bookings` /
 * `anaesthesia_records` definitions this was rewritten against. A
 * GET /api/theatre/bookings list endpoint (search/filter/sort/paginate)
 * has also been added — there was previously no way to list bookings at
 * all, only fetch one by id or query the same-day schedule.
 */

const toBookingSummary = (b) => ({
  bookingId: b.id,
  patientId: b.patient_id,
  patientName: b.patients ? `${b.patients.first_name ?? ''} ${b.patients.last_name ?? ''}`.trim() : null,
  hospitalNo: b.patients?.hospital_no ?? null,
  procedureName: b.procedure_name,
  icdProcedureCode: b.icd_procedure_code,
  theatreNo: b.theatre_no,
  scheduledDate: b.scheduled_date,
  scheduledTime: b.scheduled_time,
  durationMinutes: b.duration_minutes,
  urgency: b.urgency,
  surgeonId: b.surgeon_id,
  surgeonName: b.surgeon?.full_name ?? null,
  anaesthetistId: b.anaesthetist_id,
  anaesthetistName: b.anaesthetist?.full_name ?? null,
  scrubNurseId: b.scrub_nurse_id,
  preOpChecklistDone: b.pre_op_checklist_done,
  consentObtained: b.consent_obtained,
  fastingConfirmed: b.fasting_confirmed,
  allergyChecked: b.allergy_checked,
  siteMarked: b.site_marked,
  status: b.status,
  cancellationReason: b.cancellation_reason,
  createdAt: b.created_at,
});

/**
 * Book theatre slot
 * POST /api/theatre/bookings
 */
const bookTheatre = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const {
    patientId,
    encounterId,
    admissionId,
    procedureName,
    icdProcedureCode,
    theatreNo,
    scheduledDate,
    scheduledTime,
    durationMinutes,
    urgency,
    surgeonId,
    anaesthetistId,
    scrubNurseId,
    preOpChecklistDone,
    consentObtained,
    fastingConfirmed,
    allergyChecked,
    siteMarked,
  } = req.validated;

  const { data: patient } = await supabase
    .from('patients')
    .select('id, hospital_no')
    .eq('id', patientId)
    .single();

  if (!patient) {
    throw new NotFoundError('Patient not found');
  }

  // Check theatre availability for that room/date — a booked or
  // in-progress case already holding the same theatre_no that day blocks
  // a new one.
  const { data: existingBooking } = await supabase
    .from('theatre_bookings')
    .select('id')
    .eq('theatre_no', theatreNo)
    .eq('scheduled_date', scheduledDate)
    .in('status', ['booked', 'in_progress']);

  if (existingBooking && existingBooking.length > 0) {
    throw new ValidationError('Theatre not available for the selected date');
  }

  const { data: booking, error } = await supabase
    .from('theatre_bookings')
    .insert([
      {
        patient_id: patientId,
        encounter_id: encounterId || null,
        admission_id: admissionId || null,
        procedure_name: procedureName,
        icd_procedure_code: icdProcedureCode || null,
        theatre_no: theatreNo,
        scheduled_date: scheduledDate,
        scheduled_time: scheduledTime,
        duration_minutes: durationMinutes || null,
        urgency: urgency || 'elective',
        surgeon_id: surgeonId || null,
        anaesthetist_id: anaesthetistId || null,
        scrub_nurse_id: scrubNurseId || null,
        pre_op_checklist_done: preOpChecklistDone || false,
        consent_obtained: consentObtained || false,
        fasting_confirmed: fastingConfirmed || false,
        allergy_checked: allergyChecked || false,
        site_marked: siteMarked || false,
        status: 'booked',
      },
    ])
    .select()
    .single();

  if (error) throw new DatabaseError(error.message);

  await supabase.from('audit_logs').insert([
    {
      user_id: userId,
      action: 'BOOK_THEATRE',
      table_name: 'theatre_bookings',
      record_id: booking.id,
      changes: { procedure_name: procedureName, scheduled_date: scheduledDate, theatre_no: theatreNo },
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
      theatreNo: booking.theatre_no,
      scheduledDate: booking.scheduled_date,
      scheduledTime: booking.scheduled_time,
      durationMinutes: booking.duration_minutes,
      urgency: booking.urgency,
      status: booking.status,
      createdAt: booking.created_at,
    },
  });
});

/**
 * Search / list theatre bookings
 * GET /api/theatre/bookings
 * Query params: search, page, limit, orderBy, orderDir, status, urgency
 */
const searchTheatreBookings = asyncHandler(async (req, res) => {
  const {
    search,
    page = 1,
    limit = 20,
    orderBy = 'scheduled_date',
    orderDir = 'desc',
    status,
    urgency,
  } = req.validated;

  const offset = (page - 1) * limit;

  let query = supabase
    .from('theatre_bookings')
    .select(
      `
      *,
      patients(hospital_no, first_name, last_name),
      surgeon:profiles!theatre_bookings_surgeon_id_fkey(full_name),
      anaesthetist:profiles!theatre_bookings_anaesthetist_id_fkey(full_name)
    `,
      { count: 'exact' }
    )
    .range(offset, offset + limit - 1);

  // Search by procedure name, theatre number, or patient name/hospital no.
  // Supabase can't OR across a joined table in one .or(), so patient
  // matches are resolved via a separate lookup and merged in as an
  // `id.in(...)` clause.
  if (search) {
    const { data: matchingPatients } = await supabase
      .from('patients')
      .select('id')
      .or(`first_name.ilike.%${search}%,last_name.ilike.%${search}%,hospital_no.ilike.%${search}%`)
      .limit(100);
    const patientIds = (matchingPatients || []).map((p) => p.id);

    const orClauses = [
      `procedure_name.ilike.%${search}%`,
      `theatre_no.ilike.%${search}%`,
    ];
    if (patientIds.length > 0) {
      orClauses.push(`patient_id.in.(${patientIds.join(',')})`);
    }
    query = query.or(orClauses.join(','));
  }

  if (status) {
    query = query.eq('status', status);
  }

  if (urgency) {
    query = query.eq('urgency', urgency);
  }

  const ascending = orderDir === 'asc';
  query = query.order(orderBy, { ascending });

  const { data: bookings, error, count } = await query;

  if (error) {
    throw new DatabaseError(`Failed to search theatre bookings: ${error.message}`);
  }

  res.status(200).json({
    success: true,
    data: (bookings || []).map(toBookingSummary),
    pagination: {
      currentPage: page,
      limit,
      total: count,
      totalPages: Math.ceil((count || 0) / limit),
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
      surgeon:profiles!theatre_bookings_surgeon_id_fkey(full_name, employee_no),
      anaesthetist:profiles!theatre_bookings_anaesthetist_id_fkey(full_name, employee_no)
    `)
    .eq('id', id)
    .single();

  if (error || !booking) {
    throw new NotFoundError('Theatre booking not found');
  }

  res.json({
    success: true,
    data: toBookingSummary(booking),
  });
});

/**
 * Get theatre schedule/availability
 * GET /api/theatre/schedule
 */
const getTheatreSchedule = asyncHandler(async (req, res) => {
  const { theatreNo, date } = req.query;

  let query = supabase
    .from('theatre_bookings')
    .select(`
      id, procedure_name, theatre_no, scheduled_time, duration_minutes, status,
      patients(first_name, last_name)
    `)
    .in('status', ['booked', 'in_progress']);

  if (theatreNo) {
    query = query.eq('theatre_no', theatreNo);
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
 * Update theatre booking — reschedule, assign staff, complete the pre-op
 * safety checklist, or transition status (including cancel).
 * PUT /api/theatre/bookings/:id
 */
const updateBooking = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const { id } = req.params;
  const {
    theatreNo,
    scheduledDate,
    scheduledTime,
    durationMinutes,
    urgency,
    surgeonId,
    anaesthetistId,
    scrubNurseId,
    preOpChecklistDone,
    consentObtained,
    fastingConfirmed,
    allergyChecked,
    siteMarked,
    status,
    cancellationReason,
  } = req.validated;

  if (status === 'cancelled' && !cancellationReason) {
    throw new ValidationError('cancellationReason is required when cancelling a booking');
  }

  const { data: booking, error } = await supabase
    .from('theatre_bookings')
    .update({
      theatre_no: theatreNo || undefined,
      scheduled_date: scheduledDate || undefined,
      scheduled_time: scheduledTime || undefined,
      duration_minutes: durationMinutes !== undefined ? durationMinutes : undefined,
      urgency: urgency || undefined,
      surgeon_id: surgeonId || undefined,
      anaesthetist_id: anaesthetistId || undefined,
      scrub_nurse_id: scrubNurseId || undefined,
      pre_op_checklist_done: preOpChecklistDone !== undefined ? preOpChecklistDone : undefined,
      consent_obtained: consentObtained !== undefined ? consentObtained : undefined,
      fasting_confirmed: fastingConfirmed !== undefined ? fastingConfirmed : undefined,
      allergy_checked: allergyChecked !== undefined ? allergyChecked : undefined,
      site_marked: siteMarked !== undefined ? siteMarked : undefined,
      status: status || undefined,
      cancellation_reason: cancellationReason || undefined,
    })
    .eq('id', id)
    .select()
    .single();

  if (error || !booking) {
    throw new NotFoundError('Theatre booking not found');
  }

  await supabase.from('audit_logs').insert([
    {
      user_id: userId,
      action: 'UPDATE',
      table_name: 'theatre_bookings',
      record_id: id,
      changes: { status, scheduled_date: scheduledDate, cancellation_reason: cancellationReason },
      ip_address: req.ip,
    },
  ]);

  res.json({
    success: true,
    message: 'Theatre booking updated successfully',
    data: toBookingSummary(booking),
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
    findings,
    procedurePerformed,
    complications,
    estimatedBloodLoss,
    postOpInstructions,
  } = req.validated;

  const { data: booking } = await supabase
    .from('theatre_bookings')
    .select('id, patient_id, encounter_id, procedure_name, anaesthetist_id')
    .eq('id', bookingId)
    .single();

  if (!booking) {
    throw new NotFoundError('Theatre booking not found');
  }

  // FIX: procedure_notes' real columns are procedure_name/procedure_date
  // (NOT NULL) plus technique/specimens_sent/surgeon_id/anaesthetist_id —
  // the previous insert wrote incision_type/note_status columns that
  // don't exist on this table and omitted the required procedure_name/
  // procedure_date, which would fail against the real database.
  const { data: note, error } = await supabase
    .from('procedure_notes')
    .insert([
      {
        patient_id: booking.patient_id,
        encounter_id: booking.encounter_id || null,
        theatre_booking_id: bookingId,
        procedure_name: booking.procedure_name || 'Procedure',
        procedure_date: new Date().toISOString(),
        findings: findings,
        technique: procedurePerformed,
        complications: complications || null,
        estimated_blood_loss_ml: estimatedBloodLoss ?? null,
        post_op_orders: postOpInstructions || null,
        surgeon_id: userId,
        anaesthetist_id: booking.anaesthetist_id || null,
      },
    ])
    .select()
    .single();

  if (error) throw new DatabaseError(error.message);

  await supabase
    .from('theatre_bookings')
    .update({ status: 'completed' })
    .eq('id', bookingId);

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
      procedurePerformed: note.technique,
      complications: note.complications,
      estimatedBloodLoss: note.estimated_blood_loss_ml,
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
 * Record anaesthesia details
 * POST /api/theatre/anesthesia
 */
const recordAnesthesia = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const {
    bookingId,
    asaGrade,
    airwayAssessment,
    typeOfAnaesthesia,
    inductionAgents,
    maintenanceAgents,
    intraoperativeEvents,
    reversalAgents,
    extubationTime,
    recoveryRoomNotes,
    postOpPainScore,
    nauseaVomiting,
  } = req.validated;

  const { data: booking } = await supabase
    .from('theatre_bookings')
    .select('id, patient_id')
    .eq('id', bookingId)
    .single();

  if (!booking) {
    throw new NotFoundError('Theatre booking not found');
  }

  const { data: anaesthesia, error } = await supabase
    .from('anaesthesia_records')
    .insert([
      {
        patient_id: booking.patient_id,
        theatre_booking_id: bookingId,
        asa_grade: asaGrade || null,
        airway_assessment: airwayAssessment || null,
        type_of_anaesthesia: typeOfAnaesthesia,
        induction_agents: inductionAgents || null,
        maintenance_agents: maintenanceAgents || null,
        intraoperative_events: intraoperativeEvents || null,
        reversal_agents: reversalAgents || null,
        extubation_time: extubationTime || null,
        recovery_room_notes: recoveryRoomNotes || null,
        post_op_pain_score: postOpPainScore ?? null,
        nausea_vomiting: nauseaVomiting || false,
        anaesthetist_id: userId,
      },
    ])
    .select()
    .single();

  if (error) throw new DatabaseError(error.message);

  await supabase.from('audit_logs').insert([
    {
      user_id: userId,
      action: 'RECORD_ANESTHESIA',
      table_name: 'anaesthesia_records',
      record_id: anaesthesia.id,
      changes: { type_of_anaesthesia: typeOfAnaesthesia },
      ip_address: req.ip,
    },
  ]);

  res.status(201).json({
    success: true,
    message: 'Anaesthesia record created successfully',
    data: {
      anaesthesiaId: anaesthesia.id,
      bookingId: anaesthesia.theatre_booking_id,
      typeOfAnaesthesia: anaesthesia.type_of_anaesthesia,
      createdAt: anaesthesia.created_at,
    },
  });
});

/**
 * Get anaesthesia record
 * GET /api/theatre/anesthesia/:id
 */
const getAnesthesiaRecord = asyncHandler(async (req, res) => {
  const { id } = req.params;

  const { data: anaesthesia, error } = await supabase
    .from('anaesthesia_records')
    .select(`
      *,
      patients(hospital_no, first_name, last_name),
      theatre_bookings(procedure_name),
      profiles:anaesthetist_id(full_name, employee_no)
    `)
    .eq('id', id)
    .single();

  if (error || !anaesthesia) {
    throw new NotFoundError('Anaesthesia record not found');
  }

  res.json({
    success: true,
    data: anaesthesia,
  });
});

/**
 * Close theatre case
 * POST /api/theatre/close
 *
 * FIX: post_op_diagnosis/follow_up_notes/closed_at/closed_by_id are not
 * columns on theatre_bookings. Closing a case is really the 'completed'
 * status transition (also reachable via PUT /bookings/:id) — kept as a
 * convenience wrapper so existing callers don't break, but no longer
 * references non-existent columns.
 */
const closeTheatreCase = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const { bookingId, followUpNotes } = req.validated;

  const { data: booking, error } = await supabase
    .from('theatre_bookings')
    .update({ status: 'completed' })
    .eq('id', bookingId)
    .select()
    .single();

  if (error || !booking) {
    throw new NotFoundError('Theatre booking not found');
  }

  await supabase.from('audit_logs').insert([
    {
      user_id: userId,
      action: 'CLOSE_CASE',
      table_name: 'theatre_bookings',
      record_id: bookingId,
      changes: { status: 'completed', follow_up_notes: followUpNotes || null },
      ip_address: req.ip,
    },
  ]);

  res.json({
    success: true,
    message: 'Theatre case closed successfully',
    data: {
      bookingId: booking.id,
      status: booking.status,
    },
  });
});

module.exports = {
  bookTheatre,
  searchTheatreBookings,
  getTheatreBooking,
  getTheatreSchedule,
  updateBooking,
  createProcedureNote,
  getProcedureNote,
  recordAnesthesia,
  getAnesthesiaRecord,
  closeTheatreCase,
};
