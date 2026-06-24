const { createClient } = require('@supabase/supabase-js');
const { AppError, asyncHandler } = require('../utils/errors');

const supabase = createClient(
  process.env.SUPABASE_URL,
  process.env.SUPABASE_SERVICE_ROLE_KEY
);

/**
 * Dialysis & CKD Management Controller
 * M12: Dialysis module - patient management, sessions, prescriptions
 */

/**
 * POST /api/dialysis/patients
 * Register patient for dialysis program
 * Body: { patient_id, ckd_stage, comorbidities, vascular_access_type }
 */
exports.registerDialysisPatient = asyncHandler(async (req, res) => {
  const { patientId, ckdStage, comorbidities, vascularAccessType } = req.validated;
  const user_id = req.user.id;

  if (!patientId) {
    throw new AppError('patientId is required', 400);
  }

  // Verify patient exists
  const { data: patient } = await supabase
    .from('patients')
    .select('id')
    .eq('id', patientId)
    .single();

  if (!patient) {
    throw new AppError('Patient not found', 404);
  }

  // Create dialysis patient record
  const { data: dialysisPatient, error } = await supabase
    .from('dialysis_patients')
    .insert([{
      patient_id: patientId,
      ckd_stage: ckdStage || 'stage_5',
      comorbidities: comorbidities || [],
      vascular_access_type: vascularAccessType || 'arteriovenous_fistula',
      registration_date: new Date().toISOString(),
      status: 'active',
      created_by: user_id,
    }])
    .select()
    .single();

  if (error) throw new AppError(error.message, 500);

  // Audit log
  await supabase.from('audit_logs').insert([{
    user_id,
    entity_type: 'dialysis_patient',
    entity_id: dialysisPatient.id,
    action: 'register',
    description: `Patient registered for dialysis: ${patient_id}`,
    timestamp: new Date().toISOString(),
  }]);

  res.status(201).json({
    success: true,
    message: 'Patient registered for dialysis program',
    data: dialysisPatient,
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
      *, 
      patients(hospital_no, first_name, last_name, date_of_birth),
      dialysis_sessions(id, session_date, status, duration_minutes),
      dialysis_prescriptions(id, prescription_date, modality)
    `)
    .eq('id', id)
    .single();

  if (error) throw new AppError('Dialysis patient not found', 404);

  res.status(200).json({
    success: true,
    data: dialysisPatient,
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
 * Update dialysis patient status
 * Body: { status }
 */
exports.updateDialysisPatientStatus = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const { status } = req.validated;
  const user_id = req.user.id;

  const validStatuses = ['active', 'paused', 'discharged', 'deceased', 'transferred'];
  if (!validStatuses.includes(status)) {
    throw new AppError(`Invalid status. Must be one of: ${validStatuses.join(', ')}`, 400);
  }

  const { data: patient, error } = await supabase
    .from('dialysis_patients')
    .update({ status, updated_at: new Date().toISOString() })
    .eq('id', id)
    .select()
    .single();

  if (error) throw new AppError('Dialysis patient not found', 404);

  // Audit log
  await supabase.from('audit_logs').insert([{
    user_id,
    entity_type: 'dialysis_patient',
    entity_id: id,
    action: 'status_update',
    description: `Status changed to: ${status}`,
    timestamp: new Date().toISOString(),
  }]);

  res.status(200).json({
    success: true,
    message: `Dialysis patient status updated to ${status}`,
    data: patient,
  });
});
