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
  } = req.validated;

  // Verify patient exists
  const { data: patient } = await supabase
    .from('patients')
    .select('id, hospital_no')
    .eq('id', patientId)
    .single();

  if (!patient) {
    throw new NotFoundError('Patient not found');
  }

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

  // Audit log
  await supabase.from('audit_logs').insert([
    {
      user_id: userId,
      action: 'CREATE',
      table_name: 'imaging_requests',
      record_id: request.id,
      changes: { request_id: request.id, modality: modalityType },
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

  const { data: request, error } = await supabase
    .from('imaging_requests')
    .select(`
      *,
      profiles:requesting_clinician_id(full_name, employee_no)
    `)
    .eq('id', id)
    .single();

  if (error || !request) {
    throw new NotFoundError('Imaging request not found');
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

  const { data: requests, error, count } = await supabase
    .from('imaging_requests')
    .select(
      `
      id, modality_type, body_part, priority, status, created_at,
      profiles:requesting_clinician_id(full_name)
    `,
      { count: 'exact' }
    )
    .eq('patient_id', patientId)
    .order('created_at', { ascending: false })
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
 * Update imaging request
 * PUT /api/imaging/requests/:id
 */
const updateImagingRequest = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const { id } = req.params;
  const { priority, clinicalIndication, contrastRequired, contrastAllergy } = req.validated;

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
    throw new NotFoundError('Imaging request not found');
  }

  // Audit log
  await supabase.from('audit_logs').insert([
    {
      user_id: userId,
      action: 'UPDATE',
      table_name: 'imaging_requests',
      record_id: id,
      changes: { priority, clinical_indication: clinicalIndication },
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
    throw new NotFoundError('Imaging request not found');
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

  // Update request status
  await supabase
    .from('imaging_requests')
    .update({ status: 'completed' })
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

  const { data: result, error } = await supabase
    .from('imaging_results')
    .select(`
      *,
      imaging_requests(modality_type, body_part, priority),
      profiles:reported_by_id(full_name, employee_no)
    `)
    .eq('id', id)
    .single();

  if (error || !result) {
    throw new NotFoundError('Imaging result not found');
  }

  res.json({
    success: true,
    data: result,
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
    throw new NotFoundError('Imaging result not found');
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
  updateImagingRequest,
  createImagingResult,
  getImagingResult,
  signImagingReport,
};
