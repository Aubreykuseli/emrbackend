const { supabase } = require('../config/supabase');
const {
  NotFoundError,
  DatabaseError,
  ValidationError,
  asyncHandler,
} = require('../utils/errors');

/**
 * Billing & Invoicing Controller
 *
 * FIX (schema audit): this whole controller previously assumed a shape
 * for `invoices`/`payments`/`invoice_items` that does not match
 * must_database.sql:
 *   - invoices.invoice_no is NOT NULL but was never being set on insert,
 *     so every createInvoice call failed outright.
 *   - Controller wrote created_by_id/invoice_notes/status:'pending' —
 *     real columns are created_by (no notes column), and invoice_status
 *     is an enum of draft/issued/partially_paid/paid/waived/cancelled/
 *     overdue (no 'pending').
 *   - invoice_items has unit_price/total_price, not "amount".
 *   - payments has method/received_by/reference_no, not payment_method/
 *     received_by_id/transaction_ref, and there is no payment_status
 *     column (payments are simply recorded, there's nothing to keep
 *     "completed" on the payment row itself).
 *   - invoices.balance_due is a GENERATED column — recompute status off
 *     amount_paid instead of hand-rolling a running total from payments.
 *   - addAdjustment wrote to a `billing_adjustments` table that didn't
 *     exist at all — migrations/2026080901_billing_adjustments.sql adds
 *     it; run that migration before relying on addAdjustment/
 *     getInvoiceAdjustments below.
 * Fixed to match the real schema throughout.
 */

/**
 * Search the service catalogue (for the "New Invoice" line-item picker)
 * GET /api/billing/services
 * ADDED: the create-invoice screen needs a real price list to build
 * invoiceItems from — service_catalogue already exists in
 * must_database.sql (service_name/unit_price/insurance_price/
 * nhima_price) but had no route exposing it anywhere.
 */
const searchServices = asyncHandler(async (req, res) => {
  const { search, limit = 20 } = req.validated || req.query;
  const cappedLimit = Math.min(Number(limit) || 20, 50);

  let query = supabase
    .from('service_catalogue')
    .select('id, service_code, service_name, category, unit_price, insurance_price, nhima_price, department_id')
    .eq('is_active', true)
    .order('service_name', { ascending: true })
    .limit(cappedLimit);

  if (search && search.trim().length >= 2) {
    const term = search.trim();
    query = query.or(`service_name.ilike.%${term}%,service_code.ilike.%${term}%`);
  }

  const { data: services, error } = await query;

  if (error) throw new DatabaseError(`Failed to search service catalogue: ${error.message}`);

  res.status(200).json({ success: true, data: services });
});

/**
 * List/search invoices (billing screen)
 * GET /api/billing/invoices
 * Mirrors listEncounters'/listAdmissions' search+filter+sort+pagination
 * shape so the Billing screen behaves exactly like every other list
 * screen in the app.
 */
const searchInvoices = asyncHandler(async (req, res) => {
  const {
    search,
    page = 1,
    limit = 20,
    orderBy = 'created_at',
    orderDir = 'desc',
    status,
    payerType,
    patientId,
  } = req.validated;

  const offset = (page - 1) * limit;
  const ascending = orderDir === 'asc';

  // PostgREST can't ilike-search across a joined table in the same .or()
  // as the base table, so resolve matching patients first — same
  // approach as listEncounters/listAdmissions.
  let matchingPatientIds = null;
  if (search) {
    const { data: matchingPatients, error: patientSearchError } = await supabase
      .from('patients')
      .select('id')
      .or(
        `hospital_no.ilike.%${search}%,first_name.ilike.%${search}%,last_name.ilike.%${search}%,national_id.ilike.%${search}%`
      );

    if (patientSearchError) {
      throw new DatabaseError(`Failed to search invoices: ${patientSearchError.message}`);
    }
    matchingPatientIds = (matchingPatients || []).map((p) => p.id);
  }

  let query = supabase
    .from('invoices')
    .select(
      `
      id, patient_id, encounter_id, admission_id, invoice_no, invoice_date,
      subtotal, discount, tax, total_amount, amount_paid, balance_due,
      status, payer_type, insurance_company, insurance_policy_no, nhima_no,
      created_by, created_at, updated_at,
      patients!invoices_patient_id_fkey (id, hospital_no, first_name, last_name)
      `,
      { count: 'exact' }
    );

  if (search) {
    const orFilters = [`invoice_no.ilike.%${search}%`];
    if (matchingPatientIds && matchingPatientIds.length > 0) {
      orFilters.push(`patient_id.in.(${matchingPatientIds.join(',')})`);
    }
    query = query.or(orFilters.join(','));
  }

  if (status) {
    query = query.eq('status', status);
  }

  if (payerType) {
    query = query.eq('payer_type', payerType);
  }

  if (patientId) {
    query = query.eq('patient_id', patientId);
  }

  // patient_name isn't a column on `invoices` itself — needs PostgREST's
  // foreignTable ordering, same reasoning as listEncounters.
  if (orderBy === 'patient_name') {
    query = query.order('last_name', { foreignTable: 'patients', ascending });
  } else {
    query = query.order(orderBy, { ascending });
  }

  query = query.range(offset, offset + limit - 1);

  const { data: invoices, error, count } = await query;

  if (error) throw new DatabaseError(`Failed to fetch invoices: ${error.message}`);

  res.status(200).json({
    success: true,
    data: invoices,
    pagination: {
      page,
      limit,
      total: count || 0,
      pages: Math.ceil((count || 0) / limit),
    },
  });
});

/**
 * Create invoice
 * POST /api/billing/invoices
 */
const createInvoice = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const {
    patientId,
    encounterId,
    admissionId,
    invoiceItems,
    discount,
    tax,
    payerType,
    insuranceCompany,
    insurancePolicyNo,
    nhimaNo,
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

  const subtotal = (invoiceItems || []).reduce(
    (sum, item) => sum + (item.quantity || 1) * item.unitPrice,
    0
  );
  const discountAmount = discount || 0;
  const taxAmount = tax || 0;
  const totalAmount = subtotal - discountAmount + taxAmount;

  // invoice_no is required (NOT NULL). must_database.sql defines an
  // invoice_no_seq sequence but nothing wires it to this column
  // automatically (no default, no trigger), so it has to be generated
  // here. Not calling nextval() via RPC since no such function is
  // guaranteed to exist in this Supabase project — a date+random
  // suffix is collision-safe enough without depending on one.
  const invoiceNo = `INV-${new Date().toISOString().slice(0, 10).replace(/-/g, '')}-${Math.random()
    .toString(36)
    .slice(2, 8)
    .toUpperCase()}`;

  // Create invoice
  const { data: invoice, error } = await supabase
    .from('invoices')
    .insert([
      {
        patient_id: patientId,
        encounter_id: encounterId || null,
        admission_id: admissionId || null,
        invoice_no: invoiceNo,
        subtotal,
        discount: discountAmount,
        tax: taxAmount,
        total_amount: totalAmount,
        payer_type: payerType || 'self',
        insurance_company: insuranceCompany || null,
        insurance_policy_no: insurancePolicyNo || null,
        nhima_no: nhimaNo || null,
        created_by: userId,
        status: 'draft',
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
      total_price: (item.quantity || 1) * item.unitPrice,
      service_date: item.serviceDate || null,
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
      invoiceNo: invoice.invoice_no,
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
      invoice_items(id, description, quantity, unit_price, total_price, service_date),
      patients!invoices_patient_id_fkey(hospital_no, first_name, last_name, phone, address)
    `)
    .eq('id', id)
    .single();

  if (error || !invoice) {
    throw new NotFoundError('Invoice');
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
    method,
    referenceNo,
    mobileMoneyNetwork,
    notes,
  } = req.validated;

  // Verify invoice exists
  const { data: invoice } = await supabase
    .from('invoices')
    .select('id, total_amount, amount_paid, patient_id')
    .eq('id', invoiceId)
    .single();

  if (!invoice) {
    throw new NotFoundError('Invoice');
  }

  // Create payment record
  const { data: payment, error } = await supabase
    .from('payments')
    .insert([
      {
        invoice_id: invoiceId,
        patient_id: invoice.patient_id,
        amount: amount,
        method: method,
        reference_no: referenceNo || null,
        mobile_money_network: mobileMoneyNetwork || null,
        received_by: userId,
        notes: notes || null,
      },
    ])
    .select()
    .single();

  if (error) throw new DatabaseError(error.message);

  // Update invoice's running amount_paid and status. balance_due is a
  // GENERATED column (total_amount - amount_paid) so it updates itself.
  const newAmountPaid = (invoice.amount_paid || 0) + amount;
  const newStatus =
    newAmountPaid >= invoice.total_amount
      ? 'paid'
      : newAmountPaid > 0
        ? 'partially_paid'
        : 'issued';

  await supabase
    .from('invoices')
    .update({ amount_paid: newAmountPaid, status: newStatus })
    .eq('id', invoiceId);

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
      method: payment.method,
      recordedAt: payment.paid_at,
      invoiceStatus: newStatus,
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
      invoices!payments_invoice_id_fkey(id, invoice_no, total_amount),
      patients!payments_patient_id_fkey(hospital_no, first_name, last_name)
    `)
    .eq('id', id)
    .single();

  if (error || !payment) {
    throw new NotFoundError('Payment');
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
      id, amount, method, reference_no, mobile_money_network, paid_at, notes
    `
    )
    .eq('invoice_id', invoiceId)
    .order('paid_at', { ascending: false });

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
  // FIX: migrations/2026080901_billing_adjustments.sql adds the table
  // this needs — run that against the database before deploying this.
  const userId = req.user?.userId;
  const { invoiceId, adjustmentType, amount, reason } = req.validated;

  const { data: invoice } = await supabase
    .from('invoices')
    .select('id, patient_id, total_amount, amount_paid, status')
    .eq('id', invoiceId)
    .single();

  if (!invoice) {
    throw new NotFoundError('Invoice');
  }

  const { data: adjustment, error } = await supabase
    .from('billing_adjustments')
    .insert([
      {
        invoice_id: invoiceId,
        patient_id: invoice.patient_id,
        adjustment_type: adjustmentType,
        amount,
        reason: reason || null,
        adjusted_by: userId,
      },
    ])
    .select()
    .single();

  if (error) throw new DatabaseError(error.message);

  // credit/waiver reduce what the patient owes (a billing correction or
  // goodwill credit, not a payment); debit increases it (e.g. a
  // correction that under-billed). Floor at 0 — an adjustment can't put
  // the invoice into negative territory.
  const delta = adjustmentType === 'debit' ? amount : -amount;
  const newTotal = Math.max(0, invoice.total_amount + delta);

  const invoiceUpdate = { total_amount: newTotal };

  if (adjustmentType === 'waiver') {
    invoiceUpdate.waiver_approved_by = userId;
    invoiceUpdate.waiver_reason = reason || null;
  }

  // Recompute status off the new total — same logic as recordPayment.
  // A credit/waiver that brings the total down to (or below) what's
  // already been paid means there's nothing further to collect: that's
  // 'waived' if it was a waiver, otherwise 'paid' (fully covered by
  // payments already on file), not 'partially_paid'.
  if (newTotal <= invoice.amount_paid + 0.01) {
    invoiceUpdate.status = adjustmentType === 'waiver' ? 'waived' : 'paid';
  } else if (invoice.amount_paid > 0) {
    invoiceUpdate.status = 'partially_paid';
  }

  await supabase.from('invoices').update(invoiceUpdate).eq('id', invoiceId);

  await supabase.from('audit_logs').insert([
    {
      user_id: userId,
      action: 'ADD_ADJUSTMENT',
      table_name: 'billing_adjustments',
      record_id: adjustment.id,
      changes: { invoice_id: invoiceId, adjustment_type: adjustmentType, amount },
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
      newTotalAmount: newTotal,
      newStatus: invoiceUpdate.status || invoice.status,
    },
  });
});

/**
 * Get invoice adjustments
 * GET /api/billing/adjustments/invoice/:invoiceId
 */
const getInvoiceAdjustments = asyncHandler(async (req, res) => {
  const { invoiceId } = req.params;

  const { data: adjustments, error } = await supabase
    .from('billing_adjustments')
    .select('id, adjustment_type, amount, reason, adjusted_by, created_at')
    .eq('invoice_id', invoiceId)
    .order('created_at', { ascending: false });

  if (error) throw new DatabaseError(`Failed to fetch adjustments: ${error.message}`);

  res.json({ success: true, data: adjustments });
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
  searchServices,
  searchInvoices,
  createInvoice,
  getInvoice,
  getPatientInvoices,
  recordPayment,
  getPayment,
  getInvoicePayments,
  addAdjustment,
  getInvoiceAdjustments,
  getPatientStatement,
};
