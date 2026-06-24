const { supabase } = require('../config/supabase');
const {
  NotFoundError,
  DatabaseError,
  ValidationError,
  asyncHandler,
} = require('../utils/errors');

/**
 * Vital Signs Controller
 * Handles recording and retrieval of patient vital signs
 */

/**
 * Record vital signs for a patient
 * POST /api/vitals
 */
const recordVitals = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const {
    patientId,
    encounterId,
    temperature,
    bpSystolic,
    bpDiastolic,
    pulseRate,
    respiratoryRate,
    oxygenSaturation,
    weight,
    height,
    painScore,
    bloodGlucose,
    gcsEye,
    gcsVerbal,
    gcsMotor,
    earlyWarningScore,
    position,
    notes,
  } = req.validated;

  // Verify patient exists
  const { data: patient } = await supabase
    .from('patients')
    .select('id')
    .eq('id', patientId)
    .single();

  if (!patient) {
    throw new NotFoundError('Patient not found');
  }

  // Calculate BMI if weight and height provided
  let bmi = null;
  if (weight && height) {
    bmi = parseFloat((weight / ((height / 100) ** 2)).toFixed(2));
  }

  // Create vitals record
  const { data: vitals, error } = await supabase
    .from('vitals')
    .insert([
      {
        patient_id: patientId,
        encounter_id: encounterId || null,
        temperature: temperature || null,
        bp_systolic: bpSystolic || null,
        bp_diastolic: bpDiastolic || null,
        pulse_rate: pulseRate || null,
        respiratory_rate: respiratoryRate || null,
        oxygen_saturation: oxygenSaturation || null,
        weight: weight || null,
        height: height || null,
        bmi: bmi || null,
        pain_score: painScore || null,
        blood_glucose: bloodGlucose || null,
        gcs_eye: gcsEye || null,
        gcs_verbal: gcsVerbal || null,
        gcs_motor: gcsMotor || null,
        early_warning_score: earlyWarningScore || null,
        position: position || null,
        notes: notes || null,
        recorded_by: userId,
      },
    ])
    .select()
    .single();

  if (error) {
    throw new DatabaseError(`Failed to record vital signs: ${error.message}`);
  }

  // Log audit
  await supabase.from('audit_logs').insert({
    user_id: userId,
    action: 'INSERT',
    table_name: 'vitals',
    record_id: vitals.id,
    new_data: vitals,
    ip_address: req.auditContext?.ip,
  });

  res.status(201).json({
    success: true,
    message: 'Vital signs recorded successfully',
    data: {
      vitalId: vitals.id,
      patientId: vitals.patient_id,
      encounterId: vitals.encounter_id,
      temperature: vitals.temperature,
      bloodPressure: `${vitals.bp_systolic}/${vitals.bp_diastolic}`,
      pulseRate: vitals.pulse_rate,
      respiratoryRate: vitals.respiratory_rate,
      oxygenSaturation: vitals.oxygen_saturation,
      bmi: vitals.bmi,
      earlyWarningScore: vitals.early_warning_score,
      recordedAt: vitals.recorded_at,
    },
  });
});

/**
 * Get vital signs record by ID
 * GET /api/vitals/:id
 */
const getVitals = asyncHandler(async (req, res) => {
  const { id } = req.params;

  const { data: vitals, error } = await supabase
    .from('vitals')
    .select('*, recorded_by:profiles!vitals_recorded_by_fkey (id, full_name)')
    .eq('id', id)
    .single();

  if (error || !vitals) {
    throw new NotFoundError('Vital signs record not found');
  }

  res.status(200).json({
    success: true,
    data: vitals,
  });
});

/**
 * Get vital signs history for a patient
 * GET /api/vitals/patient/:patientId
 */
const getPatientVitals = asyncHandler(async (req, res) => {
  const { patientId } = req.params;
  const { page = 1, limit = 20 } = req.validated;

  const offset = (page - 1) * limit;

  const { data: vitals, error, count } = await supabase
    .from('vitals')
    .select('*, recorded_by:profiles!vitals_recorded_by_fkey (id, full_name)', { count: 'exact' })
    .eq('patient_id', patientId)
    .order('recorded_at', { ascending: false })
    .range(offset, offset + limit - 1);

  if (error) {
    throw new DatabaseError(`Failed to fetch vital signs: ${error.message}`);
  }

  res.status(200).json({
    success: true,
    data: vitals,
    pagination: {
      currentPage: page,
      limit,
      total: count,
      totalPages: Math.ceil(count / limit),
    },
  });
});

/**
 * Get vital signs for an encounter
 * GET /api/vitals/encounter/:encounterId
 */
const getEncounterVitals = asyncHandler(async (req, res) => {
  const { encounterId } = req.params;
  const { page = 1, limit = 20 } = req.validated;

  const offset = (page - 1) * limit;

  const { data: vitals, error, count } = await supabase
    .from('vitals')
    .select('*', { count: 'exact' })
    .eq('encounter_id', encounterId)
    .order('recorded_at', { ascending: false })
    .range(offset, offset + limit - 1);

  if (error) {
    throw new DatabaseError(`Failed to fetch vital signs: ${error.message}`);
  }

  res.status(200).json({
    success: true,
    data: vitals,
    pagination: {
      currentPage: page,
      limit,
      total: count,
      totalPages: Math.ceil(count / limit),
    },
  });
});

/**
 * Update vital signs record
 * PUT /api/vitals/:id
 */
const updateVitals = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const userId = req.user?.userId;
  const {
    temperature,
    bpSystolic,
    bpDiastolic,
    pulseRate,
    respiratoryRate,
    oxygenSaturation,
    weight,
    height,
    painScore,
    bloodGlucose,
    notes,
  } = req.validated;

  const updateData = {};
  if (temperature !== undefined) updateData.temperature = temperature;
  if (bpSystolic !== undefined) updateData.bp_systolic = bpSystolic;
  if (bpDiastolic !== undefined) updateData.bp_diastolic = bpDiastolic;
  if (pulseRate !== undefined) updateData.pulse_rate = pulseRate;
  if (respiratoryRate !== undefined) updateData.respiratory_rate = respiratoryRate;
  if (oxygenSaturation !== undefined) updateData.oxygen_saturation = oxygenSaturation;
  if (weight !== undefined) updateData.weight = weight;
  if (height !== undefined) updateData.height = height;
  if (painScore !== undefined) updateData.pain_score = painScore;
  if (bloodGlucose !== undefined) updateData.blood_glucose = bloodGlucose;
  if (notes !== undefined) updateData.notes = notes;

  // Recalculate BMI if weight or height changed
  if (weight !== undefined || height !== undefined) {
    const { data: existingVitals } = await supabase
      .from('vitals')
      .select('weight, height')
      .eq('id', id)
      .single();

    const w = weight !== undefined ? weight : existingVitals.weight;
    const h = height !== undefined ? height : existingVitals.height;

    if (w && h) {
      updateData.bmi = parseFloat((w / ((h / 100) ** 2)).toFixed(2));
    }
  }

  if (Object.keys(updateData).length === 0) {
    throw new ValidationError('No fields to update');
  }

  const { data: oldVitals } = await supabase
    .from('vitals')
    .select('*')
    .eq('id', id)
    .single();

  const { data: vitals, error } = await supabase
    .from('vitals')
    .update(updateData)
    .eq('id', id)
    .select()
    .single();

  if (error) {
    throw new DatabaseError(`Failed to update vital signs: ${error.message}`);
  }

  // Log audit
  await supabase.from('audit_logs').insert({
    user_id: userId,
    action: 'UPDATE',
    table_name: 'vitals',
    record_id: id,
    old_data: oldVitals,
    new_data: vitals,
    ip_address: req.auditContext?.ip,
  });

  res.status(200).json({
    success: true,
    message: 'Vital signs updated successfully',
    data: vitals,
  });
});

/**
 * Get latest vital signs for a patient
 * GET /api/vitals/patient/:patientId/latest
 */
const getLatestVitals = asyncHandler(async (req, res) => {
  const { patientId } = req.params;

  const { data: vitals, error } = await supabase
    .from('vitals')
    .select('*')
    .eq('patient_id', patientId)
    .order('recorded_at', { ascending: false })
    .limit(1)
    .single();

  if (error || !vitals) {
    throw new NotFoundError('No vital signs recorded for this patient');
  }

  res.status(200).json({
    success: true,
    data: vitals,
  });
});

module.exports = {
  recordVitals,
  getVitals,
  getPatientVitals,
  getEncounterVitals,
  updateVitals,
  getLatestVitals,
};
