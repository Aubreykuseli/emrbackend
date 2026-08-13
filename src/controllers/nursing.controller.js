const { createClient } = require('@supabase/supabase-js');
const { AppError, asyncHandler } = require('../utils/errors');

const supabase = createClient(
  process.env.SUPABASE_URL,
  process.env.SUPABASE_SERVICE_ROLE_KEY
);

/**
 * Nursing Documentation & Care Management Controller
 * M07: Nursing module - assessments, care plans, wound care, MAR
 *
 * FIX (nursing screen build-out) — this file had several serious bugs,
 * documented individually below where fixed. Summary:
 *   1. Every function used `req.user.id`, which does not exist — the auth
 *      middleware sets `req.user.userId` (see middleware/auth.js). Every
 *      assessed_by/created_by/administered_by/verified_by column was
 *      always being written as null/undefined, breaking the accountability
 *      trail the brief's Patient Safety Framework (9.2) explicitly
 *      requires ("User accountability through audit logs").
 *   2. createCarePlan destructured admissionId/problems/goals from
 *      req.validated, but carePlanSchema (utils/validators.js) declares
 *      encounterId/diagnosis/interventions/expectedOutcomes/status/
 *      reviewDate — none of the names matched. Since the controller then
 *      required `problems` to be present, and it could never be present
 *      (Zod strips undeclared fields), POST /api/nursing/care-plans
 *      threw 400 on literally every request.
 *   3. recordWoundCare destructured assessment/treatment, but
 *      woundCareSchema declares woundType/woundSize/woundColor/drainage/
 *      painScore/treatmentProvided/nextReviewDate — same class of bug as
 *      #2, silently dropping everything the client actually submitted
 *      (mirrors the prescriptionCreateSchema bug fixed earlier this
 *      session) and never persisting the required woundType field at all.
 *   4. Audit-log description strings referenced patient_id/wound_location/
 *      drug_name (snake_case) when the actual in-scope variables were
 *      patientId/woundLocation/drugName (camelCase) — undeclared-variable
 *      ReferenceErrors that crashed the request with a 500 *after* the
 *      real record had already been successfully inserted, so the client
 *      saw a failure for an action that had actually partially succeeded.
 *   5. audit_logs inserts used a schema (entity_type/entity_id/description/
 *      timestamp) that doesn't match the audit_logs table used by every
 *      other controller in this codebase (user_id/action/table_name/
 *      record_id/new_data/ip_address — see admissions.controller.js,
 *      prescriptions.controller.js, etc.). Postgrest would reject the
 *      unknown columns, and since the error was never checked, every
 *      nursing audit log write was silently failing.
 *   6. FIX (schema-cache errors — assessment_data / created_date /
 *      assessed_by[wound] / administration_time): every insert/select/
 *      update in this file targeted columns that simply don't exist on
 *      the real nursing_assessments / care_plans / wound_care_records /
 *      medication_administration_records tables (see migrations/
 *      must_database.sql — these tables were already live with a
 *      different, more specific column set: fall_risk_score,
 *      pressure_sore_risk_score, goal/intervention/expected_outcome,
 *      wound_appearance/exudate/dressing_type, scheduled_time/
 *      administered_at, etc.). Rather than rewrite the Zod schemas,
 *      Flutter models, and nursing screen forms to match the real
 *      column names (a much larger, riskier change for no functional
 *      gain), every function below now maps the existing request shape
 *      onto the real columns, and every response is reshaped back into
 *      the exact JSON shape the Flutter app already expects — so the
 *      client needs no changes at all. Fields with no matching real
 *      column (assessmentType, consciousnessLevel) are preserved
 *      losslessly in a hidden metadata footer appended to `notes`
 *      (see packAssessmentNotes/unpackAssessmentNotes) rather than
 *      silently dropped.
 */

/**
 * ADDED (nursing screen build-out): the GET endpoints below only ever
 * returned raw assessed_by/created_by/administered_by/verified_by UUIDs
 * — no name, unusable directly in a UI. Other controllers resolve this
 * with a Postgrest embedded join (`profiles!some_fkey_name(full_name)`),
 * but that requires knowing the exact FK constraint name, which isn't
 * verifiable here (no migration file for these tables in this repo).
 * Guessing wrong would 500 the endpoint outright, so this does a second,
 * explicit query instead — slightly more round-trips, zero risk of
 * depending on an unverified constraint name.
 */
async function attachNames(records, fields) {
  const ids = new Set();
  for (const record of records) {
    for (const field of fields) {
      if (record[field]) ids.add(record[field]);
    }
  }
  if (ids.size === 0) return records;

  const { data: profiles } = await supabase
    .from('profiles')
    .select('id, full_name')
    .in('id', Array.from(ids));

  const nameById = new Map((profiles || []).map((p) => [p.id, p.full_name]));

  return records.map((record) => {
    const withNames = { ...record };
    for (const field of fields) {
      if (record[field]) withNames[`${field}_name`] = nameById.get(record[field]) || null;
    }
    return withNames;
  });
}

// FIX #6: nursing_assessments has no assessment_type/assessment_data
// columns. assessmentType and consciousnessLevel (the two data.* fields
// with no matching real column — mobilityStatus/nutritionalStatus/
// skinIntegrity/painLevel/notes all map onto real columns directly, see
// createNursingAssessment) are packed into a hidden footer appended to
// the real `notes` column, delimited by a control character so it can't
// collide with anything a nurse would actually type.
//
// FIX (Unicode escape sequence 500 on every save): this marker used to be
// '\u0000meta:' — a literal NUL byte. Postgres's `text` type cannot store
// a NUL byte at all (it's a C-string under the hood), and its JSON parser
// rejects the \u0000 escape outright with exactly the error this endpoint
// was throwing: "unsupported Unicode escape sequence". Every single
// assessment insert was therefore guaranteed to fail once it reached
// Postgres. Switched to the ASCII Unit Separator (0x1F) instead — still a
// non-printable control character no nurse can type from a keyboard, but
// one Postgres text columns store just fine.
const ASSESSMENT_META_MARKER = '\u001fmeta:';

function packAssessmentNotes(notes, meta) {
  const metaJson = JSON.stringify(meta);
  const base = notes && notes.trim() ? notes.trim() : '';
  return `${base}${ASSESSMENT_META_MARKER}${metaJson}`;
}

function unpackAssessmentNotes(storedNotes) {
  const raw = storedNotes || '';
  const idx = raw.indexOf(ASSESSMENT_META_MARKER);
  if (idx === -1) return { notes: raw || null, meta: {} };
  const notes = raw.slice(0, idx) || null;
  let meta = {};
  try {
    meta = JSON.parse(raw.slice(idx + ASSESSMENT_META_MARKER.length));
  } catch {
    meta = {};
  }
  return { notes, meta };
}

// Reshapes a real nursing_assessments row (+ attachNames' assessed_by_name)
// back into the { assessment_type, assessment_data: {...} } shape the
// Flutter NursingAssessmentModel/UI already expects.
function toAssessmentResponse(row) {
  const { notes, meta } = unpackAssessmentNotes(row.notes);
  return {
    ...row,
    assessment_type: meta.assessmentType || 'initial',
    assessment_data: {
      consciousnessLevel: meta.consciousnessLevel || null,
      mobilityStatus: row.mobility_status || null,
      nutritionalStatus: row.nutritional_risk || null,
      skinIntegrity: row.skin_integrity || null,
      painLevel: row.pain_assessment ? parseInt(row.pain_assessment, 10) || null : null,
      notes,
    },
    notes,
  };
}

/**
 * POST /api/nursing/assessments
 * Create nursing assessment
 */
exports.createNursingAssessment = asyncHandler(async (req, res) => {
  const { patientId, assessmentType, data } = req.validated;
  const userId = req.user.userId;

  if (!patientId || !assessmentType) {
    throw new AppError('patientId and assessmentType are required', 400);
  }

  const d = data || {};
  const storedNotes = packAssessmentNotes(d.notes, {
    assessmentType,
    consciousnessLevel: d.consciousnessLevel || undefined,
  });

  const { data: assessment, error } = await supabase
    .from('nursing_assessments')
    .insert([{
      patient_id: patientId,
      assessment_date: new Date().toISOString(),
      mobility_status: d.mobilityStatus || null,
      nutritional_risk: d.nutritionalStatus || null,
      skin_integrity: d.skinIntegrity || null,
      pain_assessment: d.painLevel != null ? `${d.painLevel}/10` : null,
      notes: storedNotes,
      assessed_by: userId,
    }])
    .select()
    .single();

  if (error) throw new AppError(error.message, 500);

  await supabase.from('audit_logs').insert({
    user_id: userId,
    action: 'CREATE',
    table_name: 'nursing_assessments',
    record_id: assessment.id,
    new_data: assessment,
    ip_address: req.auditContext?.ip,
  });

  res.status(201).json({
    success: true,
    message: 'Nursing assessment created',
    data: toAssessmentResponse(assessment),
  });
});

/**
 * GET /api/nursing/assessments/:patientId
 * Get nursing assessments for patient
 * Query: ?limit=10
 * FIX #6: the `type` filter was dropped — assessment_type isn't a real
 * column to filter on at the DB level (see packAssessmentNotes), and the
 * Flutter client (nursing_repository_impl.dart) never actually sends
 * this query param, so this is a no-op removal, not a behavior change.
 */
exports.getNursingAssessments = asyncHandler(async (req, res) => {
  const { patientId } = req.params;
  const { limit = 10 } = req.query;

  const { data: assessments, error } = await supabase
    .from('nursing_assessments')
    .select('*')
    .eq('patient_id', patientId)
    .order('assessment_date', { ascending: false })
    .limit(parseInt(limit));

  if (error) throw new AppError(error.message, 500);

  const withNames = await attachNames(assessments, ['assessed_by']);

  res.status(200).json({
    success: true,
    total: withNames.length,
    data: withNames.map(toAssessmentResponse),
  });
});

/**
 * POST /api/nursing/care-plans
 * Create care plan
 * FIX #6: care_plans' real columns are goal/intervention/expected_outcome
 * /evaluation/start_date/review_date (goal and intervention are NOT
 * NULL) — there is no diagnosis, interventions/expectedOutcomes
 * (plural), encounter_id, created_date, updated_date, or updated_by
 * column. `goal` is what the Flutter care-plan tab actually displays as
 * the plan's title, and `diagnosis` is exactly that in this app's usage,
 * so diagnosis is stored directly as `goal` (falling back to a trimmed
 * expectedOutcomes when no diagnosis was given, to satisfy the NOT NULL
 * constraint with real user-entered content rather than a placeholder).
 * encounterId has no home in this table and isn't shown anywhere in the
 * care plan UI, so it isn't persisted.
 */
exports.createCarePlan = asyncHandler(async (req, res) => {
  const { patientId, diagnosis, interventions, expectedOutcomes, status, reviewDate } = req.validated;
  const userId = req.user.userId;

  if (!patientId || !interventions || !expectedOutcomes) {
    throw new AppError('patientId, interventions, and expectedOutcomes are required', 400);
  }

  const goal = (diagnosis && diagnosis.trim()) || expectedOutcomes.trim().slice(0, 500);

  const { data: carePlan, error } = await supabase
    .from('care_plans')
    .insert([{
      patient_id: patientId,
      goal,
      intervention: interventions,
      expected_outcome: expectedOutcomes,
      review_date: reviewDate || null,
      status: status || 'active',
      created_by: userId,
    }])
    .select()
    .single();

  if (error) throw new AppError(error.message, 500);

  await supabase.from('audit_logs').insert({
    user_id: userId,
    action: 'CREATE',
    table_name: 'care_plans',
    record_id: carePlan.id,
    new_data: carePlan,
    ip_address: req.auditContext?.ip,
  });

  res.status(201).json({
    success: true,
    message: 'Care plan created',
    data: toCarePlanResponse(carePlan),
  });
});

function toCarePlanResponse(row) {
  return {
    ...row,
    diagnosis: row.goal,
    interventions: row.intervention,
    expected_outcomes: row.expected_outcome,
    created_date: row.created_at,
  };
}

/**
 * GET /api/nursing/care-plans/:patientId
 * Get active care plan for patient
 * FIX: distinguish "no active care plan" (expected, common) from a real
 * database error — both used to surface identically as a 404 with a
 * misleading "not found" message even on a genuine DB failure.
 * FIX #6: order by created_at (real column), not created_date.
 */
exports.getCarePlan = asyncHandler(async (req, res) => {
  const { patientId } = req.params;

  const { data: carePlan, error } = await supabase
    .from('care_plans')
    .select('*')
    .eq('patient_id', patientId)
    .eq('status', 'active')
    .order('created_at', { ascending: false })
    .limit(1)
    .single();

  if (error) {
    // PGRST116 = "no rows found" for .single() — a normal, expected state,
    // not a server error.
    if (error.code === 'PGRST116') {
      throw new AppError('No active care plan found', 404);
    }
    throw new AppError(error.message, 500);
  }

  const [withNames] = await attachNames([carePlan], ['created_by']);

  res.status(200).json({
    success: true,
    data: toCarePlanResponse(withNames),
  });
});

/**
 * PUT /api/nursing/care-plans/:id
 * Update care plan
 * FIX #6: real columns are intervention/expected_outcome/status;
 * updated_at is maintained automatically by the trg_care_plans_updated
 * trigger (see must_database.sql) — there's no updated_by column.
 */
exports.updateCarePlan = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const { interventions, expectedOutcomes, status } = req.validated;
  const userId = req.user.userId;

  const { data: carePlan, error } = await supabase
    .from('care_plans')
    .update({
      intervention: interventions || undefined,
      expected_outcome: expectedOutcomes || undefined,
      status: status || undefined,
    })
    .eq('id', id)
    .select()
    .single();

  if (error) throw new AppError('Care plan not found', 404);

  await supabase.from('audit_logs').insert({
    user_id: userId,
    action: 'UPDATE',
    table_name: 'care_plans',
    record_id: id,
    new_data: carePlan,
    ip_address: req.auditContext?.ip,
  });

  res.status(200).json({
    success: true,
    message: 'Care plan updated',
    data: toCarePlanResponse(carePlan),
  });
});

// FIX #6: wound_care_records has no wound_color/drainage/pain_score/
// treatment_provided/assessed_by/status/assessment_date/encounter_id
// columns. Real columns used instead: wound_appearance (↔ woundColor),
// exudate (↔ drainage — same clinical concept, different name),
// dressing_changed_by (↔ assessed_by — who performed the care, from the
// authenticated session per this file's existing accountability
// convention), recorded_at (↔ assessment_date). painScore and
// treatmentProvided have no matching column at all, so both are folded
// into the real `notes` column as a leading "Pain: n/10" line plus the
// treatment narrative, and split back out on read.
function toWoundCareResponse(row) {
  const raw = row.notes || '';
  const painMatch = raw.match(/^Pain:\s*(\d+)\/10\n?/);
  const painScore = painMatch ? parseInt(painMatch[1], 10) : null;
  const treatmentProvided = painMatch ? raw.slice(painMatch[0].length) : raw;
  return {
    ...row,
    wound_color: row.wound_appearance || null,
    drainage: row.exudate || null,
    pain_score: painScore,
    treatment_provided: treatmentProvided || null,
    next_review_date: row.next_change_date,
    assessment_date: row.recorded_at,
    assessed_by: row.dressing_changed_by,
    assessed_by_name: row.dressing_changed_by_name,
  };
}

/**
 * POST /api/nursing/wound-care
 * Record wound assessment and care
 * FIX: rewritten to match woundCareSchema's actual fields (see file header).
 * FIX #6: mapped onto wound_care_records' real columns (see comment above
 * toWoundCareResponse).
 */
exports.recordWoundCare = asyncHandler(async (req, res) => {
  const {
    patientId,
    woundLocation,
    woundType,
    woundSize,
    woundColor,
    drainage,
    painScore,
    treatmentProvided,
    nextReviewDate,
  } = req.validated;
  const userId = req.user.userId;

  if (!patientId || !woundLocation || !woundType || !treatmentProvided) {
    throw new AppError('patientId, woundLocation, woundType, and treatmentProvided are required', 400);
  }

  const sizeParts = [];
  if (woundSize?.length != null) sizeParts.push(`${woundSize.length}cm (L)`);
  if (woundSize?.width != null) sizeParts.push(`${woundSize.width}cm (W)`);
  const woundSizeText = sizeParts.length ? sizeParts.join(' x ') : null;
  const woundDepthText = woundSize?.depth != null ? `${woundSize.depth}cm` : null;

  const notesParts = [];
  if (painScore != null) notesParts.push(`Pain: ${painScore}/10`);
  notesParts.push(treatmentProvided);
  const combinedNotes = notesParts.join('\n');

  const { data: woundRecord, error } = await supabase
    .from('wound_care_records')
    .insert([{
      patient_id: patientId,
      wound_location: woundLocation,
      wound_type: woundType,
      wound_size: woundSizeText,
      wound_depth: woundDepthText,
      wound_appearance: woundColor || null,
      exudate: drainage || null,
      dressing_changed_by: userId,
      next_change_date: nextReviewDate || null,
      notes: combinedNotes,
    }])
    .select()
    .single();

  if (error) throw new AppError(error.message, 500);

  await supabase.from('audit_logs').insert({
    user_id: userId,
    action: 'CREATE',
    table_name: 'wound_care_records',
    record_id: woundRecord.id,
    new_data: woundRecord,
    ip_address: req.auditContext?.ip,
  });

  const [withNames] = await attachNames([woundRecord], ['dressing_changed_by']);

  res.status(201).json({
    success: true,
    message: 'Wound care recorded',
    data: toWoundCareResponse(withNames),
  });
});

/**
 * GET /api/nursing/wound-care/:patientId
 * Get wound care records for patient
 * FIX #6: order by recorded_at (real column), not assessment_date.
 */
exports.getWoundCareHistory = asyncHandler(async (req, res) => {
  const { patientId } = req.params;
  const { limit = 10 } = req.query;

  const { data: records, error } = await supabase
    .from('wound_care_records')
    .select('*')
    .eq('patient_id', patientId)
    .order('recorded_at', { ascending: false })
    .limit(parseInt(limit));

  if (error) throw new AppError(error.message, 500);

  const withNames = await attachNames(records, ['dressing_changed_by']);

  res.status(200).json({
    success: true,
    total: withNames.length,
    data: withNames.map(toWoundCareResponse),
  });
});

// FIX #6: medication_administration_records has no administration_time
// or recorded_at column — the real timestamp column is administered_at,
// which "time administered" maps onto directly. There's also no
// verified_by/verified_at column; the closest real equivalent is
// witness_id (a second nurse witnessing/co-signing the administration,
// standard practice for controlled substances), used as the
// verification signal instead.
function toMarResponse(row) {
  return {
    ...row,
    administration_time: row.administered_at,
    verified_by: row.witness_id,
    verified_by_name: row.witness_id_name,
  };
}

/**
 * POST /api/nursing/mar
 * Record medication administration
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
  const userId = req.user.userId;

  if (!patientId || !drugName || !timeAdministered) {
    throw new AppError('patientId, drugName, and timeAdministered are required', 400);
  }

  const { data: mar, error } = await supabase
    .from('medication_administration_records')
    .insert([{
      patient_id: patientId,
      prescription_id: prescriptionId || null,
      drug_name: drugName,
      dose,
      administered_at: timeAdministered,
      route: route || 'oral',
      notes,
      // FIX: administeredBy is intentionally NOT read from req.validated
      // here even though the schema allows it — accountability for who
      // actually gave the medication should come from the authenticated
      // session, not a client-supplied field.
      administered_by: userId,
      status: 'administered',
    }])
    .select()
    .single();

  if (error) throw new AppError(error.message, 500);

  await supabase.from('audit_logs').insert({
    user_id: userId,
    action: 'CREATE',
    table_name: 'medication_administration_records',
    record_id: mar.id,
    new_data: mar,
    ip_address: req.auditContext?.ip,
  });

  res.status(201).json({
    success: true,
    message: 'Medication administration recorded',
    data: toMarResponse(mar),
  });
});

/**
 * GET /api/nursing/mar/:patientId
 * Get medication administration records
 * Query: ?from_date=date&to_date=date&limit=20
 * FIX #6: filter/order by administered_at (real column), not
 * administration_time.
 */
exports.getMedicationAdministrationRecords = asyncHandler(async (req, res) => {
  const { patientId } = req.params;
  const { from_date, to_date, limit = 20 } = req.query;

  let query = supabase
    .from('medication_administration_records')
    .select('*')
    .eq('patient_id', patientId)
    .order('administered_at', { ascending: false });

  if (from_date) {
    query = query.gte('administered_at', from_date);
  }

  if (to_date) {
    query = query.lte('administered_at', to_date);
  }

  const { data: records, error } = await query.limit(parseInt(limit));

  if (error) throw new AppError(error.message, 500);

  const withNames = await attachNames(records, ['administered_by', 'witness_id']);

  res.status(200).json({
    success: true,
    total: withNames.length,
    data: withNames.map(toMarResponse),
  });
});

/**
 * POST /api/nursing/mar/:marId/verify
 * Verify medication administration
 * FIX #6: witness_id is the real column standing in for verification
 * (see comment above toMarResponse) — verified_by/verified_at don't exist.
 */
exports.verifyMedicationAdministration = asyncHandler(async (req, res) => {
  const { marId } = req.params;
  const userId = req.user.userId;

  const { data: mar, error } = await supabase
    .from('medication_administration_records')
    .update({
      status: 'verified',
      witness_id: userId,
    })
    .eq('id', marId)
    .select()
    .single();

  if (error) throw new AppError('MAR record not found', 404);

  await supabase.from('audit_logs').insert({
    user_id: userId,
    action: 'UPDATE',
    table_name: 'medication_administration_records',
    record_id: marId,
    new_data: mar,
    ip_address: req.auditContext?.ip,
  });

  res.status(200).json({
    success: true,
    message: 'Medication administration verified',
    data: toMarResponse(mar),
  });
});

/**
 * GET /api/nursing/all
 * ADDED so the Nursing screen shows every patient's nursing records —
 * across all four record types — in one unified table, same as
 * Vitals/Prescriptions/Lab Results/Clinical Notes/Imaging, instead of
 * requiring a patient to be selected first. Each of the four tables has
 * a completely different shape, so this normalizes every record into a
 * common { id, recordType, patientId, patientName, hospitalNo, summary,
 * date, recordedByName } shape, merges the four lists, then sorts and
 * paginates in memory — a single SQL UNION across four differently-
 * shaped tables would be far more fragile than four simple queries.
 * FIX #6: date/summary/name fields below now read from each table's
 * real columns via the toXResponse() helpers above, not the columns
 * the original (pre-fix) controller assumed existed.
 */
exports.listAllNursingRecords = asyncHandler(async (req, res) => {
  const {
    search,
    page = 1,
    limit = 20,
    orderDir = 'desc',
    recordType,
  } = req.validated;

  const ascending = orderDir === 'asc';

  let matchingPatientIds = null;
  if (search) {
    const { data: matchingPatients, error: patientSearchError } = await supabase
      .from('patients')
      .select('id')
      .or(`hospital_no.ilike.%${search}%,first_name.ilike.%${search}%,last_name.ilike.%${search}%`);
    if (patientSearchError) throw new AppError(`Failed to search nursing records: ${patientSearchError.message}`, 500);
    matchingPatientIds = (matchingPatients || []).map((p) => p.id);
    // A search term that matches no patient at all means the merged
    // result is necessarily empty — short-circuit instead of running
    // four queries that would all come back empty anyway.
    if (matchingPatientIds.length === 0) {
      return res.status(200).json({
        success: true,
        data: [],
        pagination: { page, limit, total: 0, pages: 0 },
      });
    }
  }

  const patientMap = new Map();
  async function loadPatients(ids) {
    const missing = ids.filter((id) => id && !patientMap.has(id));
    if (missing.length === 0) return;
    const { data: patients } = await supabase
      .from('patients')
      .select('id, first_name, last_name, hospital_no')
      .in('id', missing);
    for (const p of patients || []) {
      patientMap.set(p.id, {
        name: [p.first_name, p.last_name].filter(Boolean).join(' '),
        hospitalNo: p.hospital_no,
      });
    }
  }

  const wantsType = (t) => !recordType || recordType === t;
  const records = [];

  if (wantsType('assessment')) {
    let q = supabase.from('nursing_assessments').select('*');
    if (matchingPatientIds) q = q.in('patient_id', matchingPatientIds);
    const { data, error } = await q;
    if (error) throw new AppError(error.message, 500);
    const withNames = (await attachNames(data || [], ['assessed_by'])).map(toAssessmentResponse);
    await loadPatients(withNames.map((r) => r.patient_id));
    for (const r of withNames) {
      const p = patientMap.get(r.patient_id);
      records.push({
        id: r.id,
        recordType: 'assessment',
        patientId: r.patient_id,
        patientName: p?.name || null,
        hospitalNo: p?.hospitalNo || null,
        summary: `${r.assessment_type || 'Assessment'} assessment`,
        date: r.assessment_date,
        recordedByName: r.assessed_by_name || null,
      });
    }
  }

  if (wantsType('care_plan')) {
    let q = supabase.from('care_plans').select('*');
    if (matchingPatientIds) q = q.in('patient_id', matchingPatientIds);
    const { data, error } = await q;
    if (error) throw new AppError(error.message, 500);
    const withNames = (await attachNames(data || [], ['created_by'])).map(toCarePlanResponse);
    await loadPatients(withNames.map((r) => r.patient_id));
    for (const r of withNames) {
      const p = patientMap.get(r.patient_id);
      records.push({
        id: r.id,
        recordType: 'care_plan',
        patientId: r.patient_id,
        patientName: p?.name || null,
        hospitalNo: p?.hospitalNo || null,
        summary: r.diagnosis || 'Care plan',
        date: r.created_date,
        recordedByName: r.created_by_name || null,
        status: r.status,
      });
    }
  }

  if (wantsType('wound_care')) {
    let q = supabase.from('wound_care_records').select('*');
    if (matchingPatientIds) q = q.in('patient_id', matchingPatientIds);
    const { data, error } = await q;
    if (error) throw new AppError(error.message, 500);
    const withNames = (await attachNames(data || [], ['dressing_changed_by'])).map(toWoundCareResponse);
    await loadPatients(withNames.map((r) => r.patient_id));
    for (const r of withNames) {
      const p = patientMap.get(r.patient_id);
      records.push({
        id: r.id,
        recordType: 'wound_care',
        patientId: r.patient_id,
        patientName: p?.name || null,
        hospitalNo: p?.hospitalNo || null,
        summary: `${r.wound_location || 'Wound'} — ${r.wound_type || ''}`.trim(),
        date: r.assessment_date,
        recordedByName: r.assessed_by_name || null,
      });
    }
  }

  if (wantsType('mar')) {
    let q = supabase.from('medication_administration_records').select('*');
    if (matchingPatientIds) q = q.in('patient_id', matchingPatientIds);
    const { data, error } = await q;
    if (error) throw new AppError(error.message, 500);
    const withNames = (await attachNames(data || [], ['administered_by', 'witness_id'])).map(toMarResponse);
    await loadPatients(withNames.map((r) => r.patient_id));
    for (const r of withNames) {
      const p = patientMap.get(r.patient_id);
      records.push({
        id: r.id,
        recordType: 'mar',
        patientId: r.patient_id,
        patientName: p?.name || null,
        hospitalNo: p?.hospitalNo || null,
        summary: `${r.drug_name || 'Medication'}${r.dose ? ' ' + r.dose : ''}`,
        date: r.administration_time,
        recordedByName: r.administered_by_name || null,
        status: r.status,
      });
    }
  }

  records.sort((a, b) => {
    const da = a.date ? new Date(a.date).getTime() : 0;
    const db = b.date ? new Date(b.date).getTime() : 0;
    return ascending ? da - db : db - da;
  });

  const total = records.length;
  const offset = (page - 1) * limit;
  const paged = records.slice(offset, offset + limit);

  res.status(200).json({
    success: true,
    data: paged,
    pagination: {
      page,
      limit,
      total,
      pages: Math.ceil(total / limit),
    },
  });
});
