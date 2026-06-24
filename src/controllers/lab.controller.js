const { supabase } = require('../config/supabase');
const {
  NotFoundError,
  DatabaseError,
  ValidationError,
  asyncHandler,
} = require('../utils/errors');

/**
 * Lab Orders & Results Controller
 */

/**
 * Create a new lab order
 * POST /api/lab/orders
 */
const createLabOrder = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const {
    patientId,
    encounterId,
    panelId,
    testName,
    clinicalIndication,
    priority,
    sampleType,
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

  // Create lab order
  const { data: order, error } = await supabase
    .from('lab_orders')
    .insert([
      {
        patient_id: patientId,
        encounter_id: encounterId || null,
        panel_id: panelId || null,
        test_name: testName,
        clinical_indication: clinicalIndication || null,
        priority: priority || 'routine',
        sample_type: sampleType || null,
        status: 'ordered',
        ordered_by: userId,
      },
    ])
    .select()
    .single();

  if (error) {
    throw new DatabaseError(`Failed to create lab order: ${error.message}`);
  }

  // Log audit
  await supabase.from('audit_logs').insert({
    user_id: userId,
    action: 'INSERT',
    table_name: 'lab_orders',
    record_id: order.id,
    new_data: order,
    ip_address: req.auditContext?.ip,
  });

  res.status(201).json({
    success: true,
    message: 'Lab order created successfully',
    data: {
      orderId: order.id,
      patientId: order.patient_id,
      testName: order.test_name,
      priority: order.priority,
      status: order.status,
      createdAt: order.created_at,
    },
  });
});

/**
 * Get lab order by ID
 * GET /api/lab/orders/:id
 */
const getLabOrder = asyncHandler(async (req, res) => {
  const { id } = req.params;

  const { data: order, error } = await supabase
    .from('lab_orders')
    .select('*, ordered_by:profiles!lab_orders_ordered_by_fkey (id, full_name)')
    .eq('id', id)
    .single();

  if (error || !order) {
    throw new NotFoundError('Lab order not found');
  }

  res.status(200).json({
    success: true,
    data: order,
  });
});

/**
 * Get all lab orders for a patient
 * GET /api/lab/orders/patient/:patientId
 */
const getPatientLabOrders = asyncHandler(async (req, res) => {
  const { patientId } = req.params;
  const { page = 1, limit = 20 } = req.validated;

  const offset = (page - 1) * limit;

  const { data: orders, error, count } = await supabase
    .from('lab_orders')
    .select('*', { count: 'exact' })
    .eq('patient_id', patientId)
    .order('created_at', { ascending: false })
    .range(offset, offset + limit - 1);

  if (error) {
    throw new DatabaseError(`Failed to fetch lab orders: ${error.message}`);
  }

  res.status(200).json({
    success: true,
    data: orders,
    pagination: {
      currentPage: page,
      limit,
      total: count,
      totalPages: Math.ceil(count / limit),
    },
  });
});

/**
 * Update lab order status
 * PUT /api/lab/orders/:id
 */
const updateLabOrder = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const userId = req.user?.userId;
  const { status } = req.validated;

  if (!status) {
    throw new ValidationError('Status is required');
  }

  const validStatuses = ['ordered', 'specimen_collected', 'processing', 'resulted', 'verified', 'reported', 'cancelled'];
  if (!validStatuses.includes(status)) {
    throw new ValidationError(`Invalid status. Allowed: ${validStatuses.join(', ')}`);
  }

  const { data: oldOrder } = await supabase
    .from('lab_orders')
    .select('*')
    .eq('id', id)
    .single();

  const updateData = { status };

  if (status === 'specimen_collected') {
    updateData.specimen_collected_at = new Date().toISOString();
  } else if (status === 'resulted') {
    updateData.specimen_received_at = new Date().toISOString();
  }

  const { data: order, error } = await supabase
    .from('lab_orders')
    .update(updateData)
    .eq('id', id)
    .select()
    .single();

  if (error) {
    throw new DatabaseError(`Failed to update lab order: ${error.message}`);
  }

  // Log audit
  await supabase.from('audit_logs').insert({
    user_id: userId,
    action: 'UPDATE',
    table_name: 'lab_orders',
    record_id: id,
    old_data: oldOrder,
    new_data: order,
    ip_address: req.auditContext?.ip,
  });

  res.status(200).json({
    success: true,
    message: 'Lab order updated successfully',
    data: order,
  });
});

/**
 * Create lab result
 * POST /api/lab/results
 */
const createLabResult = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const {
    orderId,
    patientId,
    testName,
    resultValue,
    resultNumeric,
    unit,
    referenceRange,
    interpretation,
    isAbnormal,
    isCritical,
  } = req.validated;

  // Verify order exists
  const { data: order } = await supabase
    .from('lab_orders')
    .select('id')
    .eq('id', orderId)
    .single();

  if (!order) {
    throw new NotFoundError('Lab order not found');
  }

  // Create result
  const { data: result, error } = await supabase
    .from('lab_results')
    .insert([
      {
        order_id: orderId,
        patient_id: patientId,
        test_name: testName,
        result_value: resultValue || null,
        result_numeric: resultNumeric || null,
        unit: unit || null,
        reference_range: referenceRange || null,
        interpretation: interpretation || null,
        is_abnormal: isAbnormal || false,
        is_critical: isCritical || false,
        result_status: 'preliminary',
        resulted_by: userId,
      },
    ])
    .select()
    .single();

  if (error) {
    throw new DatabaseError(`Failed to create lab result: ${error.message}`);
  }

  // If critical, create alert
  if (isCritical) {
    await supabase.from('alerts').insert({
      patient_id: patientId,
      alert_type: 'critical_lab',
      severity: 'critical',
      title: `CRITICAL LAB RESULT: ${testName}`,
      message: `Critical result: ${resultValue} ${unit || ''}`,
      linked_record_id: result.id,
      linked_record_type: 'lab_result',
      triggered_by: userId,
    });
  }

  // Log audit
  await supabase.from('audit_logs').insert({
    user_id: userId,
    action: 'INSERT',
    table_name: 'lab_results',
    record_id: result.id,
    new_data: result,
    ip_address: req.auditContext?.ip,
  });

  res.status(201).json({
    success: true,
    message: 'Lab result created successfully',
    data: {
      resultId: result.id,
      orderId: result.order_id,
      testName: result.test_name,
      resultValue: result.result_value,
      isCritical: result.is_critical,
      status: result.result_status,
    },
  });
});

/**
 * Get lab result by ID
 * GET /api/lab/results/:id
 */
const getLabResult = asyncHandler(async (req, res) => {
  const { id } = req.params;

  const { data: result, error } = await supabase
    .from('lab_results')
    .select('*, resulted_by:profiles!lab_results_resulted_by_fkey (id, full_name)')
    .eq('id', id)
    .single();

  if (error || !result) {
    throw new NotFoundError('Lab result not found');
  }

  res.status(200).json({
    success: true,
    data: result,
  });
});

/**
 * Get results for a specific order
 * GET /api/lab/results/order/:orderId
 */
const getOrderResults = asyncHandler(async (req, res) => {
  const { orderId } = req.params;

  const { data: results, error } = await supabase
    .from('lab_results')
    .select('*')
    .eq('order_id', orderId)
    .order('created_at', { ascending: false });

  if (error) {
    throw new DatabaseError(`Failed to fetch results: ${error.message}`);
  }

  res.status(200).json({
    success: true,
    data: results,
  });
});

/**
 * Get all lab results for a patient
 * GET /api/lab/results/patient/:patientId
 */
const getPatientLabResults = asyncHandler(async (req, res) => {
  const { patientId } = req.params;
  const { page = 1, limit = 20 } = req.validated;

  const offset = (page - 1) * limit;

  const { data: results, error, count } = await supabase
    .from('lab_results')
    .select('*', { count: 'exact' })
    .eq('patient_id', patientId)
    .order('created_at', { ascending: false })
    .range(offset, offset + limit - 1);

  if (error) {
    throw new DatabaseError(`Failed to fetch lab results: ${error.message}`);
  }

  res.status(200).json({
    success: true,
    data: results,
    pagination: {
      currentPage: page,
      limit,
      total: count,
      totalPages: Math.ceil(count / limit),
    },
  });
});

/**
 * Verify lab result
 * POST /api/lab/results/:id/verify
 */
const verifyLabResult = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const userId = req.user?.userId;

  const { data: oldResult } = await supabase
    .from('lab_results')
    .select('*')
    .eq('id', id)
    .single();

  const { data: result, error } = await supabase
    .from('lab_results')
    .update({
      result_status: 'verified',
      verified_by: userId,
      verified_at: new Date().toISOString(),
    })
    .eq('id', id)
    .select()
    .single();

  if (error) {
    throw new DatabaseError(`Failed to verify result: ${error.message}`);
  }

  // Log audit
  await supabase.from('audit_logs').insert({
    user_id: userId,
    action: 'UPDATE',
    table_name: 'lab_results',
    record_id: id,
    old_data: oldResult,
    new_data: result,
    ip_address: req.auditContext?.ip,
  });

  res.status(200).json({
    success: true,
    message: 'Lab result verified successfully',
    data: result,
  });
});

module.exports = {
  createLabOrder,
  getLabOrder,
  getPatientLabOrders,
  updateLabOrder,
  createLabResult,
  getLabResult,
  getOrderResults,
  getPatientLabResults,
  verifyLabResult,
};
