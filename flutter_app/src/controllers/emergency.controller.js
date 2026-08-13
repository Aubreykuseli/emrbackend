const { supabase } = require('../config/supabase');
const {
  NotFoundError,
  DatabaseError,
  asyncHandler,
} = require('../utils/errors');
const { checkMutation, recordMutation } = require('../utils/mutationLedger');
const { notifyRoles } = require('../services/notifications.service');
const { USER_ROLES } = require('../utils/constants');

/**
 * Emergency & Triage Controller
 *
 * FIX: rewritten end-to-end against the actual tables in
 * must_database.sql. The previous version inserted into `triage_records`
 * and `escalation_records` — neither exists — and read/wrote patient
 * columns (`gender`, `phone_number`, `patient_type`) and resuscitation
 * columns (`triage_id`, `team_members`, `cpr_start_time`, `status`) that
 * don't exist either, so registerAndTriage/getTriageRecord/
 * getEmergencyQueue/updateTriageScore/startResuscitation/escalateToICU all
 * 500'd on first real use regardless of role or input. Every field below
 * has been checked directly against the real schema instead of assumed.
 *
 * Real tables in play:
 *   - emergency_registrations: the ED visit + triage assessment in one row
 *     (triage_category, triage_time, presenting_emergency,
 *     initial_vital_signs jsonb, is_unidentified/temp_name, outcome).
 *   - resuscitation_records: arrest/CPR/ROSC documentation, keyed by
 *     patient_id (not a triage_id — that column doesn't exist).
 *   - alerts: generic clinical alert table, used for the "immediate
 *     category" flag. No escalation_records table exists, so "escalate to
 *     ICU/HDU/theatre" is recorded as a disposition on
 *     emergency_registrations.outcome, not a separate row.
 */

const VITAL_FIELDS = [
  ['systolicBP', 'systolic_bp'],
  ['diastolicBP', 'diastolic_bp'],
  ['heartRate', 'heart_rate'],
  ['respiratoryRate', 'respiratory_rate'],
  ['temperature', 'temperature'],
  ['spO2', 'spo2'],
  ['consciousnessLevel', 'consciousness_level'],
  ['painScore', 'pain_score'],
];

/** Builds the initial_vital_signs jsonb payload from whichever vital
 * fields were actually supplied — undefined fields are omitted rather
 * than written as null, so a partial update never clobbers a vital that
 * simply wasn't re-sent. */
function buildVitalsPatch(source) {
  const vitals = {};
  for (const [inputKey, jsonKey] of VITAL_FIELDS) {
    if (source[inputKey] !== undefined) vitals[jsonKey] = source[inputKey];
  }
  return vitals;
}

const EMERGENCY_SELECT = `
  *,
  patients(hospital_no, first_name, last_name, sex, date_of_birth),
  profiles:triaged_by(full_name, employee_no)
`;

function toRegistrationResponse(row) {
  const vitals = row.initial_vital_signs || {};
  return {
    emergencyRegistrationId: row.id,
    patientId: row.patient_id,
    isUnidentified: row.is_unidentified,
    tempName: row.temp_name,
    hospitalNo: row.patients?.hospital_no ?? null,
    patientName: row.patients ? `${row.patients.first_name ?? ''} ${row.patients.last_name ?? ''}`.trim() : (row.temp_name ?? null),
    sex: row.patients?.sex ?? null,
    dateOfBirth: row.patients?.date_of_birth ?? null,
    arrivalTime: row.arrival_time,
    arrivalMode: row.arrival_mode,
    presentingEmergency: row.presenting_emergency,
    triageCategory: row.triage_category,
    triageTime: row.triage_time,
    systolicBP: vitals.systolic_bp ?? null,
    diastolicBP: vitals.diastolic_bp ?? null,
    heartRate: vitals.heart_rate ?? null,
    respiratoryRate: vitals.respiratory_rate ?? null,
    temperature: vitals.temperature ?? null,
    spO2: vitals.spo2 ?? null,
    consciousnessLevel: vitals.consciousness_level ?? null,
    painScore: vitals.pain_score ?? null,
    triagedByName: row.profiles?.full_name ?? null,
    triagedByEmployeeNo: row.profiles?.employee_no ?? null,
    outcome: row.outcome,
    outcomeTime: row.outcome_time,
    createdAt: row.created_at,
    // ADDED — see migrations/2026071601_emergency_offline_sync.sql. Lets
    // the Flutter offline sync engine track optimistic concurrency the
    // same way it does for admissions/appointments/patients.
    updatedAt: row.updated_at,
    version: row.version,
  };
}

/**
 * Register emergency patient & perform triage
 * POST /api/emergency/triage
 */
const registerAndTriage = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const {
    patientId: existingPatientId,
    isUnidentified,
    tempName,
    firstName,
    lastName,
    dateOfBirth,
    sex,
    phone,
    arrivalMode,
    presentingEmergency,
    triageCategory,
    mutationId,
    ...vitalsInput
  } = req.validated;

  if (mutationId) {
    const existing = await checkMutation(mutationId);
    if (existing.applied && existing.entityId) {
      const { data: prior } = await supabase
        .from('emergency_registrations')
        .select(EMERGENCY_SELECT)
        .eq('id', existing.entityId)
        .single();
      if (prior) {
        return res.status(201).json({
          success: true,
          message: 'Emergency patient registered and triaged successfully',
          data: toRegistrationResponse(prior),
        });
      }
    }
  }

  let patientId = existingPatientId || null;

  if (!patientId && !isUnidentified) {
    // Not linked to an existing patient and not flagged unidentified —
    // register a new patient record. hospital_no is generated by a DB
    // trigger (see patients.controller.js's registerPatient — same
    // pattern), so it's deliberately not supplied here.
    const { data: newPatient, error } = await supabase
      .from('patients')
      .insert([
        {
          first_name: firstName,
          last_name: lastName,
          date_of_birth: dateOfBirth || null,
          sex: sex || 'unknown',
          phone: phone || null,
          category: 'emergency',
          registered_by: userId,
        },
      ])
      .select()
      .single();

    if (error) throw new DatabaseError(`Failed to register emergency patient: ${error.message}`);
    patientId = newPatient.id;
  }

  if (existingPatientId) {
    const { data: found, error: lookupError } = await supabase
      .from('patients')
      .select('id')
      .eq('id', existingPatientId)
      .maybeSingle();
    if (lookupError) throw new DatabaseError(lookupError.message);
    if (!found) throw new NotFoundError('Patient');
  }

  const now = new Date().toISOString();
  const { data: registration, error: regError } = await supabase
    .from('emergency_registrations')
    .insert([
      {
        patient_id: patientId,
        arrival_time: now,
        arrival_mode: arrivalMode,
        triage_category: triageCategory,
        triage_time: now,
        presenting_emergency: presentingEmergency,
        initial_vital_signs: buildVitalsPatch(vitalsInput),
        is_unidentified: isUnidentified && !patientId,
        temp_name: !patientId ? (tempName || null) : null,
        triaged_by: userId,
      },
    ])
    .select(EMERGENCY_SELECT)
    .single();

  if (regError) throw new DatabaseError(`Failed to register triage: ${regError.message}`);

  // Flag the most urgent category for the alerts dashboard. 'abnormal_vital'
  // is the closest fit among alert_type's fixed enum values (no
  // escalation of the schema itself for a dedicated "emergency" type) —
  // failures here are swallowed since the triage record itself already
  // saved successfully and shouldn't be rolled back over a secondary alert.
  if (triageCategory === 'immediate') {
    await supabase
      .from('alerts')
      .insert([
        {
          patient_id: patientId,
          alert_type: 'abnormal_vital',
          severity: 'critical',
          title: 'Emergency — Immediate triage category',
          message: presentingEmergency,
          linked_record_id: registration.id,
          linked_record_type: 'emergency_registration',
          triggered_by: userId,
          is_system_generated: true,
        },
      ])
      .then(({ error }) => {
        if (error) console.error('Failed to create immediate-triage alert:', error.message);
      });

    // ADDED (notifications build-out): an "immediate" arrival needs eyes
    // on it now — put it in the inbox of the roles who'd respond, not
    // just a row in the alerts log nobody reads.
    await notifyRoles({
      roles: [USER_ROLES.NURSE, USER_ROLES.CLINICIAN, USER_ROLES.CLINICAL_OFFICER, USER_ROLES.MEDICAL_DIRECTOR],
      type: 'emergency_immediate',
      severity: 'critical',
      title: 'Emergency — Immediate triage category',
      message: presentingEmergency,
      link: 'emergency_detail',
      relatedId: registration.id,
      relatedType: 'emergency_registration',
      triggeredBy: userId,
      excludeUserId: userId,
    });
  }

  await supabase.from('audit_logs').insert([
    {
      user_id: userId,
      action: 'EMERGENCY_REGISTRATION',
      table_name: 'emergency_registrations',
      record_id: registration.id,
      changes: { patient_id: patientId, triage_category: triageCategory },
      ip_address: req.auditContext?.ip,
    },
  ]);

  if (mutationId) {
    await recordMutation({
      mutationId,
      entityType: 'emergency_registration',
      entityId: registration.id,
      operation: 'create',
      appliedBy: userId,
    });
  }

  res.status(201).json({
    success: true,
    message: 'Emergency patient registered and triaged successfully',
    data: toRegistrationResponse(registration),
  });
});

/**
 * Get triage/ED registration details
 * GET /api/emergency/triage/:id
 */
const getTriageRecord = asyncHandler(async (req, res) => {
  const { id } = req.params;

  const { data: registration, error } = await supabase
    .from('emergency_registrations')
    .select(EMERGENCY_SELECT)
    .eq('id', id)
    .single();

  if (error || !registration) {
    throw new NotFoundError('Emergency registration');
  }

  res.json({
    success: true,
    data: toRegistrationResponse(registration),
  });
});

/**
 * Get emergency department queue
 * GET /api/emergency/queue
 * FIX: was querying the non-existent `triage_records` table — the
 * Emergency screen (once built) has nowhere else to get its queue from,
 * so this always 500'd rather than "always empty".
 */
const getEmergencyQueue = asyncHandler(async (req, res) => {
  const { limit, includeClosed } = req.validated;

  // triage_category has no natural clinical ordering when sorted
  // alphabetically ('immediate' < 'less_urgent' < 'non_urgent' < 'urgent'),
  // so rows are fetched in arrival order and bucketed/ordered in JS instead
  // of relying on Postgres's default enum/text ordering.
  let query = supabase
    .from('emergency_registrations')
    .select(`
      id, patient_id, triage_category, triage_time, presenting_emergency,
      initial_vital_signs, is_unidentified, temp_name, arrival_time, outcome,
      patients(hospital_no, first_name, last_name)
    `)
    .order('arrival_time', { ascending: true })
    .limit(Math.min(limit * 4, 200));

  if (!includeClosed) query = query.is('outcome', null);

  const { data: rows, error } = await query;
  if (error) throw new DatabaseError(`Failed to fetch emergency queue: ${error.message}`);

  const toQueueItem = (r) => ({
    emergencyRegistrationId: r.id,
    patientId: r.patient_id,
    patientName: r.patients
      ? `${r.patients.first_name ?? ''} ${r.patients.last_name ?? ''}`.trim()
      : (r.temp_name ?? null),
    hospitalNo: r.patients?.hospital_no ?? null,
    isUnidentified: r.is_unidentified,
    presentingEmergency: r.presenting_emergency,
    painScore: r.initial_vital_signs?.pain_score ?? null,
    triageTime: r.triage_time,
    arrivalTime: r.arrival_time,
    outcome: r.outcome,
  });

  const categories = ['immediate', 'urgent', 'less_urgent', 'non_urgent', 'deceased'];
  const grouped = {};
  const totals = {};
  for (const category of categories) {
    const items = rows.filter((r) => r.triage_category === category).slice(0, limit).map(toQueueItem);
    grouped[category] = items;
    totals[category] = items.length;
  }

  res.json({
    success: true,
    data: grouped,
    totals,
  });
});

/**
 * Update triage assessment / disposition
 * PUT /api/emergency/triage/:id
 * FIX: this route never had a `validate()` middleware wired in at all
 * (see emergency.routes.js), so req.validated was always undefined and
 * every request here threw before reaching the query below.
 */
const updateTriageScore = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const { id } = req.params;
  const { triageCategory, outcome, ...vitalsInput } = req.validated;

  const { data: current, error: fetchError } = await supabase
    .from('emergency_registrations')
    .select('id, initial_vital_signs')
    .eq('id', id)
    .single();

  if (fetchError || !current) {
    throw new NotFoundError('Emergency registration');
  }

  const vitalsPatch = buildVitalsPatch(vitalsInput);
  const mergedVitals = { ...(current.initial_vital_signs || {}), ...vitalsPatch };

  const updateData = { initial_vital_signs: mergedVitals };
  if (triageCategory) updateData.triage_category = triageCategory;
  if (outcome) {
    updateData.outcome = outcome;
    updateData.outcome_time = new Date().toISOString();
  }

  const { data: registration, error } = await supabase
    .from('emergency_registrations')
    .update(updateData)
    .eq('id', id)
    .select(EMERGENCY_SELECT)
    .single();

  if (error || !registration) {
    throw new NotFoundError('Emergency registration');
  }

  await supabase.from('audit_logs').insert([
    {
      user_id: userId,
      action: 'UPDATE',
      table_name: 'emergency_registrations',
      record_id: id,
      changes: { triage_category: triageCategory, outcome },
      ip_address: req.auditContext?.ip,
    },
  ]);

  res.json({
    success: true,
    message: 'Triage updated successfully',
    data: toRegistrationResponse(registration),
  });
});

const RESUSCITATION_SELECT = `
  *,
  patients(hospital_no, first_name, last_name),
  profiles:led_by(full_name, employee_no)
`;

function toResuscitationResponse(row) {
  return {
    resuscitationId: row.id,
    patientId: row.patient_id,
    encounterId: row.encounter_id,
    hospitalNo: row.patients?.hospital_no ?? null,
    patientName: row.patients ? `${row.patients.first_name ?? ''} ${row.patients.last_name ?? ''}`.trim() : null,
    arrestTime: row.arrest_time,
    rhythmAtArrest: row.rhythm_at_arrest,
    cprStarted: row.cpr_started,
    roscTime: row.rosc_time,
    outcome: row.outcome,
    medicationsGiven: row.medications_given,
    defibrillationCount: row.defibrillation_count,
    totalCprDurationMins: row.total_cpr_duration_mins,
    notes: row.notes,
    ledByName: row.profiles?.full_name ?? null,
    ledByEmployeeNo: row.profiles?.employee_no ?? null,
    recordedAt: row.recorded_at,
  };
}

/**
 * Start resuscitation
 * POST /api/emergency/resuscitate
 * FIX: no `validate()` middleware was wired in, and even if it had been,
 * the old schema's triageId/resuscitationTeam/cprStartTime/status fields
 * don't map to any column on resuscitation_records — patient_id/
 * encounter_id/arrest_time/rhythm_at_arrest/cpr_started/led_by do.
 */
const startResuscitation = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const {
    patientId,
    encounterId,
    emergencyRegistrationId,
    arrestTime,
    rhythmAtArrest,
    cprStarted,
    notes,
    mutationId,
  } = req.validated;

  if (mutationId) {
    const existing = await checkMutation(mutationId);
    if (existing.applied && existing.entityId) {
      const { data: prior } = await supabase
        .from('resuscitation_records')
        .select(RESUSCITATION_SELECT)
        .eq('id', existing.entityId)
        .single();
      if (prior) {
        return res.status(201).json({
          success: true,
          message: 'Resuscitation started',
          data: toResuscitationResponse(prior),
        });
      }
    }
  }

  const now = new Date().toISOString();
  const { data: resuscitation, error } = await supabase
    .from('resuscitation_records')
    .insert([
      {
        patient_id: patientId,
        encounter_id: encounterId || null,
        arrest_time: arrestTime || now,
        rhythm_at_arrest: rhythmAtArrest || null,
        cpr_started: cprStarted || now,
        notes: notes || null,
        led_by: userId,
      },
    ])
    .select(RESUSCITATION_SELECT)
    .single();

  if (error) throw new DatabaseError(`Failed to start resuscitation: ${error.message}`);

  // Best-effort link back to the ED case this resuscitation came from —
  // there's no FK column for it on resuscitation_records, so the ED case
  // itself is what gets flagged instead.
  if (emergencyRegistrationId) {
    await supabase
      .from('emergency_registrations')
      .update({ outcome: 'resuscitation_active', outcome_time: now })
      .eq('id', emergencyRegistrationId)
      .then(({ error: linkError }) => {
        if (linkError) console.error('Failed to flag ED case as resuscitation-active:', linkError.message);
      });
  }

  await supabase.from('audit_logs').insert([
    {
      user_id: userId,
      action: 'INSERT',
      table_name: 'resuscitation_records',
      record_id: resuscitation.id,
      changes: { patient_id: patientId, cpr_started: resuscitation.cpr_started },
      ip_address: req.auditContext?.ip,
    },
  ]);

  if (mutationId) {
    await recordMutation({
      mutationId,
      entityType: 'resuscitation_record',
      entityId: resuscitation.id,
      operation: 'create',
      appliedBy: userId,
    });
  }

  res.status(201).json({
    success: true,
    message: 'Resuscitation started',
    data: toResuscitationResponse(resuscitation),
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
    .select(RESUSCITATION_SELECT)
    .eq('id', id)
    .single();

  if (error || !resuscitation) {
    throw new NotFoundError('Resuscitation record');
  }

  res.json({
    success: true,
    data: toResuscitationResponse(resuscitation),
  });
});

/**
 * Record resuscitation outcome (ROSC / deceased / handed to ICU, etc.)
 * PUT /api/emergency/resuscitate/:id
 * ADDED: previously there was no way to ever complete/document a
 * resuscitation once started — startResuscitation had no counterpart.
 */
const updateResuscitation = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const { id } = req.params;
  const { roscTime, outcome, medicationsGiven, defibrillationCount, totalCprDurationMins, notes } = req.validated;

  const updateData = {};
  if (roscTime !== undefined) updateData.rosc_time = roscTime;
  if (outcome !== undefined) updateData.outcome = outcome;
  if (medicationsGiven !== undefined) updateData.medications_given = medicationsGiven;
  if (defibrillationCount !== undefined) updateData.defibrillation_count = defibrillationCount;
  if (totalCprDurationMins !== undefined) updateData.total_cpr_duration_mins = totalCprDurationMins;
  if (notes !== undefined) updateData.notes = notes;

  const { data: resuscitation, error } = await supabase
    .from('resuscitation_records')
    .update(updateData)
    .eq('id', id)
    .select(RESUSCITATION_SELECT)
    .single();

  if (error || !resuscitation) {
    throw new NotFoundError('Resuscitation record');
  }

  await supabase.from('audit_logs').insert([
    {
      user_id: userId,
      action: 'UPDATE',
      table_name: 'resuscitation_records',
      record_id: id,
      changes: updateData,
      ip_address: req.auditContext?.ip,
    },
  ]);

  res.json({
    success: true,
    message: 'Resuscitation record updated',
    data: toResuscitationResponse(resuscitation),
  });
});

/**
 * Escalate to ICU/HDU/theatre/specialist
 * POST /api/emergency/escalate
 * FIX: previously inserted into `escalation_records`, a table that
 * doesn't exist in must_database.sql, and had no `validate()` middleware
 * wired in either — this endpoint could never succeed. There's no
 * dedicated escalation table, so this now records the disposition
 * directly on the emergency_registrations row it escalates.
 */
const escalatePatient = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const { emergencyRegistrationId, escalationType, reason, mutationId } = req.validated;

  if (mutationId) {
    const existing = await checkMutation(mutationId);
    if (existing.applied) {
      return res.status(201).json({
        success: true,
        message: 'Patient escalated successfully',
        data: {
          emergencyRegistrationId,
          escalationType,
          status: 'escalated',
        },
      });
    }
  }

  const now = new Date().toISOString();
  const { data: registration, error } = await supabase
    .from('emergency_registrations')
    .update({ outcome: `escalated_${escalationType}`, outcome_time: now })
    .eq('id', emergencyRegistrationId)
    .select(EMERGENCY_SELECT)
    .single();

  if (error || !registration) {
    throw new NotFoundError('Emergency registration');
  }

  await supabase.from('audit_logs').insert([
    {
      user_id: userId,
      action: 'ESCALATE',
      table_name: 'emergency_registrations',
      record_id: emergencyRegistrationId,
      changes: { escalation_type: escalationType, reason },
      ip_address: req.auditContext?.ip,
    },
  ]);

  if (mutationId) {
    await recordMutation({
      mutationId,
      entityType: 'emergency_registration',
      entityId: emergencyRegistrationId,
      operation: 'escalate',
      appliedBy: userId,
    });
  }

  res.status(201).json({
    success: true,
    message: 'Patient escalated successfully',
    data: {
      emergencyRegistrationId,
      escalationType,
      reason,
      status: 'escalated',
      escalatedAt: now,
      registration: toRegistrationResponse(registration),
    },
  });
});

/**
 * Delta-sync pull for the offline sync engine
 * GET /api/emergency/changes
 * ADDED: mirrors getAdmissionChanges in admissions.controller.js exactly —
 * requires the updated_at/version columns from
 * migrations/2026071601_emergency_offline_sync.sql. Without those columns
 * this table had no way to support an incremental "what changed since I
 * last synced" query, which is why Emergency wasn't wired into the
 * Flutter offline sync engine initially (see EmergencyRepositoryImpl's
 * file header).
 */
const getEmergencyChanges = asyncHandler(async (req, res) => {
  const { since, cursor, limit } = req.validated;

  let query = supabase
    .from('emergency_registrations')
    .select(`
      *,
      patients(first_name, last_name, hospital_no),
      profiles:triaged_by(full_name, employee_no)
    `)
    .order('updated_at', { ascending: true })
    .order('id', { ascending: true })
    .limit(limit);

  if (since) query = query.gte('updated_at', since);
  if (cursor) query = query.gt('id', cursor);

  const { data: registrations, error } = await query;
  if (error) throw new DatabaseError(`Failed to fetch emergency changes: ${error.message}`);

  const hasMore = registrations.length === limit;
  const last = registrations[registrations.length - 1];

  res.status(200).json({
    success: true,
    data: registrations.map((r) => ({
      ...r,
      patient_first_name: r.patients?.first_name ?? null,
      patient_last_name: r.patients?.last_name ?? null,
      patient_hospital_no: r.patients?.hospital_no ?? null,
      triaged_by_name: r.profiles?.full_name ?? null,
      triaged_by_employee_no: r.profiles?.employee_no ?? null,
      patients: undefined,
      profiles: undefined,
    })),
    pagination: {
      hasMore,
      nextCursor: hasMore ? last?.id ?? null : null,
      lastUpdatedAt: last?.updated_at ?? since ?? null,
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
  updateResuscitation,
  escalatePatient,
  getEmergencyChanges,
};
