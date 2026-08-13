const { supabase } = require('../config/supabase');
const { NotFoundError, AppError, DatabaseError, asyncHandler } = require('../utils/errors');
const { checkMutation, recordMutation } = require('../utils/mutationLedger');
const { notifyRoles } = require('../services/notifications.service');
const { USER_ROLES } = require('../utils/constants');

/**
 * ICU / HDU Controller
 *
 * FIX: rewritten end-to-end. The previous version had several independent,
 * compounding bugs:
 *   1. Table/column mismatches — inserted into a non-existent `icu_beds`
 *      table and a non-existent `clinical_alerts` table; used
 *      `unit_type`/`acuity_level`/`indication`/`status` on icu_admissions
 *      (real columns: `icu_type`/(no acuity column)/`admission_reason`/
 *      (no status column — active is `discharged_at IS NULL`)); used
 *      `icu_admission_id` on infusion_records (real column: `admission_id`,
 *      referencing the general `admissions` table, not icu_admissions).
 *   2. The validators in validators.js shared almost no field names with
 *      what this controller destructured from req.validated, so
 *      admitToICU/recordICUObservation/recordInfusion's own
 *      required-field checks always threw regardless of input — see the
 *      FIX note above icuAdmissionSchema in validators.js.
 *   3. `req.user.id` used throughout instead of `req.user.userId` (see
 *      middleware/auth.js's `authenticate` — the JWT payload field is
 *      `userId`), so admitted_by/recorded_by/started_by/stopped_by/
 *      discharged_by and every audit log's user_id were always null.
 *   4. Several audit-log inserts referenced undefined snake_case variables
 *      (`icu_admission_id`, `drug_name`) instead of the actual camelCase
 *      destructured ones (`icuAdmissionId`, `drugName`) — a plain
 *      ReferenceError that crashed those requests outright.
 *   5. stopInfusion/dischargeFromICU had no `validate()` middleware wired
 *      in icu.routes.js at all, so req.validated was always undefined.
 *
 * Design note: ICU has no bed-management table of its own. An ICU stay
 * (icu_admissions) always extends an existing general ward admission via
 * admission_id — ward/bed assignment is already handled by the Admissions
 * module. "Admit to ICU" here means "start critical-care documentation for
 * an already-admitted patient", not a parallel admission/bed-allocation
 * workflow. Stepping a patient down from ICU to a general ward is a ward
 * transfer — use Admissions' transferPatient for that; dischargeFromICU
 * here only closes out the critical-care record itself.
 */

const ICU_SELECT = `
  *,
  patients(hospital_no, first_name, last_name, date_of_birth, sex),
  admissions(status, ward_id, bed_id, wards(name), beds(bed_number)),
  profiles:admitted_by(full_name, employee_no)
`;

function toIcuAdmissionResponse(row) {
  const admission = row.admissions;
  return {
    icuAdmissionId: row.id,
    patientId: row.patient_id,
    admissionId: row.admission_id,
    hospitalNo: row.patients?.hospital_no ?? null,
    patientName: row.patients ? `${row.patients.first_name ?? ''} ${row.patients.last_name ?? ''}`.trim() : null,
    dateOfBirth: row.patients?.date_of_birth ?? null,
    sex: row.patients?.sex ?? null,
    wardName: admission?.wards?.name ?? null,
    bedNumber: admission?.beds?.bed_number ?? null,
    icuType: row.icu_type,
    admissionReason: row.admission_reason,
    apacheScore: row.apache_score,
    sofaScore: row.sofa_score,
    ventilated: row.ventilated,
    ventilationMode: row.ventilation_mode,
    fio2: row.fio2,
    peep: row.peep,
    onVasopressors: row.on_vasopressors,
    vasopressorDetails: row.vasopressor_details,
    onRenalSupport: row.on_renal_support,
    renalSupportDetails: row.renal_support_details,
    sedationScore: row.sedation_score,
    sepsisAlert: row.sepsis_alert,
    admittedAt: row.admitted_at,
    dischargedAt: row.discharged_at,
    dischargeDestination: row.discharge_destination,
    admittedByName: row.profiles?.full_name ?? null,
    admittedByEmployeeNo: row.profiles?.employee_no ?? null,
    isActive: row.discharged_at == null,
    createdAt: row.created_at,
    // ADDED — see migrations/2026072001_icu_offline_sync.sql. Lets the
    // Flutter offline sync engine track this the same way it does for
    // admissions/emergency registrations.
    updatedAt: row.updated_at,
    version: row.version,
  };
}

/**
 * Admit patient to ICU/HDU (start critical-care documentation)
 * POST /api/icu/admissions
 */
const admitToICU = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const {
    admissionId,
    patientId,
    icuType,
    admissionReason,
    apacheScore,
    sofaScore,
    ventilated,
    ventilationMode,
    fio2,
    peep,
    onVasopressors,
    vasopressorDetails,
    onRenalSupport,
    renalSupportDetails,
    sedationScore,
    sepsisAlert,
    mutationId,
  } = req.validated;

  if (mutationId) {
    const existing = await checkMutation(mutationId);
    if (existing.applied && existing.entityId) {
      const { data: prior } = await supabase.from('icu_admissions').select(ICU_SELECT).eq('id', existing.entityId).single();
      if (prior) {
        return res.status(201).json({
          success: true,
          message: 'Patient admitted to ICU successfully',
          data: toIcuAdmissionResponse(prior),
        });
      }
    }
  }

  const { data: admission, error: admissionError } = await supabase
    .from('admissions')
    .select('id, patient_id, status')
    .eq('id', admissionId)
    .maybeSingle();
  if (admissionError) throw new DatabaseError(admissionError.message);
  if (!admission) throw new NotFoundError('Admission');
  if (admission.patient_id !== patientId) {
    // FIX: mismatch, not a "not found" — NotFoundError always appends
    // " not found" to its argument, which mangled this into "...given
    // patient not found". This is a bad-request-shaped mismatch, so use
    // AppError directly with the full, already-correct sentence.
    throw new AppError('That admission does not belong to the given patient', 400);
  }

  const { data: icuAdmission, error } = await supabase
    .from('icu_admissions')
    .insert([
      {
        patient_id: patientId,
        admission_id: admissionId,
        icu_type: icuType,
        admission_reason: admissionReason,
        apache_score: apacheScore ?? null,
        sofa_score: sofaScore ?? null,
        ventilated,
        ventilation_mode: ventilationMode ?? null,
        fio2: fio2 ?? null,
        peep: peep ?? null,
        on_vasopressors: onVasopressors,
        vasopressor_details: vasopressorDetails ?? null,
        on_renal_support: onRenalSupport,
        renal_support_details: renalSupportDetails ?? null,
        sedation_score: sedationScore ?? null,
        sepsis_alert: sepsisAlert,
        admitted_by: userId,
      },
    ])
    .select(ICU_SELECT)
    .single();

  if (error) throw new DatabaseError(`Failed to admit patient to ICU: ${error.message}`);

  await supabase.from('audit_logs').insert([
    {
      user_id: userId,
      action: 'ICU_ADMISSION',
      table_name: 'icu_admissions',
      record_id: icuAdmission.id,
      changes: { patient_id: patientId, admission_id: admissionId, icu_type: icuType },
      ip_address: req.auditContext?.ip,
    },
  ]);

  if (mutationId) {
    await recordMutation({ mutationId, entityType: 'icu_admission', entityId: icuAdmission.id, operation: 'create', appliedBy: userId });
  }

  res.status(201).json({
    success: true,
    message: 'Patient admitted to ICU successfully',
    data: toIcuAdmissionResponse(icuAdmission),
  });
});

/**
 * Get ICU admission details
 * GET /api/icu/admissions/:id
 */
const getICUAdmission = asyncHandler(async (req, res) => {
  const { id } = req.params;

  const { data: icuAdmission, error } = await supabase
    .from('icu_admissions')
    .select(ICU_SELECT)
    .eq('id', id)
    .single();

  if (error || !icuAdmission) throw new NotFoundError('ICU admission');

  res.status(200).json({
    success: true,
    data: toIcuAdmissionResponse(icuAdmission),
  });
});

/**
 * Get the active ICU census (one row per icu_type)
 * GET /api/icu/census
 * ADDED — there was previously no way to list active ICU patients at all,
 * only fetch one already-known admission by ID. This is what the Flutter
 * ICU screen's main list is backed by.
 */
const getICUCensus = asyncHandler(async (req, res) => {
  const { data: rows, error } = await supabase
    .from('icu_admissions')
    .select(ICU_SELECT)
    .is('discharged_at', null)
    .order('admitted_at', { ascending: true });

  if (error) throw new DatabaseError(`Failed to fetch ICU census: ${error.message}`);

  const mapped = rows.map(toIcuAdmissionResponse);
  res.status(200).json({
    success: true,
    data: {
      icu: mapped.filter((r) => r.icuType === 'icu'),
      hdu: mapped.filter((r) => r.icuType === 'hdu'),
    },
  });
});

/**
 * Delta-sync pull for icu_admissions (offline sync engine)
 * GET /api/icu/admissions/changes
 * ADDED — mirrors getAdmissionChanges/getEmergencyChanges exactly.
 * Requires migrations/2026072001_icu_offline_sync.sql.
 */
const getICUAdmissionChanges = asyncHandler(async (req, res) => {
  const { since, cursor, limit } = req.validated;

  let query = supabase
    .from('icu_admissions')
    .select(ICU_SELECT)
    .order('updated_at', { ascending: true })
    .order('id', { ascending: true })
    .limit(limit);

  if (since) query = query.gte('updated_at', since);
  if (cursor) query = query.gt('id', cursor);

  const { data: rows, error } = await query;
  if (error) throw new DatabaseError(`Failed to fetch ICU admission changes: ${error.message}`);

  const hasMore = rows.length === limit;
  const last = rows[rows.length - 1];

  res.status(200).json({
    success: true,
    data: rows.map(toIcuAdmissionResponse),
    pagination: {
      hasMore,
      nextCursor: hasMore ? last?.id ?? null : null,
      lastUpdatedAt: last?.updated_at ?? since ?? null,
    },
  });
});

function toObservationResponse(row) {
  return {
    observationId: row.id,
    icuAdmissionId: row.icu_admission_id,
    patientId: row.patient_id,
    observedAt: row.observed_at,
    temperature: row.temperature,
    bpSystolic: row.bp_systolic,
    bpDiastolic: row.bp_diastolic,
    meanArterialPressure: row.mean_arterial_pressure,
    heartRate: row.heart_rate,
    respiratoryRate: row.respiratory_rate,
    spo2: row.spo2,
    etco2: row.etco2,
    gcsTotal: row.gcs_total,
    rassScore: row.rass_score,
    pupilLeft: row.pupil_left,
    pupilRight: row.pupil_right,
    urineOutputMlHr: row.urine_output_ml_hr,
    cvp: row.cvp,
    icp: row.icp,
    notes: row.notes,
    createdAt: row.created_at,
    updatedAt: row.updated_at,
    version: row.version,
  };
}

/**
 * Early warning flag — computed on the fly from whichever vitals were
 * supplied, NOT persisted (icu_observations has no score/status column,
 * unlike what the previous version assumed). Used only to decide whether
 * to raise an `alerts` row and to annotate the response.
 */
function computeEarlyWarningFlag(o) {
  let score = 0;
  if (o.respiratoryRate != null) {
    if (o.respiratoryRate > 24 || o.respiratoryRate < 9) score += 3;
    else if (o.respiratoryRate > 20) score += 1;
  }
  if (o.spo2 != null && o.spo2 < 92) score += 3;
  if (o.bpSystolic != null) {
    if (o.bpSystolic < 90 || o.bpSystolic > 200) score += 3;
  }
  if (o.heartRate != null) {
    if (o.heartRate > 130 || o.heartRate < 40) score += 3;
    else if (o.heartRate > 110) score += 1;
  }
  if (o.gcsTotal != null && o.gcsTotal < 15) score += 3;
  return { score, level: score >= 5 ? 'critical' : score >= 3 ? 'escalate' : 'stable' };
}

/**
 * Record ICU observation (critical-care flowsheet entry)
 * POST /api/icu/observations
 */
const recordICUObservation = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const { icuAdmissionId, mutationId, ...vitals } = req.validated;

  if (mutationId) {
    const existing = await checkMutation(mutationId);
    if (existing.applied && existing.entityId) {
      const { data: prior } = await supabase.from('icu_observations').select().eq('id', existing.entityId).single();
      if (prior) {
        return res.status(201).json({
          success: true,
          message: 'ICU observation recorded',
          data: toObservationResponse(prior),
          earlyWarning: computeEarlyWarningFlag(vitals),
        });
      }
    }
  }

  const { data: icuAdmission, error: lookupError } = await supabase
    .from('icu_admissions')
    .select('id, patient_id')
    .eq('id', icuAdmissionId)
    .maybeSingle();
  if (lookupError) throw new DatabaseError(lookupError.message);
  if (!icuAdmission) throw new NotFoundError('ICU admission');

  const { data: observation, error } = await supabase
    .from('icu_observations')
    .insert([
      {
        icu_admission_id: icuAdmissionId,
        patient_id: icuAdmission.patient_id,
        temperature: vitals.temperature ?? null,
        bp_systolic: vitals.bpSystolic ?? null,
        bp_diastolic: vitals.bpDiastolic ?? null,
        mean_arterial_pressure: vitals.meanArterialPressure ?? null,
        heart_rate: vitals.heartRate ?? null,
        respiratory_rate: vitals.respiratoryRate ?? null,
        spo2: vitals.spo2 ?? null,
        etco2: vitals.etco2 ?? null,
        gcs_total: vitals.gcsTotal ?? null,
        rass_score: vitals.rassScore ?? null,
        pupil_left: vitals.pupilLeft ?? null,
        pupil_right: vitals.pupilRight ?? null,
        urine_output_ml_hr: vitals.urineOutputMlHr ?? null,
        cvp: vitals.cvp ?? null,
        icp: vitals.icp ?? null,
        notes: vitals.notes ?? null,
        recorded_by: userId,
      },
    ])
    .select()
    .single();

  if (error) throw new DatabaseError(`Failed to record ICU observation: ${error.message}`);

  const ews = computeEarlyWarningFlag(vitals);
  if (ews.level === 'critical') {
    await supabase
      .from('alerts')
      .insert([
        {
          patient_id: icuAdmission.patient_id,
          alert_type: 'early_warning_score',
          severity: 'critical',
          title: 'ICU — critical early warning score',
          message: `Computed EWS ${ews.score} from latest observation`,
          linked_record_id: observation.id,
          linked_record_type: 'icu_observation',
          triggered_by: userId,
          is_system_generated: true,
        },
      ])
      .then(({ error: alertError }) => {
        if (alertError) console.error('Failed to create ICU EWS alert:', alertError.message);
      });

    // ADDED (notifications build-out): put a critical EWS in front of the
    // people who'd actually act on it, not just a row in a log nobody
    // reads.
    await notifyRoles({
      roles: [USER_ROLES.ICU_NURSE, USER_ROLES.NURSE, USER_ROLES.CLINICIAN, USER_ROLES.MEDICAL_DIRECTOR],
      type: 'icu_critical_ews',
      severity: 'critical',
      title: 'ICU — critical early warning score',
      message: `Computed EWS ${ews.score} from latest observation`,
      link: 'icu_admission_detail',
      relatedId: observation.id,
      relatedType: 'icu_observation',
      triggeredBy: userId,
      excludeUserId: userId,
    });
  }

  await supabase.from('audit_logs').insert([
    {
      user_id: userId,
      action: 'INSERT',
      table_name: 'icu_observations',
      record_id: observation.id,
      changes: { icu_admission_id: icuAdmissionId, ews_score: ews.score },
      ip_address: req.auditContext?.ip,
    },
  ]);

  if (mutationId) {
    await recordMutation({ mutationId, entityType: 'icu_observation', entityId: observation.id, operation: 'create', appliedBy: userId });
  }

  res.status(201).json({
    success: true,
    message: 'ICU observation recorded',
    data: toObservationResponse(observation),
    earlyWarning: { score: ews.score, level: ews.level },
  });
});

/**
 * Delta-sync pull for icu_observations across all admissions
 * GET /api/icu/observations/changes
 * ADDED — distinct from GET /icu/observations/:admissionId, which is
 * scoped to one admission for the on-screen flowsheet.
 */
const getICUObservationChanges = asyncHandler(async (req, res) => {
  const { since, cursor, limit } = req.validated;

  let query = supabase
    .from('icu_observations')
    .select('*')
    .order('updated_at', { ascending: true })
    .order('id', { ascending: true })
    .limit(limit);

  if (since) query = query.gte('updated_at', since);
  if (cursor) query = query.gt('id', cursor);

  const { data: rows, error } = await query;
  if (error) throw new DatabaseError(`Failed to fetch ICU observation changes: ${error.message}`);

  const hasMore = rows.length === limit;
  const last = rows[rows.length - 1];

  res.status(200).json({
    success: true,
    data: rows.map(toObservationResponse),
    pagination: {
      hasMore,
      nextCursor: hasMore ? last?.id ?? null : null,
      lastUpdatedAt: last?.updated_at ?? since ?? null,
    },
  });
});

/**
 * Get ICU observations for an admission
 * GET /api/icu/observations/:admissionId
 * Query: ?limit=20&fromTime=<ISO datetime>
 */
const getICUObservations = asyncHandler(async (req, res) => {
  const { admissionId } = req.params;
  const limit = Math.min(parseInt(req.query.limit, 10) || 20, 200);
  const fromTime = req.query.fromTime;

  let query = supabase
    .from('icu_observations')
    .select('*')
    .eq('icu_admission_id', admissionId)
    .order('observed_at', { ascending: false })
    .limit(limit);

  if (fromTime) query = query.gte('observed_at', fromTime);

  const { data: observations, error } = await query;
  if (error) throw new DatabaseError(`Failed to fetch ICU observations: ${error.message}`);

  res.status(200).json({
    success: true,
    total: observations.length,
    data: observations.map(toObservationResponse),
  });
});

function toInfusionResponse(row) {
  return {
    infusionId: row.id,
    patientId: row.patient_id,
    admissionId: row.admission_id,
    drugName: row.drug_name,
    concentration: row.concentration,
    rateMlHr: row.rate_ml_hr,
    totalVolumeMl: row.total_volume_ml,
    route: row.route,
    startedAt: row.started_at,
    stoppedAt: row.stopped_at,
    reason: row.reason,
    notes: row.notes,
    isActive: row.stopped_at == null,
    createdAt: row.created_at,
    updatedAt: row.updated_at,
    version: row.version,
  };
}

/**
 * Record infusion / IV therapy
 * POST /api/icu/infusions
 */
const recordInfusion = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const { admissionId, patientId, drugName, concentration, rateMlHr, totalVolumeMl, route, reason, mutationId } = req.validated;

  if (mutationId) {
    const existing = await checkMutation(mutationId);
    if (existing.applied && existing.entityId) {
      const { data: prior } = await supabase.from('infusion_records').select().eq('id', existing.entityId).single();
      if (prior) {
        return res.status(201).json({ success: true, message: 'Infusion recorded', data: toInfusionResponse(prior) });
      }
    }
  }

  const { data: infusion, error } = await supabase
    .from('infusion_records')
    .insert([
      {
        patient_id: patientId,
        admission_id: admissionId,
        drug_name: drugName,
        concentration: concentration ?? null,
        rate_ml_hr: rateMlHr ?? null,
        total_volume_ml: totalVolumeMl ?? null,
        route,
        reason: reason ?? null,
        started_at: new Date().toISOString(),
        started_by: userId,
      },
    ])
    .select()
    .single();

  if (error) throw new DatabaseError(`Failed to record infusion: ${error.message}`);

  await supabase.from('audit_logs').insert([
    {
      user_id: userId,
      action: 'INSERT',
      table_name: 'infusion_records',
      record_id: infusion.id,
      changes: { admission_id: admissionId, drug_name: drugName },
      ip_address: req.auditContext?.ip,
    },
  ]);

  if (mutationId) {
    await recordMutation({ mutationId, entityType: 'infusion_record', entityId: infusion.id, operation: 'create', appliedBy: userId });
  }

  res.status(201).json({
    success: true,
    message: 'Infusion recorded',
    data: toInfusionResponse(infusion),
  });
});

/**
 * Delta-sync pull for infusion_records across all admissions
 * GET /api/icu/infusions/changes
 * ADDED — distinct from GET /icu/infusions/:admissionId, which is scoped
 * to one admission for the on-screen infusion list.
 */
const getInfusionChanges = asyncHandler(async (req, res) => {
  const { since, cursor, limit } = req.validated;

  let query = supabase
    .from('infusion_records')
    .select('*')
    .order('updated_at', { ascending: true })
    .order('id', { ascending: true })
    .limit(limit);

  if (since) query = query.gte('updated_at', since);
  if (cursor) query = query.gt('id', cursor);

  const { data: rows, error } = await query;
  if (error) throw new DatabaseError(`Failed to fetch infusion changes: ${error.message}`);

  const hasMore = rows.length === limit;
  const last = rows[rows.length - 1];

  res.status(200).json({
    success: true,
    data: rows.map(toInfusionResponse),
    pagination: {
      hasMore,
      nextCursor: hasMore ? last?.id ?? null : null,
      lastUpdatedAt: last?.updated_at ?? since ?? null,
    },
  });
});

/**
 * List infusions for an admission (active + recently stopped)
 * GET /api/icu/infusions/:admissionId
 * ADDED — there was previously no way to list the drips currently running
 * for a patient, only start one (with no ID returned to the UI ahead of
 * time) or stop one by an ID you'd have to already know.
 */
const getInfusions = asyncHandler(async (req, res) => {
  const { admissionId } = req.params;

  const { data: infusions, error } = await supabase
    .from('infusion_records')
    .select('*')
    .eq('admission_id', admissionId)
    .order('started_at', { ascending: false });

  if (error) throw new DatabaseError(`Failed to fetch infusions: ${error.message}`);

  res.status(200).json({
    success: true,
    data: infusions.map(toInfusionResponse),
  });
});

/**
 * Stop infusion
 * PUT /api/icu/infusions/:id/stop
 * FIX: route had no validate() middleware wired in at all — req.validated
 * was always undefined, though this controller happened to destructure it
 * with defaults rather than a hard required-field check, so it degraded to
 * "reason is always ignored" rather than an outright crash.
 */
const stopInfusion = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const { id } = req.params;
  const { reason, mutationId } = req.validated;

  if (mutationId) {
    const existing = await checkMutation(mutationId);
    if (existing.applied) {
      const { data: prior } = await supabase.from('infusion_records').select().eq('id', id).single();
      if (prior) return res.status(200).json({ success: true, message: 'Infusion stopped', data: toInfusionResponse(prior) });
    }
  }

  const { data: infusion, error } = await supabase
    .from('infusion_records')
    .update({
      stopped_at: new Date().toISOString(),
      reason: reason ?? undefined,
      stopped_by: userId,
    })
    .eq('id', id)
    .select()
    .single();

  if (error || !infusion) throw new NotFoundError('Infusion record');

  await supabase.from('audit_logs').insert([
    {
      user_id: userId,
      action: 'UPDATE',
      table_name: 'infusion_records',
      record_id: id,
      changes: { stopped_at: infusion.stopped_at, reason },
      ip_address: req.auditContext?.ip,
    },
  ]);

  if (mutationId) {
    await recordMutation({ mutationId, entityType: 'infusion_record', entityId: id, operation: 'update', appliedBy: userId });
  }

  res.status(200).json({
    success: true,
    message: 'Infusion stopped',
    data: toInfusionResponse(infusion),
  });
});

/**
 * Discharge / close out an ICU critical-care episode
 * POST /api/icu/discharge
 * FIX: route had no validate() middleware wired in, and the audit log
 * insert referenced an undefined `icu_admission_id` variable (only
 * `icuAdmissionId` was ever destructured) — a ReferenceError that crashed
 * the request after the actual discharge update had already gone through,
 * leaving the response looking like a 500 even though the data change
 * succeeded.
 */
const dischargeFromICU = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const { icuAdmissionId, dischargeDestination, mutationId } = req.validated;

  if (mutationId) {
    const existing = await checkMutation(mutationId);
    if (existing.applied) {
      const { data: prior } = await supabase.from('icu_admissions').select(ICU_SELECT).eq('id', icuAdmissionId).single();
      if (prior) return res.status(200).json({ success: true, message: 'ICU episode closed out', data: toIcuAdmissionResponse(prior) });
    }
  }

  const { data: icuAdmission, error } = await supabase
    .from('icu_admissions')
    .update({
      discharged_at: new Date().toISOString(),
      discharge_destination: dischargeDestination ?? null,
    })
    .eq('id', icuAdmissionId)
    .select(ICU_SELECT)
    .single();

  if (error || !icuAdmission) throw new NotFoundError('ICU admission');

  await supabase.from('audit_logs').insert([
    {
      user_id: userId,
      action: 'ICU_DISCHARGE',
      table_name: 'icu_admissions',
      record_id: icuAdmissionId,
      changes: { discharge_destination: dischargeDestination },
      ip_address: req.auditContext?.ip,
    },
  ]);

  if (mutationId) {
    await recordMutation({ mutationId, entityType: 'icu_admission', entityId: icuAdmissionId, operation: 'discharge', appliedBy: userId });
  }

  res.status(200).json({
    success: true,
    message: 'ICU episode closed out',
    data: toIcuAdmissionResponse(icuAdmission),
  });
});

/**
 * ICU unit dashboard — census + acuity indicators.
 * GET /api/icu/dashboard/:unitType
 * FIX: previously queried the non-existent `icu_beds` table for bed
 * capacity — there's no bed-management table for ICU (see file header),
 * so this now reports census/acuity stats only, which is what's actually
 * backed by real columns.
 */
const getICUDashboard = asyncHandler(async (req, res) => {
  const { unitType } = req.params;
  const icuType = unitType?.toLowerCase() === 'hdu' ? 'hdu' : 'icu';

  const { data: activeAdmissions, error } = await supabase
    .from('icu_admissions')
    .select('id, ventilated, on_vasopressors, on_renal_support, sepsis_alert, admitted_at')
    .eq('icu_type', icuType)
    .is('discharged_at', null);

  if (error) throw new DatabaseError(`Failed to fetch ICU dashboard: ${error.message}`);

  const { data: recentCritical } = await supabase
    .from('alerts')
    .select('id, message, created_at')
    .eq('alert_type', 'early_warning_score')
    .eq('severity', 'critical')
    .gte('created_at', new Date(Date.now() - 24 * 60 * 60 * 1000).toISOString())
    .limit(10);

  res.status(200).json({
    success: true,
    unitType: icuType,
    data: {
      activeAdmissions: activeAdmissions.length,
      ventilated: activeAdmissions.filter((a) => a.ventilated).length,
      onVasopressors: activeAdmissions.filter((a) => a.on_vasopressors).length,
      onRenalSupport: activeAdmissions.filter((a) => a.on_renal_support).length,
      sepsisAlerts: activeAdmissions.filter((a) => a.sepsis_alert).length,
      recentCriticalObservations: recentCritical?.length ?? 0,
    },
  });
});

module.exports = {
  admitToICU,
  getICUAdmission,
  getICUCensus,
  getICUAdmissionChanges,
  recordICUObservation,
  getICUObservations,
  getICUObservationChanges,
  recordInfusion,
  getInfusions,
  getInfusionChanges,
  stopInfusion,
  dischargeFromICU,
  getICUDashboard,
};
