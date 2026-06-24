const { createClient } = require('@supabase/supabase-js');
const { AppError, asyncHandler } = require('../utils/errors');

const supabase = createClient(
  process.env.SUPABASE_URL,
  process.env.SUPABASE_SERVICE_ROLE_KEY
);

/**
 * Nursing Documentation & Care Management Controller
 * M07: Nursing module - assessments, care plans, wound care, MAR
 */

/**
 * POST /api/nursing/assessments
 * Create nursing assessment
 * Body: { patient_id, assessment_type, data }
 */
exports.createNursingAssessment = asyncHandler(async (req, res) => {
  const { patientId, assessmentType, data } = req.validated;
  const user_id = req.user.id;

  if (!patientId || !assessmentType) {
    throw new AppError('patientId and assessmentType are required', 400);
  }

  const { data: assessment, error } = await supabase
    .from('nursing_assessments')
    .insert([{
      patient_id: patientId,
      assessment_type: assessmentType, // 'initial', 'follow_up', 'discharge'
      assessment_data: data || {},
      assessment_date: new Date().toISOString(),
      assessed_by: user_id,
      status: 'completed',
    }])
    .select()
    .single();

  if (error) throw new AppError(error.message, 500);

  // Audit log
  await supabase.from('audit_logs').insert([{
    user_id,
    entity_type: 'nursing_assessment',
    entity_id: assessment.id,
    action: 'create',
    description: `Nursing assessment: ${assessmentType}`,
    timestamp: new Date().toISOString(),
  }]);

  res.status(201).json({
    success: true,
    message: 'Nursing assessment created',
    data: assessment,
  });
});

/**
 * GET /api/nursing/assessments/:patientId
 * Get nursing assessments for patient
 * Query: ?limit=10&type=initial,follow_up
 */
exports.getNursingAssessments = asyncHandler(async (req, res) => {
  const { patientId } = req.params;
  const { limit = 10, type } = req.query;

  let query = supabase
    .from('nursing_assessments')
    .select('*')
    .eq('patient_id', patientId)
    .order('assessment_date', { ascending: false });

  if (type) {
    const types = type.split(',');
    query = query.in('assessment_type', types);
  }

  const { data: assessments, error } = await query.limit(parseInt(limit));

  if (error) throw new AppError(error.message, 500);

  res.status(200).json({
    success: true,
    total: assessments.length,
    data: assessments,
  });
});

/**
 * POST /api/nursing/care-plans
 * Create care plan
 * Body: { patient_id, admission_id, problems, interventions, goals }
 */
exports.createCarePlan = asyncHandler(async (req, res) => {
  const { patientId, admissionId, problems, interventions, goals } = req.validated;
  const user_id = req.user.id;

  if (!patientId || !problems) {
    throw new AppError('patientId and problems are required', 400);
  }

  const { data: carePlan, error } = await supabase
    .from('care_plans')
    .insert([{
      patient_id: patientId,
      admission_id: admissionId,
      nursing_problems: problems,
      interventions: interventions || [],
      expected_outcomes: goals || [],
      created_date: new Date().toISOString(),
      created_by: user_id,
      status: 'active',
    }])
    .select()
    .single();

  if (error) throw new AppError(error.message, 500);

  // Audit log
  await supabase.from('audit_logs').insert([{
    user_id,
    entity_type: 'care_plan',
    entity_id: carePlan.id,
    action: 'create',
    description: `Care plan created for patient: ${patient_id}`,
    timestamp: new Date().toISOString(),
  }]);

  res.status(201).json({
    success: true,
    message: 'Care plan created',
    data: carePlan,
  });
});

/**
 * GET /api/nursing/care-plans/:patientId
 * Get active care plan for patient
 */
exports.getCarePlan = asyncHandler(async (req, res) => {
  const { patientId } = req.params;

  const { data: carePlan, error } = await supabase
    .from('care_plans')
    .select('*')
    .eq('patient_id', patientId)
    .eq('status', 'active')
    .order('created_date', { ascending: false })
    .limit(1)
    .single();

  if (error) throw new AppError('No active care plan found', 404);

  res.status(200).json({
    success: true,
    data: carePlan,
  });
});

/**
 * PUT /api/nursing/care-plans/:id
 * Update care plan
 * Body: { interventions, expected_outcomes, status }
 */
exports.updateCarePlan = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const { interventions, expectedOutcomes, status } = req.validated;
  const user_id = req.user.id;

  const { data: carePlan, error } = await supabase
    .from('care_plans')
    .update({
      interventions: interventions || undefined,
      expected_outcomes: expectedOutcomes || undefined,
      status: status || undefined,
      updated_date: new Date().toISOString(),
      updated_by: user_id,
    })
    .eq('id', id)
    .select()
    .single();

  if (error) throw new AppError('Care plan not found', 404);

  // Audit log
  await supabase.from('audit_logs').insert([{
    user_id,
    entity_type: 'care_plan',
    entity_id: id,
    action: 'update',
    description: `Care plan updated`,
    timestamp: new Date().toISOString(),
  }]);

  res.status(200).json({
    success: true,
    message: 'Care plan updated',
    data: carePlan,
  });
});

/**
 * POST /api/nursing/wound-care
 * Record wound assessment and care
 * Body: { patient_id, wound_location, assessment, treatment }
 */
exports.recordWoundCare = asyncHandler(async (req, res) => {
  const { patientId, woundLocation, assessment, treatment } = req.validated;
  const user_id = req.user.id;

  if (!patientId || !woundLocation) {
    throw new AppError('patientId and woundLocation are required', 400);
  }

  const { data: woundRecord, error } = await supabase
    .from('wound_care_records')
    .insert([{
      patient_id: patientId,
      wound_location: woundLocation,
      assessment_data: assessment || {},
      treatment_data: treatment || {},
      assessment_date: new Date().toISOString(),
      assessed_by: user_id,
      status: 'active',
    }])
    .select()
    .single();

  if (error) throw new AppError(error.message, 500);

  // Audit log
  await supabase.from('audit_logs').insert([{
    user_id,
    entity_type: 'wound_care_record',
    entity_id: woundRecord.id,
    action: 'create',
    description: `Wound assessment: ${wound_location}`,
    timestamp: new Date().toISOString(),
  }]);

  res.status(201).json({
    success: true,
    message: 'Wound care recorded',
    data: woundRecord,
  });
});

/**
 * GET /api/nursing/wound-care/:patientId
 * Get wound care records for patient
 */
exports.getWoundCareHistory = asyncHandler(async (req, res) => {
  const { patientId } = req.params;
  const { limit = 10 } = req.query;

  const { data: records, error } = await supabase
    .from('wound_care_records')
    .select('*')
    .eq('patient_id', patientId)
    .order('assessment_date', { ascending: false })
    .limit(parseInt(limit));

  if (error) throw new AppError(error.message, 500);

  res.status(200).json({
    success: true,
    total: records.length,
    data: records,
  });
});

/**
 * POST /api/nursing/mar
 * Record medication administration
 * Body: { patient_id, prescription_id, drug_name, dose, time_administered, route, notes }
 */
exports.recordMedicationAdministration = asyncHandler(async (req, res) => {
  const {
    patientId,
    prescriptionId,
    drugName,
    dose,
    timeAdministered,
    route,
    notes,
  } = req.validated;
  const user_id = req.user.id;

  if (!patientId || !drugName || !timeAdministered) {
    throw new AppError('patientId, drugName, and timeAdministered are required', 400);
  }

  const { data: mar, error } = await supabase
    .from('medication_administration_records')
    .insert([{
      patient_id: patientId,
      prescription_id: prescriptionId,
      drug_name: drugName,
      dose,
      administration_time: timeAdministered,
      route: route || 'oral',
      notes,
      administered_by: user_id,
      status: 'administered',
      recorded_at: new Date().toISOString(),
    }])
    .select()
    .single();

  if (error) throw new AppError(error.message, 500);

  // Audit log
  await supabase.from('audit_logs').insert([{
    user_id,
    entity_type: 'medication_administration',
    entity_id: mar.id,
    action: 'administer',
    description: `Medication administered: ${drug_name}`,
    timestamp: new Date().toISOString(),
  }]);

  res.status(201).json({
    success: true,
    message: 'Medication administration recorded',
    data: mar,
  });
});

/**
 * GET /api/nursing/mar/:patientId
 * Get medication administration records
 * Query: ?from_date=date&to_date=date&limit=20
 */
exports.getMedicationAdministrationRecords = asyncHandler(async (req, res) => {
  const { patientId } = req.params;
  const { from_date, to_date, limit = 20 } = req.query;

  let query = supabase
    .from('medication_administration_records')
    .select('*')
    .eq('patient_id', patientId)
    .order('administration_time', { ascending: false });

  if (from_date) {
    query = query.gte('administration_time', from_date);
  }

  if (to_date) {
    query = query.lte('administration_time', to_date);
  }

  const { data: records, error } = await query.limit(parseInt(limit));

  if (error) throw new AppError(error.message, 500);

  res.status(200).json({
    success: true,
    total: records.length,
    data: records,
  });
});

/**
 * POST /api/nursing/mar/:marId/verify
 * Verify medication administration
 */
exports.verifyMedicationAdministration = asyncHandler(async (req, res) => {
  const { marId } = req.params;
  const user_id = req.user.id;

  const { data: mar, error } = await supabase
    .from('medication_administration_records')
    .update({
      status: 'verified',
      verified_by: user_id,
      verified_at: new Date().toISOString(),
    })
    .eq('id', marId)
    .select()
    .single();

  if (error) throw new AppError('MAR record not found', 404);

  res.status(200).json({
    success: true,
    message: 'Medication administration verified',
    data: mar,
  });
});
