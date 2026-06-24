const { createClient } = require('@supabase/supabase-js');
const { AppError, asyncHandler } = require('../utils/errors');

const supabase = createClient(
  process.env.SUPABASE_URL,
  process.env.SUPABASE_SERVICE_ROLE_KEY
);

/**
 * ICU / HDU / Critical Care Controller
 * M13: ICU module - admissions, observations, infusions, EWS
 */

/**
 * POST /api/icu/admissions
 * Admit patient to ICU/HDU
 * Body: { patient_id, unit_type, acuity_level, indication }
 */
exports.admitToICU = asyncHandler(async (req, res) => {
  const { patientId, unitType, acuityLevel, indication } = req.validated;
  const user_id = req.user.id;

  if (!patientId || !unitType) {
    throw new AppError('patientId and unitType are required', 400);
  }

  // Verify patient exists
  const { data: patient } = await supabase
    .from('patients')
    .select('id, hospital_no')
    .eq('id', patientId)
    .single();

  if (!patient) {
    throw new AppError('Patient not found', 404);
  }

  // Get available bed
  const { data: bed } = await supabase
    .from('icu_beds')
    .select('id')
    .eq('unit_type', unitType)
    .eq('status', 'available')
    .limit(1)
    .single();

  if (!bed) {
    throw new AppError(`No available beds in ${unitType}`, 400);
  }

  // Create ICU admission
  const { data: admission, error } = await supabase
    .from('icu_admissions')
    .insert([{
      patient_id: patientId,
      unit_type: unitType, // 'ICU', 'HDU', 'Critical_care'
      bed_id: bed.id,
      acuity_level: acuityLevel || 'high',
      indication,
      admission_date: new Date().toISOString(),
      status: 'active',
      admitted_by: user_id,
    }])
    .select()
    .single();

  if (error) throw new AppError(error.message, 500);

  // Update bed status
  await supabase
    .from('icu_beds')
    .update({ status: 'occupied', patient_id, updated_at: new Date().toISOString() })
    .eq('id', bed.id);

  // Audit log
  await supabase.from('audit_logs').insert([{
    user_id,
    entity_type: 'icu_admission',
    entity_id: admission.id,
    action: 'admit',
    description: `Patient admitted to ICU: ${patient.hospital_no}`,
    timestamp: new Date().toISOString(),
  }]);

  res.status(201).json({
    success: true,
    message: 'Patient admitted to ICU successfully',
    data: admission,
  });
});

/**
 * GET /api/icu/admissions/:id
 * Get ICU admission details
 */
exports.getICUAdmission = asyncHandler(async (req, res) => {
  const { id } = req.params;

  const { data: admission, error } = await supabase
    .from('icu_admissions')
    .select(`
      *, 
      patients(hospital_no, first_name, last_name, date_of_birth),
      icu_observations(id, observation_time, status),
      infusion_records(id, infusion_type, status)
    `)
    .eq('id', id)
    .single();

  if (error) throw new AppError('ICU admission not found', 404);

  res.status(200).json({
    success: true,
    data: admission,
  });
});

/**
 * POST /api/icu/observations
 * Record ICU observation (vital signs, neuro, fluid balance)
 * Body: { icu_admission_id, observation_data }
 */
exports.recordICUObservation = asyncHandler(async (req, res) => {
  const { icuAdmissionId, observationData } = req.validated;
  const user_id = req.user.id;

  if (!icuAdmissionId || !observationData) {
    throw new AppError('icuAdmissionId and observationData are required', 400);
  }

  // Calculate EWS score
  const ews = calculateEWS(observationData);

  const { data: observation, error } = await supabase
    .from('icu_observations')
    .insert([{
      icu_admission_id: icuAdmissionId,
      observation_data: observationData,
      ews_score: ews.score,
      status: ews.score >= 7 ? 'critical' : ews.score >= 5 ? 'escalate' : 'stable',
      observation_time: new Date().toISOString(),
      recorded_by: user_id,
    }])
    .select()
    .single();

  if (error) throw new AppError(error.message, 500);

  // Generate alert if critical
  if (observation.status === 'critical') {
    await supabase.from('clinical_alerts').insert([{
      patient_id: null,
      alert_type: 'icu_critical_ews',
      severity: 'critical',
      message: `ICU patient EWS score: ${ews.score}`,
      related_entity_id: icu_admission_id,
      created_at: new Date().toISOString(),
    }]);
  }

  // Audit log
  await supabase.from('audit_logs').insert([{
    user_id,
    entity_type: 'icu_observation',
    entity_id: observation.id,
    action: 'create',
    description: `ICU observation recorded - EWS: ${ews.score}`,
    timestamp: new Date().toISOString(),
  }]);

  res.status(201).json({
    success: true,
    message: 'ICU observation recorded',
    data: observation,
    ews_alert: observation.status === 'critical' ? `Alert: EWS score ${ews.score}` : null,
  });
});

/**
 * GET /api/icu/observations/:admissionId
 * Get ICU observations for admission
 * Query: ?limit=20&from_time=time
 */
exports.getICUObservations = asyncHandler(async (req, res) => {
  const { admissionId } = req.params;
  const { limit = 20, from_time } = req.query;

  let query = supabase
    .from('icu_observations')
    .select('*')
    .eq('icu_admission_id', admissionId)
    .order('observation_time', { ascending: false });

  if (from_time) {
    query = query.gte('observation_time', from_time);
  }

  const { data: observations, error } = await query.limit(parseInt(limit));

  if (error) throw new AppError(error.message, 500);

  res.status(200).json({
    success: true,
    total_observations: observations.length,
    data: observations,
  });
});

/**
 * POST /api/icu/infusions
 * Record infusion/IV therapy
 * Body: { icu_admission_id, drug_name, concentration, rate, route, indication }
 */
exports.recordInfusion = asyncHandler(async (req, res) => {
  const { icuAdmissionId, drugName, concentration, rate, route, indication } = req.validated;
  const user_id = req.user.id;

  if (!icuAdmissionId || !drugName) {
    throw new AppError('icuAdmissionId and drugName are required', 400);
  }

  const { data: infusion, error } = await supabase
    .from('infusion_records')
    .insert([{
      icu_admission_id: icuAdmissionId,
      drug_name: drugName,
      concentration,
      rate: rate || 0,
      route: route || 'IV',
      indication,
      start_time: new Date().toISOString(),
      status: 'active',
      started_by: user_id,
    }])
    .select()
    .single();

  if (error) throw new AppError(error.message, 500);

  // Audit log
  await supabase.from('audit_logs').insert([{
    user_id,
    entity_type: 'infusion_record',
    entity_id: infusion.id,
    action: 'start',
    description: `Infusion started: ${drug_name}`,
    timestamp: new Date().toISOString(),
  }]);

  res.status(201).json({
    success: true,
    message: 'Infusion recorded',
    data: infusion,
  });
});

/**
 * PUT /api/icu/infusions/:id/stop
 * Stop infusion
 * Body: { reason, end_time }
 */
exports.stopInfusion = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const { reason, endTime } = req.validated;
  const user_id = req.user.id;

  const { data: infusion, error } = await supabase
    .from('infusion_records')
    .update({
      status: 'stopped',
      end_time: endTime || new Date().toISOString(),
      stop_reason: reason,
      stopped_by: user_id,
    })
    .eq('id', id)
    .select()
    .single();

  if (error) throw new AppError('Infusion record not found', 404);

  // Audit log
  await supabase.from('audit_logs').insert([{
    user_id,
    entity_type: 'infusion_record',
    entity_id: id,
    action: 'stop',
    description: `Infusion stopped: ${reason}`,
    timestamp: new Date().toISOString(),
  }]);

  res.status(200).json({
    success: true,
    message: 'Infusion stopped',
    data: infusion,
  });
});

/**
 * POST /api/icu/discharge
 * Discharge patient from ICU
 * Body: { icu_admission_id, discharge_reason, disposition }
 */
exports.dischargeFromICU = asyncHandler(async (req, res) => {
  const { icuAdmissionId, dischargeReason, disposition } = req.validated;
  const user_id = req.user.id;

  if (!icuAdmissionId) {
    throw new AppError('icuAdmissionId is required', 400);
  }

  // Get admission
  const { data: admission } = await supabase
    .from('icu_admissions')
    .select('bed_id, patient_id')
    .eq('id', icuAdmissionId)
    .single();

  // Update admission
  const { data: updatedAdmission, error } = await supabase
    .from('icu_admissions')
    .update({
      status: 'discharged',
      discharge_date: new Date().toISOString(),
      discharge_reason: dischargeReason,
      disposition: disposition || 'ward', // ward, home, other_facility, deceased
      discharged_by: user_id,
    })
    .eq('id', icuAdmissionId)
    .select()
    .single();

  if (error) throw new AppError('ICU admission not found', 404);

  // Free up bed
  if (admission?.bed_id) {
    await supabase
      .from('icu_beds')
      .update({ status: 'available', patient_id: null })
      .eq('id', admission.bed_id);
  }

  // Audit log
  await supabase.from('audit_logs').insert([{
    user_id,
    entity_type: 'icu_admission',
    entity_id: icu_admission_id,
    action: 'discharge',
    description: `Patient discharged from ICU to: ${disposition}`,
    timestamp: new Date().toISOString(),
  }]);

  res.status(200).json({
    success: true,
    message: 'Patient discharged from ICU',
    data: updatedAdmission,
  });
});

/**
 * GET /api/icu/dashboard/:unitType
 * Get ICU unit dashboard
 */
exports.getICUDashboard = asyncHandler(async (req, res) => {
  const { unitType } = req.params;

  // Get bed status
  const { data: beds } = await supabase
    .from('icu_beds')
    .select('id, status, patient_id')
    .eq('unit_type', unitType);

  const occupiedBeds = beds?.filter(b => b.status === 'occupied').length || 0;
  const availableBeds = beds?.filter(b => b.status === 'available').length || 0;

  // Get active admissions
  const { data: admissions } = await supabase
    .from('icu_admissions')
    .select('id, acuity_level, admission_date')
    .eq('unit_type', unitType)
    .eq('status', 'active');

  // Get recent critical observations
  const { data: criticalObs } = await supabase
    .from('icu_observations')
    .select('ews_score, observation_time')
    .eq('status', 'critical')
    .gte('observation_time', new Date(Date.now() - 24 * 60 * 60 * 1000).toISOString())
    .limit(10);

  res.status(200).json({
    success: true,
    unit_type: unitType,
    data: {
      bed_status: { occupied: occupiedBeds, available: availableBeds, total: beds?.length || 0 },
      active_admissions: admissions?.length || 0,
      recent_critical_alerts: criticalObs?.length || 0,
      acuity_breakdown: admissions?.reduce((acc, a) => {
        acc[a.acuity_level] = (acc[a.acuity_level] || 0) + 1;
        return acc;
      }, {}) || {},
    },
  });
});

/**
 * Helper function to calculate Early Warning Score
 */
function calculateEWS(data) {
  let score = 0;

  // Respiration rate
  if (data.respiratory_rate > 20) score += 2;
  if (data.respiratory_rate <= 8) score += 3;

  // Oxygen saturation
  if (data.oxygen_saturation < 92) score += 2;

  // Systolic BP
  if (data.systolic_bp > 200) score += 2;
  if (data.systolic_bp < 90) score += 3;

  // Heart rate
  if (data.heart_rate > 120) score += 2;
  if (data.heart_rate < 40) score += 3;

  // Consciousness
  if (data.consciousness !== 'alert') score += 3;

  return { score, level: score >= 7 ? 'critical' : score >= 5 ? 'escalate' : 'stable' };
}
