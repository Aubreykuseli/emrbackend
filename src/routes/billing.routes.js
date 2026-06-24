const express = require('express');
const { authenticate, authorize } = require('../middleware/auth');
const { validate } = require('../utils/validators');
const { invoiceCreateSchema, paymentRecordSchema } = require('../utils/validators');
const billingController = require('../controllers/billing.controller');

const router = express.Router();

/**
 * Billing & Invoicing Routes
 * POST   /api/billing/invoices       - Create invoice
 * GET    /api/billing/invoices/:id   - Get invoice details
 * GET    /api/billing/invoices/patient/:patientId - Get patient invoices
 * POST   /api/billing/payments       - Record payment
 * GET    /api/billing/payments/:id   - Get payment details
 * GET    /api/billing/payments/invoice/:invoiceId - Get invoice payments
 * POST   /api/billing/adjustments    - Add credit/debit adjustment
 * GET    /api/billing/statements/:patientId - Get patient statement
 */

router.post(
  '/invoices',
  authenticate,
  authorize('billing_officer', 'medical_director'),
  validate(invoiceCreateSchema),
  billingController.createInvoice
);

router.get(
  '/invoices/:id',
  authenticate,
  billingController.getInvoice
);

router.get(
  '/invoices/patient/:patientId',
  authenticate,
  billingController.getPatientInvoices
);

router.post(
  '/payments',
  authenticate,
  authorize('billing_officer', 'receptionist'),
  validate(paymentRecordSchema),
  billingController.recordPayment
);

router.get(
  '/payments/:id',
  authenticate,
  billingController.getPayment
);

router.get(
  '/payments/invoice/:invoiceId',
  authenticate,
  billingController.getInvoicePayments
);

router.post(
  '/adjustments',
  authenticate,
  authorize('billing_officer', 'medical_director'),
  billingController.addAdjustment
);

router.get(
  '/statements/:patientId',
  authenticate,
  billingController.getPatientStatement
);

module.exports = router;
