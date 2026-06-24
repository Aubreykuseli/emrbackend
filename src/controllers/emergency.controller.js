const { supabase } = require('../config/supabase');
const {
  NotFoundError,
  DatabaseError,
  ValidationError,
  asyncHandler,
} = require('../utils/errors');

/**
 * Emergency & Triage Controller
 */

/**
 * Register emergency patient & perform triage
 * POST /api/emergency/triage
 */
const registerAndTriage = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const {
    firstName,
    lastName,
    dateOfBirth,
    gender,
    phoneNumber,
    presentingComplaint,
    triageCategory,
    systolicBP,
    diastolicBP,
    heartRate,
    respiratoryRate,
    temperature,
    spO2,
    consciousnessLevel,
    painScore,
  } = req.validated;

  // Check if patient exists by phone or name
  const { data: existingPatient } = await supabase
    .from('patients')
    .select('id')
    .or(`phone_number.eq.${phoneNumber},and(first_name.eq.${firstName},last_name.eq.${lastName})`)
    .single();

  let patientId = existingPatient?.id;

  if (!patientId) {
    // Create new emergency patient
    const { data: newPatient, error } = await supabase
      .from('patients')
      .insert([
        {
          first_name: firstName,
          last_name: lastName,
          date_of_birth: dateOfBirth,
          gender: gender,
          phone_number: phoneNumber,
          patient_type: 'emergency',
        },
      ])
      .select()
      .single();

    if (error) throw new DatabaseError(error.message);
    patientId = newPatient.id;
  }

  // Create emergency registration
  const { data: emergency, error: emergencyError } = await supabase
    .from('emergency_registrations')
    .insert([
      {
        patient_id: patientId,
        presenting_complaint: presentingComplaint,
        mode_of_arrival: 'walk-in', // Can be expanded to include ambulance, etc.
        registered_by_id: userId,
        registration_status: 'registered',
      },
    ])
    .select()
    .single();

  if (emergencyError) throw new DatabaseError(emergencyError.message);

  // Create triage record
  const { data: triage, error: triageError } = await supabase
    .from('triage_records')
    .insert([
      {
        emergency_registration_id: emergency.id,
        patient_id: patientId,
        triage_category: triageCategory,
        systolic_bp: systolicBP,
        diastolic_bp: diastolicBP,
        heart_rate: heartRate,
        respiratory_rate: respiratoryRate,
        temperature: temperature,
        spo2: spO2,
        consciousness_level: consciousnessLevel,
        pain_score: painScore,
        triaged_by_id: userId,
        triage_status: 'completed',
      },
    ])
    .select()
    .single();

  if (triageError) throw new DatabaseError(triageError.message);

  // Generate critical alert if RED category
  if (triageCategory === 'red') {
    await supabase.from('critical_alerts').insert([
      {
        alert_type: 'EMERGENCY_RED_CATEGORY',
        patient_id: patientId,
        message: `Emergency RED category: ${presentingComplaint}`,
        alert_status: 'pending',
      },
    ]);
  }

  // Audit log
  await supabase.from('audit_logs').insert([
    {
      user_id: userId,
      action: 'EMERGENCY_REGISTRATION',
      table_name: 'emergency_registrations',
      record_id: emergency.id,
      changes: { patient_id: patientId, triage_category: triageCategory },
      ip_address: req.ip,
    },
  ]);

  res.status(201).json({
    success: true,
    message: 'Emergency patient registered and triaged successfully',
    data: {
      emergencyId: emergency.id,
      triageId: triage.id,
      patientId: patientId,
      triageCategory: triage.triage_category,
      painScore: triage.pain_score,
      status: triage.triage_status,
      triageTime: triage.created_at,
    },
  });
});

/**
 * Get triage record details
 * GET /api/emergency/triage/:id
 */
const getTriageRecord = asyncHandler(async (req, res) => {
  const { id } = req.params;

  const { data: triage, error } = await supabase
    .from('triage_records')
    .select(`
      *,
      patients(hospital_no, first_name, last_name),
      emergency_registrations(presenting_complaint, mode_of_arrival),
      profiles:triaged_by_id(full_name, employee_no)
    `)
    .eq('id', id)
    .single();

  if (error || !triage) {
    throw new NotFoundError('Triage record not found');
  }

  res.json({
    success: true,
    data: triage,
  });
});

/**
 * Get emergency department queue
 * GET /api/emergency/queue
 */
const getEmergencyQueue = asyncHandler(async (req, res) => {
  const { data: queue, error } = await supabase
    .from('triage_records')
    .select(`
      id, triage_category, pain_score, created_at,
      patients(hospital_no, first_name, last_name),
      emergency_registrations(presenting_complaint)
    `)
    .in('triage_category', ['red', 'yellow', 'green'])
    .order('triage_category', { ascending: true })
    .order('created_at', { ascending: true })
    .limit(50);

  if (error) throw new DatabaseError(error.message);

  // Group by category
  const groupedQueue = {
    red: queue.filter(q => q.triage_category === 'red'),
    yellow: queue.filter(q => q.triage_category === 'yellow'),
    green: queue.filter(q => q.triage_category === 'green'),
  };

  res.json({
    success: true,
    data: groupedQueue,
    totals: {
      red: groupedQueue.red.length,
      yellow: groupedQueue.yellow.length,
      green: groupedQueue.green.length,
    },
  });
});

/**
 * Update triage score
 * PUT /api/emergency/triage/:id
 */
const updateTriageScore = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const { id } = req.params;
  const { triageCategory, painScore, heartRate, respiratoryRate, spO2 } = req.validated;

  const { data: triage, error } = await supabase
    .from('triage_records')
    .update({
      triage_category: triageCategory || undefined,
      pain_score: painScore || undefined,
      heart_rate: heartRate || undefined,
      respiratory_rate: respiratoryRate || undefined,
      spo2: spO2 || undefined,
    })
    .eq('id', id)
    .select()
    .single();

  if (error || !triage) {
    throw new NotFoundError('Triage record not found');
  }

  // Audit log
  await supabase.from('audit_logs').insert([
    {
      user_id: userId,
      action: 'UPDATE',
      table_name: 'triage_records',
      record_id: id,
      changes: { triage_category: triageCategory, pain_score: painScore },
      ip_address: req.ip,
    },
  ]);

  res.json({
    success: true,
    message: 'Triage score updated successfully',
    data: triage,
  });
});

/**
 * Start resuscitation
 * POST /api/emergency/resuscitate
 */
const startResuscitation = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const { triageId, resuscitationTeam, cprStartTime } = req.validated;

  const { data: resuscitation, error } = await supabase
    .from('resuscitation_records')
    .insert([
      {
        triage_id: triageId,
        started_by_id: userId,
        team_members: resuscitationTeam,
        cpr_start_time: cprStartTime,
        status: 'active',
      },
    ])
    .select()
    .single();

  if (error) throw new DatabaseError(error.message);

  // Create critical alert
  await supabase.from('critical_alerts').insert([
    {
      alert_type: 'RESUSCITATION_ACTIVE',
      message: 'Resuscitation in progress',
      alert_status: 'active',
    },
  ]);

  res.status(201).json({
    success: true,
    message: 'Resuscitation started',
    data: {
      resuscitationId: resuscitation.id,
      status: resuscitation.status,
      startedAt: resuscitation.created_at,
    },
  });
});

/**
 * Get resuscitation record
 * GET /api/emergency/resuscitate/:id
 */
const getResuscitationRecord = asyncHandler(async (req, res) => {
  const { id } = req.params;

  const { data: resuscitation, error } = await supabase
    .from('resuscitation_records')
    .select(`
      *,
      triage_records(patient_id, triage_category),
      profiles:started_by_id(full_name, employee_no)
    `)
    .eq('id', id)
    .single();

  if (error || !resuscitation) {
    throw new NotFoundError('Resuscitation record not found');
  }

  res.json({
    success: true,
    data: resuscitation,
  });
});

/**
 * Escalate to ICU/HDU
 * POST /api/emergency/escalate
 */
const escalateToICU = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const { emergencyId, escalationType, reason } = req.validated;

  const { data: escalation, error } = await supabase
    .from('escalation_records')
    .insert([
      {
        emergency_registration_id: emergencyId,
        escalation_type: escalationType, // 'icu', 'hdu', 'theatre'
        reason: reason,
        escalated_by_id: userId,
        escalation_status: 'initiated',
      },
    ])
    .select()
    .single();

  if (error) throw new DatabaseError(error.message);

  // Audit log
  await supabase.from('audit_logs').insert([
    {
      user_id: userId,
      action: 'ESCALATE',
      table_name: 'escalation_records',
      record_id: escalation.id,
      changes: { escalation_type: escalationType, reason },
      ip_address: req.ip,
    },
  ]);

  res.status(201).json({
    success: true,
    message: 'Patient escalated successfully',
    data: {
      escalationId: escalation.id,
      escalationType: escalation.escalation_type,
      status: escalation.escalation_status,
      escalatedAt: escalation.created_at,
    },
  });
});

module.exports = {
  registerAndTriage,
  getTriageRecord,
  getEmergencyQueue,
  updateTriageScore,
  startResuscitation,
  getResuscitationRecord,
  escalateToICU,
};
