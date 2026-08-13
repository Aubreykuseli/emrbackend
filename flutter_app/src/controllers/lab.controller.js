const { supabase } = require('../config/supabase');
const {
  NotFoundError,
  DatabaseError,
  ValidationError,
  asyncHandler,
} = require('../utils/errors');
const { notifyUser } = require('../services/notifications.service');

/**
 * Lab Orders & Results Controller
 */

/**
 * List/search all lab orders (paginated, filterable, sortable)
 * GET /api/lab/orders
 *
 * ADDED: no list-all endpoint existed — only get-by-id and per-patient
 * lookups. The Flutter Laboratory screen's main list calls this path
 * directly, same gap listEncounters/listVitals filled before it.
 */
const listLabOrders = asyncHandler(async (req, res) => {
  const {
    search,
    page = 1,
    limit = 20,
    orderBy = 'created_at',
    orderDir = 'desc',
    patientId,
    status,
    priority,
  } = req.validated;

  const offset = (page - 1) * limit;
  const ascending = orderDir === 'asc';

  let matchingPatientIds = null;
  if (search) {
    const { data: matchingPatients, error: patientSearchError } = await supabase
      .from('patients')
      .select('id')
      .or(
        `hospital_no.ilike.%${search}%,first_name.ilike.%${search}%,last_name.ilike.%${search}%,national_id.ilike.%${search}%`
      );

    if (patientSearchError) {
      throw new DatabaseError(`Failed to search lab orders: ${patientSearchError.message}`);
    }
    matchingPatientIds = (matchingPatients || []).map((p) => p.id);
  }

  let query = supabase
    .from('lab_orders')
    .select(
      `
      *,
      patients!lab_orders_patient_id_fkey (id, hospital_no, first_name, last_name),
      orderer:profiles!lab_orders_ordered_by_fkey (id, full_name)
      `,
      { count: 'exact' }
    );

  if (search) {
    const orFilters = [`test_name.ilike.%${search}%`];
    if (matchingPatientIds && matchingPatientIds.length > 0) {
      orFilters.push(`patient_id.in.(${matchingPatientIds.join(',')})`);
    }
    query = query.or(orFilters.join(','));
  }

  if (patientId) query = query.eq('patient_id', patientId);
  if (status) query = query.eq('status', status);
  if (priority) query = query.eq('priority', priority);

  if (orderBy === 'patient_name') {
    query = query.order('last_name', { foreignTable: 'patients', ascending });
  } else {
    query = query.order(orderBy, { ascending });
  }

  query = query.range(offset, offset + limit - 1);

  const { data: orders, error, count } = await query;

  if (error) {
    throw new DatabaseError(`Failed to fetch lab orders: ${error.message}`);
  }

  res.status(200).json({
    success: true,
    data: orders,
    pagination: {
      page,
      limit,
      total: count || 0,
      pages: Math.ceil((count || 0) / limit),
    },
  });
});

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
    throw new NotFoundError('Patient');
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
    throw new NotFoundError('Lab order');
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
  // ADDED (notifications build-out): also grab ordered_by so a critical
  // result can notify the doctor who actually ordered the test, not just
  // log a generic alerts row.
  const { data: order } = await supabase
    .from('lab_orders')
    .select('id, ordered_by')
    .eq('id', orderId)
    .single();

  if (!order) {
    throw new NotFoundError('Lab order');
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

    // ADDED (notifications build-out): notify the ordering clinician
    // directly (they're the one who needs to act), falling back to no-op
    // if the order somehow has no ordered_by on file.
    if (order.ordered_by) {
      await notifyUser({
        recipientId: order.ordered_by,
        type: 'critical_lab_result',
        severity: 'critical',
        title: `Critical lab result: ${testName}`,
        message: `${resultValue || ''} ${unit || ''}`.trim() || 'Critical result flagged — review immediately.',
        link: 'lab_result_detail',
        relatedId: result.id,
        relatedType: 'lab_result',
        triggeredBy: userId,
      });
    }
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
 * List/search all lab results (paginated, filterable, sortable)
 * GET /api/lab/results
 *
 * ADDED: results were previously only ever viewable nested under their
 * order (via GET /orders/:id or GET /results/order/:orderId) — there was
 * no way to see results across all orders/patients at once (e.g. "all
 * critical results today"). Same shape as listLabOrders/listEncounters:
 * search by patient/test name, filter by status/abnormal/critical,
 * sortable, paginated.
 */
const listLabResults = asyncHandler(async (req, res) => {
  const {
    search,
    page = 1,
    limit = 20,
    orderBy = 'created_at',
    orderDir = 'desc',
    patientId,
    orderId,
    resultStatus,
    isAbnormal,
    isCritical,
  } = req.validated;

  const offset = (page - 1) * limit;
  const ascending = orderDir === 'asc';

  let matchingPatientIds = null;
  if (search) {
    const { data: matchingPatients, error: patientSearchError } = await supabase
      .from('patients')
      .select('id')
      .or(
        `hospital_no.ilike.%${search}%,first_name.ilike.%${search}%,last_name.ilike.%${search}%,national_id.ilike.%${search}%`
      );

    if (patientSearchError) {
      throw new DatabaseError(`Failed to search lab results: ${patientSearchError.message}`);
    }
    matchingPatientIds = (matchingPatients || []).map((p) => p.id);
  }

  let query = supabase
    .from('lab_results')
    .select(
      `
      *,
      patients!lab_results_patient_id_fkey (id, hospital_no, first_name, last_name),
      resulter:profiles!lab_results_resulted_by_fkey (id, full_name)
      `,
      { count: 'exact' }
    );

  if (search) {
    const orFilters = [`test_name.ilike.%${search}%`];
    if (matchingPatientIds && matchingPatientIds.length > 0) {
      orFilters.push(`patient_id.in.(${matchingPatientIds.join(',')})`);
    }
    query = query.or(orFilters.join(','));
  }

  if (patientId) query = query.eq('patient_id', patientId);
  if (orderId) query = query.eq('order_id', orderId);
  if (resultStatus) query = query.eq('result_status', resultStatus);
  if (isAbnormal !== undefined) query = query.eq('is_abnormal', isAbnormal);
  if (isCritical !== undefined) query = query.eq('is_critical', isCritical);

  if (orderBy === 'patient_name') {
    query = query.order('last_name', { foreignTable: 'patients', ascending });
  } else {
    query = query.order(orderBy, { ascending });
  }

  query = query.range(offset, offset + limit - 1);

  const { data: results, error, count } = await query;

  if (error) {
    throw new DatabaseError(`Failed to fetch lab results: ${error.message}`);
  }

  res.status(200).json({
    success: true,
    data: results,
    pagination: {
      page,
      limit,
      total: count || 0,
      pages: Math.ceil((count || 0) / limit),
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
    throw new NotFoundError('Lab result');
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

/**
 * GET /api/lab/orders/changes
 * Delta pull for the offline sync engine — same pattern as
 * getVitalsChanges. Requires
 * migrations/2026080203_lab_orders_offline_sync.sql to have been run
 * first. lab_results are not covered — see that migration's scope note.
 */
const getLabOrderChanges = asyncHandler(async (req, res) => {
  const { since, cursor, limit } = req.validated;

  let query = supabase
    .from('lab_orders')
    .select(`
      *,
      patients!lab_orders_patient_id_fkey (first_name, last_name, hospital_no),
      orderer:profiles!lab_orders_ordered_by_fkey (full_name)
    `)
    .order('updated_at', { ascending: true })
    .order('id', { ascending: true })
    .limit(limit);

  if (since) query = query.gte('updated_at', since);
  if (cursor) query = query.gt('id', cursor);

  const { data: orders, error } = await query;
  if (error) throw new DatabaseError(`Failed to fetch lab order changes: ${error.message}`);

  const hasMore = orders.length === limit;
  const last = orders[orders.length - 1];

  res.status(200).json({
    success: true,
    data: orders.map((o) => ({
      ...o,
      patient_first_name: o.patients?.first_name ?? null,
      patient_last_name: o.patients?.last_name ?? null,
      patient_hospital_no: o.patients?.hospital_no ?? null,
      ordered_by_name: o.orderer?.full_name ?? null,
      patients: undefined,
      orderer: undefined,
    })),
    pagination: {
      hasMore,
      nextCursor: hasMore ? last?.id ?? null : null,
      lastUpdatedAt: last?.updated_at ?? since ?? null,
    },
  });
});

module.exports = {
  listLabOrders,
  createLabOrder,
  getLabOrder,
  getPatientLabOrders,
  updateLabOrder,
  getLabOrderChanges,
  createLabResult,
  listLabResults,
  getLabResult,
  getOrderResults,
  getPatientLabResults,
  verifyLabResult,
};
