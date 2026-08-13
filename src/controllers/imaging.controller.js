const { supabase } = require('../config/supabase');
const {
  NotFoundError,
  DatabaseError,
  ValidationError,
  asyncHandler,
} = require('../utils/errors');

/**
 * Imaging/Radiology Controller
 */

// ADDED (imaging safety build-out): real server-side clinical safety
// gate, not just a client-side warning. Ionizing-radiation modalities
// combined with a documented pregnancy, or contrast ordered against a
// documented contrast allergy, are both genuine patient-safety hazards
// (brief 8.2.1 explicitly calls for both as required warnings; 9.2's
// Patient Safety Framework calls for mandatory fields / escalation on
// high-risk clinical activities generally). This computes the risk list
// for a given request; callers decide whether to hard-block or allow an
// acknowledged override.
const IONIZING_MODALITIES = ['xray', 'ct', 'fluoroscopy', 'nuclear'];

function computeImagingSafetyRisks({ modalityType, isPregnant, contrastRequired, contrastAllergy }) {
  const risks = [];
  if (isPregnant && IONIZING_MODALITIES.includes(modalityType)) {
    risks.push({
      type: 'PREGNANCY_IONIZING_RADIATION',
      message: `Patient is pregnant and ${modalityType.toUpperCase()} uses ionizing radiation. Confirm this study is clinically necessary and consider a non-ionizing alternative (ultrasound/MRI) or shielding protocol.`,
    });
  }
  if (contrastRequired && contrastAllergy) {
    risks.push({
      type: 'CONTRAST_ALLERGY_CONFLICT',
      message: 'Contrast is required but the patient has a documented contrast allergy. Confirm a pre-medication protocol or non-contrast alternative before proceeding.',
    });
  }
  return risks;
}

/**
 * Enforces the safety gate for a create/update payload. Throws a 409
 * (ConflictException client-side) with details.requiresAcknowledgment
 * when there are unacknowledged risks; returns the risk list (possibly
 * empty) otherwise so the caller can log an override alert.
 */
function enforceImagingSafetyGate({ modalityType, isPregnant, contrastRequired, contrastAllergy, acknowledgeRisk }) {
  const risks = computeImagingSafetyRisks({ modalityType, isPregnant, contrastRequired, contrastAllergy });
  if (risks.length > 0 && !acknowledgeRisk) {
    const err = new ValidationError(
      'This imaging request has safety concerns that must be acknowledged before it can be submitted.',
      { requiresAcknowledgment: true, risks }
    );
    err.statusCode = 409;
    err.errorCode = 'IMAGING_SAFETY_ACKNOWLEDGMENT_REQUIRED';
    throw err;
  }
  return risks;
}

/**
 * Create imaging request
 * POST /api/imaging/requests
 */
const createImagingRequest = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const {
    patientId,
    encounterId,
    modalityType,
    bodyPart,
    clinicalIndication,
    priority,
    isPregnant,
    contrastRequired,
    contrastAllergy,
    acknowledgeRisk,
    riskAcknowledgmentReason,
  } = req.validated;

  // Verify patient exists
  const { data: patient } = await supabase
    .from('patients')
    .select('id, hospital_no')
    .eq('id', patientId)
    .single();

  if (!patient) {
    throw new NotFoundError('Patient');
  }

  // ADDED (imaging safety build-out): throws 409 if there are unacknowledged
  // safety risks; otherwise returns the (possibly empty) risk list.
  const risks = enforceImagingSafetyGate({
    modalityType, isPregnant, contrastRequired, contrastAllergy, acknowledgeRisk,
  });

  // Create imaging request
  const { data: request, error } = await supabase
    .from('imaging_requests')
    .insert([
      {
        patient_id: patientId,
        encounter_id: encounterId || null,
        modality: modalityType,
        body_part: bodyPart,
        clinical_indication: clinicalIndication || null,
        priority: priority || 'routine',
        is_pregnant: isPregnant || false,
        contrast_required: contrastRequired || false,
        contrast_allergy: contrastAllergy || false,
        requested_by: userId,
        requested_at: new Date().toISOString(),
        status: 'requested',
      },
    ])
    .select()
    .single();

  if (error) throw new DatabaseError(error.message);

  // ADDED (imaging safety build-out): if the clinician overrode a safety
  // risk, that override itself needs to be visible to governance/patient
  // safety review (brief 9.1/9.2) — not just silently allowed through.
  if (risks.length > 0) {
    await supabase.from('critical_alerts').insert(
      risks.map((risk) => ({
        alert_type: `IMAGING_SAFETY_OVERRIDE_${risk.type}`,
        patient_id: patientId,
        message: `Safety risk acknowledged and overridden by requesting clinician for imaging request ${request.id}: ${risk.message}${riskAcknowledgmentReason ? ` | Reason given: ${riskAcknowledgmentReason}` : ''}`,
        alert_status: 'pending',
      }))
    );
  }

  // Audit log
  await supabase.from('audit_logs').insert([
    {
      user_id: userId,
      action: 'CREATE',
      table_name: 'imaging_requests',
      record_id: request.id,
      changes: {
        request_id: request.id,
        modality: modalityType,
        ...(risks.length > 0 && { safety_risks_acknowledged: risks.map((r) => r.type), risk_acknowledgment_reason: riskAcknowledgmentReason || null }),
      },
      ip_address: req.ip,
    },
  ]);

  res.status(201).json({
    success: true,
    message: 'Imaging request created successfully',
    data: {
      requestId: request.id,
      patientId: request.patient_id,
      modalityType: request.modality,
      bodyPart: request.body_part,
      priority: request.priority,
      status: request.status,
      requestedAt: request.requested_at,
    },
  });
});

/**
 * Get imaging request details
 * GET /api/imaging/requests/:id
 */
const getImagingRequest = asyncHandler(async (req, res) => {
  const { id } = req.params;

  // FIX (imaging screen build-out): this joined on `requesting_clinician_id`,
  // a column that doesn't exist anywhere — createImagingRequest inserts
  // into `requested_by`. Postgrest rejects unknown embed columns, so this
  // endpoint threw on every single call.
  const { data: request, error } = await supabase
    .from('imaging_requests')
    .select(`
      *,
      profiles:requested_by(full_name, employee_no)
    `)
    .eq('id', id)
    .single();

  if (error || !request) {
    throw new NotFoundError('Imaging request');
  }

  res.json({
    success: true,
    data: request,
  });
});

/**
 * Get patient's imaging requests
 * GET /api/imaging/requests/patient/:patientId
 */
const getPatientImagingRequests = asyncHandler(async (req, res) => {
  const { patientId } = req.params;
  const { page = 1, limit = 20 } = req.query;
  const offset = (page - 1) * limit;

  // FIX (imaging screen build-out): same class of bug as
  // getImagingRequest above — selected modality_type/created_at/
  // requesting_clinician_id, none of which createImagingRequest actually
  // writes (it writes modality/requested_at/requested_by). Postgrest
  // rejects unknown columns in a select list, so this endpoint — a
  // patient's imaging history — was broken on every call too.
  const { data: requests, error, count } = await supabase
    .from('imaging_requests')
    .select(
      `
      id, modality, body_part, priority, status, requested_at,
      profiles:requested_by(full_name)
    `,
      { count: 'exact' }
    )
    .eq('patient_id', patientId)
    .order('requested_at', { ascending: false })
    .range(offset, offset + limit - 1);

  if (error) throw new DatabaseError(error.message);

  res.json({
    success: true,
    data: requests,
    pagination: {
      page: parseInt(page),
      limit: parseInt(limit),
      total: count,
      pages: Math.ceil(count / limit),
    },
  });
});

/**
 * List/search imaging requests across every patient (paginated,
 * filterable, sortable). ADDED so the Imaging screen's main table
 * doesn't require picking a patient first — same shape as
 * listVitals/listPrescriptions.
 * GET /api/imaging/requests
 */
const listImagingRequests = asyncHandler(async (req, res) => {
  const {
    search,
    page = 1,
    limit = 20,
    orderBy = 'requested_at',
    orderDir = 'desc',
    status,
    priority,
    modality,
  } = req.validated;

  const offset = (page - 1) * limit;
  const ascending = orderDir === 'asc';

  let matchingPatientIds = null;
  if (search) {
    const { data: matchingPatients, error: patientSearchError } = await supabase
      .from('patients')
      .select('id')
      .or(
        `hospital_no.ilike.%${search}%,first_name.ilike.%${search}%,last_name.ilike.%${search}%`
      );
    if (patientSearchError) throw new DatabaseError(`Failed to search imaging requests: ${patientSearchError.message}`);
    matchingPatientIds = (matchingPatients || []).map((p) => p.id);
  }

  let query = supabase
    .from('imaging_requests')
    .select(
      `
      id, patient_id, modality, body_part, priority, status, requested_at,
      profiles:requested_by(full_name),
      patient:patients (id, first_name, last_name, hospital_no)
    `,
      { count: 'exact' }
    );

  if (search) {
    if (matchingPatientIds && matchingPatientIds.length > 0) {
      query = query.or(`body_part.ilike.%${search}%,patient_id.in.(${matchingPatientIds.join(',')})`);
    } else {
      query = query.ilike('body_part', `%${search}%`);
    }
  }

  if (status) query = query.eq('status', status);
  if (priority) query = query.eq('priority', priority);
  if (modality) query = query.eq('modality', modality);

  if (orderBy === 'patient_name') {
    query = query.order('last_name', { foreignTable: 'patients', ascending });
  } else {
    query = query.order(orderBy, { ascending });
  }

  query = query.range(offset, offset + limit - 1);

  const { data: requests, error, count } = await query;
  if (error) throw new DatabaseError(`Failed to fetch imaging requests: ${error.message}`);

  res.status(200).json({
    success: true,
    data: requests,
    pagination: {
      page,
      limit,
      total: count || 0,
      pages: Math.ceil((count || 0) / limit),
    },
  });
});

/**
 * Update imaging request
 * PUT /api/imaging/requests/:id
 */
const updateImagingRequest = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const { id } = req.params;
  const { priority, clinicalIndication, contrastRequired, contrastAllergy, acknowledgeRisk, riskAcknowledgmentReason } = req.validated;

  // ADDED (imaging safety build-out): contrast fields are editable here
  // too, so the same safety gate applies — fetch the existing
  // modality/pregnancy status (not editable via this endpoint) to
  // evaluate against, merged with whatever contrast fields this update
  // is actually changing.
  const { data: existingRequest } = await supabase
    .from('imaging_requests')
    .select('modality, is_pregnant, contrast_required, contrast_allergy')
    .eq('id', id)
    .single();

  if (!existingRequest) {
    throw new NotFoundError('Imaging request');
  }

  const risks = enforceImagingSafetyGate({
    modalityType: existingRequest.modality,
    isPregnant: existingRequest.is_pregnant,
    contrastRequired: contrastRequired !== undefined ? contrastRequired : existingRequest.contrast_required,
    contrastAllergy: contrastAllergy !== undefined ? contrastAllergy : existingRequest.contrast_allergy,
    acknowledgeRisk,
  });

  const { data: request, error } = await supabase
    .from('imaging_requests')
    .update({
      priority: priority || undefined,
      clinical_indication: clinicalIndication || undefined,
      contrast_required: contrastRequired !== undefined ? contrastRequired : undefined,
      contrast_allergy: contrastAllergy !== undefined ? contrastAllergy : undefined,
    })
    .eq('id', id)
    .select()
    .single();

  if (error || !request) {
    throw new NotFoundError('Imaging request');
  }

  if (risks.length > 0) {
    await supabase.from('critical_alerts').insert(
      risks.map((risk) => ({
        alert_type: `IMAGING_SAFETY_OVERRIDE_${risk.type}`,
        patient_id: request.patient_id,
        message: `Safety risk acknowledged and overridden while updating imaging request ${id}: ${risk.message}${riskAcknowledgmentReason ? ` | Reason given: ${riskAcknowledgmentReason}` : ''}`,
        alert_status: 'pending',
      }))
    );
  }

  // Audit log
  await supabase.from('audit_logs').insert([
    {
      user_id: userId,
      action: 'UPDATE',
      table_name: 'imaging_requests',
      record_id: id,
      changes: {
        priority,
        clinical_indication: clinicalIndication,
        ...(risks.length > 0 && { safety_risks_acknowledged: risks.map((r) => r.type), risk_acknowledgment_reason: riskAcknowledgmentReason || null }),
      },
      ip_address: req.ip,
    },
  ]);

  res.json({
    success: true,
    message: 'Imaging request updated successfully',
    data: request,
  });
});

/**
 * Create imaging result/report
 * POST /api/imaging/results
 */
const createImagingResult = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const {
    requestId,
    patientId,
    findings,
    impressions,
    recommendations,
    isAbnormal,
    isCritical,
  } = req.validated;

  // Verify request exists
  const { data: request } = await supabase
    .from('imaging_requests')
    .select('id, status')
    .eq('id', requestId)
    .single();

  if (!request) {
    throw new NotFoundError('Imaging request');
  }

  // Create result
  const { data: result, error } = await supabase
    .from('imaging_results')
    .insert([
      {
        request_id: requestId,
        patient_id: patientId,
        findings: findings || null,
        impressions: impressions || null,
        recommendations: recommendations || null,
        is_abnormal: isAbnormal || false,
        is_critical: isCritical || false,
        reported_by_id: userId,
        status: 'reported',
      },
    ])
    .select()
    .single();

  if (error) throw new DatabaseError(error.message);

  // FIX (imaging_status enum mismatch): 'completed' is not a member of the
  // imaging_status enum (requested/scheduled/in_progress/images_acquired/
  // reported/verified/cancelled — confirmed against the live schema). This
  // update was throwing "invalid input value for enum imaging_status" on
  // every single report submission. 'reported' is the correct status once
  // a report has been created.
  await supabase
    .from('imaging_requests')
    .update({ status: 'reported' })
    .eq('id', requestId);

  // Alert if critical
  if (isCritical) {
    await supabase.from('critical_alerts').insert([
      {
        alert_type: 'CRITICAL_IMAGING',
        patient_id: patientId,
        message: `Critical imaging finding: ${impressions}`,
        alert_status: 'pending',
      },
    ]);
  }

  // Audit log
  await supabase.from('audit_logs').insert([
    {
      user_id: userId,
      action: 'CREATE',
      table_name: 'imaging_results',
      record_id: result.id,
      changes: { request_id: requestId, is_critical: isCritical },
      ip_address: req.ip,
    },
  ]);

  res.status(201).json({
    success: true,
    message: 'Imaging result created successfully',
    data: {
      resultId: result.id,
      requestId: result.request_id,
      patientId: result.patient_id,
      findings: result.findings,
      impressions: result.impressions,
      isAbnormal: result.is_abnormal,
      isCritical: result.is_critical,
      status: result.status,
      reportedAt: result.created_at,
    },
  });
});

/**
 * Get imaging result details
 * GET /api/imaging/results/:id
 */
const getImagingResult = asyncHandler(async (req, res) => {
  const { id } = req.params;

  // FIX (imaging screen build-out): same modality_type/modality mismatch
  // bug as the two functions above, this time inside the embedded
  // imaging_requests(...) join.
  const { data: result, error } = await supabase
    .from('imaging_results')
    .select(`
      *,
      imaging_requests(modality, body_part, priority),
      profiles:reported_by_id(full_name, employee_no)
    `)
    .eq('id', id)
    .single();

  if (error || !result) {
    throw new NotFoundError('Imaging result');
  }

  res.json({
    success: true,
    data: result,
  });
});

/**
 * Get imaging result by request ID
 * GET /api/imaging/results/request/:requestId
 * ADDED (imaging screen build-out): there was no way to look up whether
 * a given request has a result, or fetch it, without already knowing the
 * result's own id — which nothing exposes. getPatientImagingRequests only
 * returns the request's status ('completed' once a result exists), with
 * no link to the actual result content. A viewer clicking into a
 * completed request had no way to actually see the report.
 */
const getImagingResultByRequest = asyncHandler(async (req, res) => {
  const { requestId } = req.params;

  const { data: result, error } = await supabase
    .from('imaging_results')
    .select(`
      *,
      profiles:reported_by_id(full_name, employee_no)
    `)
    .eq('request_id', requestId)
    .order('created_at', { ascending: false })
    .limit(1)
    .maybeSingle();

  if (error) {
    throw new DatabaseError(error.message);
  }

  res.json({
    success: true,
    data: result || null,
  });
});

/**
 * Sign/approve imaging report
 * POST /api/imaging/results/:id/sign
 */
const signImagingReport = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const { id } = req.params;

  const { data: result, error } = await supabase
    .from('imaging_results')
    .update({
      signed_by_id: userId,
      signed_at: new Date().toISOString(),
      status: 'signed',
    })
    .eq('id', id)
    .select()
    .single();

  if (error || !result) {
    throw new NotFoundError('Imaging result');
  }

  // Audit log
  await supabase.from('audit_logs').insert([
    {
      user_id: userId,
      action: 'SIGN',
      table_name: 'imaging_results',
      record_id: id,
      changes: { signed_at: result.signed_at, status: 'signed' },
      ip_address: req.ip,
    },
  ]);

  res.json({
    success: true,
    message: 'Imaging report signed successfully',
    data: {
      resultId: result.id,
      status: result.status,
      signedAt: result.signed_at,
    },
  });
});

module.exports = {
  createImagingRequest,
  getImagingRequest,
  getPatientImagingRequests,
  listImagingRequests,
  updateImagingRequest,
  createImagingResult,
  getImagingResult,
  getImagingResultByRequest,
  signImagingReport,
};
