const { supabase } = require('../config/supabase');
const {
  NotFoundError,
  DatabaseError,
  ValidationError,
  asyncHandler,
} = require('../utils/errors');

/**
 * Billing & Invoicing Controller
 */

/**
 * Create invoice
 * POST /api/billing/invoices
 */
const createInvoice = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const {
    patientId,
    encounterId,
    invoiceItems,
    totalAmount,
    invoiceNotes,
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

  // Create invoice
  const { data: invoice, error } = await supabase
    .from('invoices')
    .insert([
      {
        patient_id: patientId,
        encounter_id: encounterId || null,
        total_amount: totalAmount,
        invoice_notes: invoiceNotes || null,
        created_by_id: userId,
        status: 'pending',
      },
    ])
    .select()
    .single();

  if (error) throw new DatabaseError(error.message);

  // Add invoice items
  if (invoiceItems && invoiceItems.length > 0) {
    const items = invoiceItems.map(item => ({
      invoice_id: invoice.id,
      description: item.description,
      quantity: item.quantity || 1,
      unit_price: item.unitPrice,
      amount: (item.quantity || 1) * item.unitPrice,
    }));

    const { error: itemError } = await supabase
      .from('invoice_items')
      .insert(items);

    if (itemError) throw new DatabaseError(itemError.message);
  }

  // Audit log
  await supabase.from('audit_logs').insert([
    {
      user_id: userId,
      action: 'CREATE',
      table_name: 'invoices',
      record_id: invoice.id,
      changes: { patient_id: patientId, total_amount: totalAmount },
      ip_address: req.ip,
    },
  ]);

  res.status(201).json({
    success: true,
    message: 'Invoice created successfully',
    data: {
      invoiceId: invoice.id,
      patientId: invoice.patient_id,
      totalAmount: invoice.total_amount,
      status: invoice.status,
      createdAt: invoice.created_at,
    },
  });
});

/**
 * Get invoice details
 * GET /api/billing/invoices/:id
 */
const getInvoice = asyncHandler(async (req, res) => {
  const { id } = req.params;

  const { data: invoice, error } = await supabase
    .from('invoices')
    .select(`
      *,
      invoice_items(id, description, quantity, unit_price, amount),
      patients(hospital_no, first_name, last_name)
    `)
    .eq('id', id)
    .single();

  if (error || !invoice) {
    throw new NotFoundError('Invoice not found');
  }

  res.json({
    success: true,
    data: invoice,
  });
});

/**
 * Get patient invoices
 * GET /api/billing/invoices/patient/:patientId
 */
const getPatientInvoices = asyncHandler(async (req, res) => {
  const { patientId } = req.params;
  const { page = 1, limit = 20 } = req.query;
  const offset = (page - 1) * limit;

  const { data: invoices, error, count } = await supabase
    .from('invoices')
    .select(
      `
      id, total_amount, status, created_at
    `,
      { count: 'exact' }
    )
    .eq('patient_id', patientId)
    .order('created_at', { ascending: false })
    .range(offset, offset + limit - 1);

  if (error) throw new DatabaseError(error.message);

  res.json({
    success: true,
    data: invoices,
    pagination: {
      page: parseInt(page),
      limit: parseInt(limit),
      total: count,
      pages: Math.ceil(count / limit),
    },
  });
});

/**
 * Record payment
 * POST /api/billing/payments
 */
const recordPayment = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const {
    invoiceId,
    amount,
    paymentMethod,
    transactionRef,
  } = req.validated;

  // Verify invoice exists
  const { data: invoice } = await supabase
    .from('invoices')
    .select('id, total_amount, patient_id')
    .eq('id', invoiceId)
    .single();

  if (!invoice) {
    throw new NotFoundError('Invoice not found');
  }

  // Create payment record
  const { data: payment, error } = await supabase
    .from('payments')
    .insert([
      {
        invoice_id: invoiceId,
        patient_id: invoice.patient_id,
        amount: amount,
        payment_method: paymentMethod,
        transaction_ref: transactionRef || null,
        received_by_id: userId,
        payment_status: 'completed',
      },
    ])
    .select()
    .single();

  if (error) throw new DatabaseError(error.message);

  // Update invoice status if fully paid
  const totalPaid = await supabase
    .from('payments')
    .select('amount')
    .eq('invoice_id', invoiceId)
    .then(({ data }) => data.reduce((sum, p) => sum + p.amount, 0));

  if (totalPaid >= invoice.total_amount) {
    await supabase
      .from('invoices')
      .update({ status: 'paid' })
      .eq('id', invoiceId);
  } else if (totalPaid > 0) {
    await supabase
      .from('invoices')
      .update({ status: 'partially_paid' })
      .eq('id', invoiceId);
  }

  // Audit log
  await supabase.from('audit_logs').insert([
    {
      user_id: userId,
      action: 'RECORD_PAYMENT',
      table_name: 'payments',
      record_id: payment.id,
      changes: { invoice_id: invoiceId, amount: amount },
      ip_address: req.ip,
    },
  ]);

  res.status(201).json({
    success: true,
    message: 'Payment recorded successfully',
    data: {
      paymentId: payment.id,
      invoiceId: payment.invoice_id,
      amount: payment.amount,
      paymentMethod: payment.payment_method,
      status: payment.payment_status,
      recordedAt: payment.created_at,
    },
  });
});

/**
 * Get payment details
 * GET /api/billing/payments/:id
 */
const getPayment = asyncHandler(async (req, res) => {
  const { id } = req.params;

  const { data: payment, error } = await supabase
    .from('payments')
    .select(`
      *,
      invoices(id, total_amount),
      patients(hospital_no, first_name, last_name)
    `)
    .eq('id', id)
    .single();

  if (error || !payment) {
    throw new NotFoundError('Payment not found');
  }

  res.json({
    success: true,
    data: payment,
  });
});

/**
 * Get invoice payments
 * GET /api/billing/payments/invoice/:invoiceId
 */
const getInvoicePayments = asyncHandler(async (req, res) => {
  const { invoiceId } = req.params;

  const { data: payments, error } = await supabase
    .from('payments')
    .select(
      `
      id, amount, payment_method, transaction_ref, payment_status, created_at
    `
    )
    .eq('invoice_id', invoiceId)
    .order('created_at', { ascending: false });

  if (error) throw new DatabaseError(error.message);

  const totalAmount = payments.reduce((sum, p) => sum + p.amount, 0);

  res.json({
    success: true,
    data: payments,
    totalPaid: totalAmount,
  });
});

/**
 * Add adjustment (credit/debit)
 * POST /api/billing/adjustments
 */
const addAdjustment = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const { invoiceId, adjustmentType, amount, reason } = req.validated;

  const { data: adjustment, error } = await supabase
    .from('billing_adjustments')
    .insert([
      {
        invoice_id: invoiceId,
        adjustment_type: adjustmentType,
        amount: amount,
        reason: reason || null,
        adjusted_by_id: userId,
      },
    ])
    .select()
    .single();

  if (error) throw new DatabaseError(error.message);

  // Audit log
  await supabase.from('audit_logs').insert([
    {
      user_id: userId,
      action: 'ADD_ADJUSTMENT',
      table_name: 'billing_adjustments',
      record_id: adjustment.id,
      changes: { adjustment_type: adjustmentType, amount: amount },
      ip_address: req.ip,
    },
  ]);

  res.status(201).json({
    success: true,
    message: 'Adjustment recorded successfully',
    data: {
      adjustmentId: adjustment.id,
      invoiceId: adjustment.invoice_id,
      adjustmentType: adjustment.adjustment_type,
      amount: adjustment.amount,
      reason: adjustment.reason,
    },
  });
});

/**
 * Get patient billing statement
 * GET /api/billing/statements/:patientId
 */
const getPatientStatement = asyncHandler(async (req, res) => {
  const { patientId } = req.params;

  // Get all invoices for patient
  const { data: invoices } = await supabase
    .from('invoices')
    .select(`
      id, total_amount, status, created_at
    `)
    .eq('patient_id', patientId)
    .order('created_at', { ascending: false });

  // Get all payments
  const { data: payments } = await supabase
    .from('payments')
    .select('invoice_id, amount')
    .eq('patient_id', patientId);

  // Calculate totals
  const totalInvoiced = invoices.reduce((sum, i) => sum + i.total_amount, 0);
  const totalPaid = payments.reduce((sum, p) => sum + p.amount, 0);
  const balance = totalInvoiced - totalPaid;

  res.json({
    success: true,
    data: {
      invoices,
      payments,
      summary: {
        totalInvoiced,
        totalPaid,
        balance,
        outstandingInvoices: invoices.filter(i => i.status !== 'paid').length,
      },
    },
  });
});

module.exports = {
  createInvoice,
  getInvoice,
  getPatientInvoices,
  recordPayment,
  getPayment,
  getInvoicePayments,
  addAdjustment,
  getPatientStatement,
};
