const { supabase } = require('../config/supabase');
const { AppError, NotFoundError, DatabaseError, asyncHandler } = require('../utils/errors');

/**
 * Dialysis & CKD Management Controller
 * M12: Dialysis module - patient management, sessions, prescriptions
 *
 * FIX: this whole file previously targeted columns that don't exist on the
 * real `dialysis_patients` table (comorbidities, vascular_access_type,
 * registration_date, status, created_by — see must_database.sql, which only
 * has ckd_stage/dialysis_start_date/access_type/access_site/
 * target_weight_kg/dialysis_frequency/is_active/registered_by). Every write
 * would have failed at the database (and the ckd_stage default 'stage_5'
 * isn't even a valid value of the public.ckd_stage enum). Rewritten to
 * match the real schema, and switched from a second ad-hoc Supabase client
 * to the shared one in config/supabase.js (same pattern as every other
 * controller) so this respects the same connection config as the rest of
 * the API.
 */

/** Shapes a `dialysis_patients` row (with its embedded `patients` join) into
 * the flat camelCase response shape the Flutter DialysisModel expects —
 * mirrors patients.controller.js's searchPatients response shaping. */
const toDialysisPatientResponse = (row) => {
  const patient = row.patients || {};
  const fullName = [patient.first_name, patient.middle_name, patient.last_name]
    .filter(Boolean)
    .join(' ');
  return {
    dialysisPatientId: row.id,
    patientId: row.patient_id,
    patientName: fullName || null,
    hospitalNo: patient.hospital_no || null,
    sex: patient.sex || null,
    ckdStage: row.ckd_stage,
    dialysisStartDate: row.dialysis_start_date,
    accessType: row.access_type,
    accessSite: row.access_site,
    targetWeightKg: row.target_weight_kg,
    dialysisFrequency: row.dialysis_frequency,
    isActive: row.is_active,
    registeredBy: row.registered_by,
    createdAt: row.created_at,
    updatedAt: row.updated_at,
  };
};

const DIALYSIS_PATIENT_SELECT =
  'id, patient_id, ckd_stage, dialysis_start_date, access_type, access_site, ' +
  'target_weight_kg, dialysis_frequency, is_active, registered_by, created_at, updated_at, ' +
  'patients(hospital_no, first_name, middle_name, last_name, sex, date_of_birth)';

/**
 * GET /api/dialysis/patients
 * List/search dialysis-program patients (paginated, filterable, sortable).
 * Query: ?search=&page=&limit=&orderBy=&orderDir=&ckdStage=&accessType=&isActive=
 *
 * ADDED: this endpoint didn't exist — the new Dialysis screen's main list
 * (search + filter + sort + table, matching PatientsScreen/
 * AdmissionsScreen) needs it. Follows the same "resolve matching patient
 * ids first, then filter the base table" pattern listAdmissions uses,
 * since PostgREST can't ilike-search across a joined table inside the same
 * .or() as the base table's own columns.
 */
exports.getDialysisPatients = asyncHandler(async (req, res) => {
  const {
    search,
    page = 1,
    limit = 20,
    orderBy = 'created_at',
    orderDir = 'desc',
    ckdStage,
    accessType,
    isActive,
  } = req.validated;

  const offset = (page - 1) * limit;
  const ascending = orderDir === 'asc';

  let matchingPatientIds = null;
  if (search) {
    const { data: matchingPatients, error: patientSearchError } = await supabase
      .from('patients')
      .select('id')
      .or(
        `hospital_no.ilike.%${search}%,first_name.ilike.%${search}%,last_name.ilike.%${search}%,national_id.ilike.%${search}%`
      );

    if (patientSearchError) {
      throw new DatabaseError(`Failed to search dialysis patients: ${patientSearchError.message}`);
    }
    matchingPatientIds = (matchingPatients || []).map((p) => p.id);
  }

  let query = supabase
    .from('dialysis_patients')
    .select(DIALYSIS_PATIENT_SELECT, { count: 'exact' });

  if (search) {
    if (matchingPatientIds.length === 0) {
      // No patient matched the search text — return an empty page rather
      // than an unfiltered one.
      return res.status(200).json({
        success: true,
        data: [],
        pagination: { page, limit, total: 0, pages: 0 },
      });
    }
    query = query.in('patient_id', matchingPatientIds);
  }

  if (ckdStage) query = query.eq('ckd_stage', ckdStage);
  if (accessType) query = query.eq('access_type', accessType);
  if (isActive !== undefined) query = query.eq('is_active', isActive);

  // patient_name isn't a column on dialysis_patients itself — it lives on
  // the joined patients table, so it needs PostgREST's foreignTable
  // ordering rather than a plain .order().
  if (orderBy === 'patient_name') {
    query = query.order('last_name', { foreignTable: 'patients', ascending });
  } else {
    query = query.order(orderBy, { ascending });
  }

  query = query.range(offset, offset + limit - 1);

  const { data: rows, error, count } = await query;

  if (error) throw new DatabaseError(`Failed to fetch dialysis patients: ${error.message}`);

  res.status(200).json({
    success: true,
    data: (rows || []).map(toDialysisPatientResponse),
    pagination: {
      page,
      limit,
      total: count || 0,
      pages: Math.ceil((count || 0) / limit),
    },
  });
});

/**
 * POST /api/dialysis/patients
 * Register patient for dialysis program
 * Body: { patientId, ckdStage, dialysisStartDate, accessType, accessSite, targetWeightKg, dialysisFrequency }
 */
exports.registerDialysisPatient = asyncHandler(async (req, res) => {
  const {
    patientId,
    ckdStage,
    dialysisStartDate,
    accessType,
    accessSite,
    targetWeightKg,
    dialysisFrequency,
  } = req.validated;
  const user_id = req.user.id;

  // Verify patient exists
  const { data: patient } = await supabase
    .from('patients')
    .select('id')
    .eq('id', patientId)
    .single();

  if (!patient) {
    throw new NotFoundError('Patient');
  }

  // Guard against double-registering the same patient into the program.
  const { data: existing } = await supabase
    .from('dialysis_patients')
    .select('id')
    .eq('patient_id', patientId)
    .maybeSingle();

  if (existing) {
    throw new AppError('This patient is already registered in the dialysis program', 409, 'CONFLICT');
  }

  const { data: dialysisPatient, error } = await supabase
    .from('dialysis_patients')
    .insert([{
      patient_id: patientId,
      ckd_stage: ckdStage || '5',
      dialysis_start_date: dialysisStartDate || new Date().toISOString().slice(0, 10),
      access_type: accessType || null,
      access_site: accessSite || null,
      target_weight_kg: targetWeightKg || null,
      dialysis_frequency: dialysisFrequency || null,
      is_active: true,
      registered_by: user_id,
    }])
    .select(DIALYSIS_PATIENT_SELECT)
    .single();

  if (error) throw new DatabaseError(error.message);

  await supabase.from('audit_logs').insert([{
    user_id,
    action: 'INSERT',
    table_name: 'dialysis_patients',
    record_id: dialysisPatient.id,
    new_data: dialysisPatient,
    ip_address: req.auditContext?.ip,
    user_agent: req.auditContext?.userAgent,
  }]);

  res.status(201).json({
    success: true,
    message: 'Patient registered for dialysis program',
    data: toDialysisPatientResponse(dialysisPatient),
  });
});

/**
 * GET /api/dialysis/patients/:id
 * Get dialysis patient details with treatment history
 */
exports.getDialysisPatient = asyncHandler(async (req, res) => {
  const { id } = req.params;

  const { data: dialysisPatient, error } = await supabase
    .from('dialysis_patients')
    .select(`
      ${DIALYSIS_PATIENT_SELECT},
      dialysis_sessions(id, session_date, status, session_outcome),
      dialysis_prescriptions(id, dialysis_type, valid_from, valid_to)
    `)
    .eq('id', id)
    .single();

  if (error || !dialysisPatient) throw new NotFoundError('Dialysis patient');

  const response = toDialysisPatientResponse(dialysisPatient);
  response.sessions = dialysisPatient.dialysis_sessions || [];
  response.prescriptions = dialysisPatient.dialysis_prescriptions || [];

  res.status(200).json({
    success: true,
    data: response,
  });
});

/**
 * PUT /api/dialysis/patients/:id
 * Update a dialysis patient's clinical/program details.
 * Body: { ckdStage, dialysisStartDate, accessType, accessSite, targetWeightKg, dialysisFrequency }
 *
 * ADDED: needed by the Dialysis screen's Edit action — there was no update
 * endpoint at all before.
 */
exports.updateDialysisPatient = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const {
    ckdStage,
    dialysisStartDate,
    accessType,
    accessSite,
    targetWeightKg,
    dialysisFrequency,
  } = req.validated;
  const user_id = req.user.id;

  const updates = { updated_at: new Date().toISOString() };
  if (ckdStage !== undefined) updates.ckd_stage = ckdStage;
  if (dialysisStartDate !== undefined) updates.dialysis_start_date = dialysisStartDate;
  if (accessType !== undefined) updates.access_type = accessType;
  if (accessSite !== undefined) updates.access_site = accessSite;
  if (targetWeightKg !== undefined) updates.target_weight_kg = targetWeightKg;
  if (dialysisFrequency !== undefined) updates.dialysis_frequency = dialysisFrequency;

  const { data: dialysisPatient, error } = await supabase
    .from('dialysis_patients')
    .update(updates)
    .eq('id', id)
    .select(DIALYSIS_PATIENT_SELECT)
    .single();

  if (error || !dialysisPatient) throw new NotFoundError('Dialysis patient');

  await supabase.from('audit_logs').insert([{
    user_id,
    action: 'UPDATE',
    table_name: 'dialysis_patients',
    record_id: id,
    new_data: updates,
    ip_address: req.auditContext?.ip,
    user_agent: req.auditContext?.userAgent,
  }]);

  res.status(200).json({
    success: true,
    message: 'Dialysis patient updated',
    data: toDialysisPatientResponse(dialysisPatient),
  });
});

/**
 * POST /api/dialysis/sessions
 * Record dialysis session
 * Body: { dialysis_patient_id, session_date, duration_minutes, modality, ultrafiltration }
 */
exports.createDialysisSession = asyncHandler(async (req, res) => {
  const { dialysisPatientId, sessionDate, durationMinutes, modality, ultrafiltration } = req.validated;
  const user_id = req.user.id;

  if (!dialysisPatientId || !sessionDate) {
    throw new AppError('dialysisPatientId and sessionDate are required', 400);
  }

  const { data: session, error } = await supabase
    .from('dialysis_sessions')
    .insert([{
      dialysis_patient_id: dialysisPatientId,
      session_date: sessionDate,
      duration_minutes: durationMinutes || 240, // Default 4 hours
      modality: modality || 'hemodialysis',
      ultrafiltration: ultrafiltration || 0,
      status: 'completed',
      recorded_by: user_id,
    }])
    .select()
    .single();

  if (error) throw new AppError(error.message, 500);

  // Audit log
  await supabase.from('audit_logs').insert([{
    user_id,
    entity_type: 'dialysis_session',
    entity_id: session.id,
    action: 'create',
    description: `Dialysis session recorded`,
    timestamp: new Date().toISOString(),
  }]);

  res.status(201).json({
    success: true,
    message: 'Dialysis session recorded',
    data: session,
  });
});

/**
 * GET /api/dialysis/sessions/:patientId
 * Get dialysis sessions for patient
 * Query: ?limit=10&from_date=date&to_date=date
 */
exports.getDialysisSessions = asyncHandler(async (req, res) => {
  const { patientId } = req.params;
  const { limit = 10, from_date, to_date } = req.query;

  let query = supabase
    .from('dialysis_sessions')
    .select('*')
    .eq('dialysis_patient_id', patientId)
    .order('session_date', { ascending: false });

  if (from_date) {
    query = query.gte('session_date', from_date);
  }

  if (to_date) {
    query = query.lte('session_date', to_date);
  }

  const { data: sessions, error } = await query.limit(parseInt(limit));

  if (error) throw new AppError(error.message, 500);

  res.status(200).json({
    success: true,
    total_sessions: sessions.length,
    data: sessions,
  });
});

/**
 * POST /api/dialysis/prescriptions
 * Create dialysis prescription
 * Body: { dialysis_patient_id, modality, frequency, duration }
 */
exports.createDialysisPrescription = asyncHandler(async (req, res) => {
  const { dialysisPatientId, modality, frequency, duration } = req.validated;
  const user_id = req.user.id;

  if (!dialysisPatientId || !modality || !frequency) {
    throw new AppError('dialysisPatientId, modality, and frequency are required', 400);
  }

  const { data: prescription, error } = await supabase
    .from('dialysis_prescriptions')
    .insert([{
      dialysis_patient_id: dialysisPatientId,
      modality: modality || 'hemodialysis', // hemodialysis, peritoneal_dialysis, hemodiafiltration
      frequency: frequency || '3x/week', // e.g., '3x/week', 'twice_weekly'
      duration_minutes: duration || 240,
      prescription_date: new Date().toISOString(),
      prescribed_by: user_id,
      status: 'active',
    }])
    .select()
    .single();

  if (error) throw new AppError(error.message, 500);

  // Audit log
  await supabase.from('audit_logs').insert([{
    user_id,
    entity_type: 'dialysis_prescription',
    entity_id: prescription.id,
    action: 'create',
    description: `Dialysis prescription created: ${modality}`,
    timestamp: new Date().toISOString(),
  }]);

  res.status(201).json({
    success: true,
    message: 'Dialysis prescription created',
    data: prescription,
  });
});

/**
 * GET /api/dialysis/ckd-dashboard/:patientId
 * Get CKD dashboard with current status and trends
 */
exports.getCKDDashboard = asyncHandler(async (req, res) => {
  const { patientId } = req.params;

  // Get latest lab results (eGFR, creatinine, potassium)
  const { data: labResults } = await supabase
    .from('lab_results')
    .select('test_name, result_value, reference_range, resulted_at')
    .eq('patient_id', patientId)
    .in('test_name', ['eGFR', 'serum_creatinine', 'potassium', 'phosphate'])
    .order('resulted_at', { ascending: false })
    .limit(20);

  // Get latest vitals
  const { data: vitals } = await supabase
    .from('vitals')
    .select('bp_systolic, bp_diastolic, recorded_at')
    .eq('patient_id', patientId)
    .order('recorded_at', { ascending: false })
    .limit(5);

  // Get dialysis sessions
  const { data: dialysisPatient } = await supabase
    .from('dialysis_patients')
    .select('ckd_stage, comorbidities')
    .eq('patient_id', patientId)
    .single();

  res.status(200).json({
    success: true,
    data: {
      patient_id: patientId,
      ckd_stage: dialysisPatient?.ckd_stage || 'unknown',
      latest_labs: labResults || [],
      latest_vitals: vitals || [],
      comorbidities: dialysisPatient?.comorbidities || [],
      labs_trend: labResults?.slice(0, 10).map(l => ({
        test: l.test_name,
        value: l.result_value,
        date: l.resulted_at,
      })) || [],
    },
  });
});

/**
 * PUT /api/dialysis/patients/:id/status
 * Activate/deactivate a dialysis patient (e.g. discharged from the program,
 * transferred, deceased — tracked as a single boolean rather than a status
 * enum, matching the real `is_active` column; free-text reason for the
 * change, if any, belongs in a clinical note rather than this table).
 * Body: { isActive }
 *
 * FIX: previously wrote to a `status` text column that doesn't exist on
 * `dialysis_patients` (only `is_active` boolean does) — every call here
 * would have failed at the database.
 */
exports.updateDialysisPatientStatus = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const { isActive } = req.validated;
  const user_id = req.user.id;

  const { data: patient, error } = await supabase
    .from('dialysis_patients')
    .update({ is_active: isActive, updated_at: new Date().toISOString() })
    .eq('id', id)
    .select(DIALYSIS_PATIENT_SELECT)
    .single();

  if (error || !patient) throw new NotFoundError('Dialysis patient');

  await supabase.from('audit_logs').insert([{
    user_id,
    action: 'UPDATE',
    table_name: 'dialysis_patients',
    record_id: id,
    new_data: { is_active: isActive },
    ip_address: req.auditContext?.ip,
    user_agent: req.auditContext?.userAgent,
  }]);

  res.status(200).json({
    success: true,
    message: isActive
      ? 'Dialysis patient reactivated'
      : 'Dialysis patient deactivated',
    data: toDialysisPatientResponse(patient),
  });
});
