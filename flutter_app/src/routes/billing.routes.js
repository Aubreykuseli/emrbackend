const express = require('express');
const { authenticate, authorize } = require('../middleware/auth');
const { USER_ROLES } = require('../utils/constants');
const { validate } = require('../utils/validators');
const { invoiceCreateSchema, invoiceSearchSchema, serviceSearchSchema, paymentRecordSchema, adjustmentCreateSchema } = require('../utils/validators');
const billingController = require('../controllers/billing.controller');

// Module-level access for the Billing screen's list/search view — mirrors
// Flutter's RolePermissions.canAccessBillingModule exactly (role_constants.dart).
// Deliberately broader than BILLING_ROLES below: a receptionist taking a
// payment at the front desk needs to find the invoice first, but full
// invoice detail / creation stays narrower (see BILLING_ROLES).
const BILLING_MODULE_ROLES = [
  USER_ROLES.BILLING_OFFICER,
  USER_ROLES.RECEPTIONIST,
  USER_ROLES.MEDICAL_DIRECTOR,
  USER_ROLES.SUPER_ADMIN,
  USER_ROLES.SYSTEM_ADMIN,
];

const router = express.Router();

/**
 * Billing & Invoicing Routes
 * GET    /api/billing/invoices       - Search/list invoices (billing screen)
 * POST   /api/billing/invoices       - Create invoice
 * GET    /api/billing/invoices/:id   - Get invoice details
 * GET    /api/billing/invoices/patient/:patientId - Get patient invoices
 * POST   /api/billing/payments       - Record payment
 * GET    /api/billing/payments/:id   - Get payment details
 * GET    /api/billing/payments/invoice/:invoiceId - Get invoice payments
 * POST   /api/billing/adjustments    - Add credit/debit/waiver adjustment
 * GET    /api/billing/adjustments/invoice/:invoiceId - Get invoice adjustments
 * GET    /api/billing/statements/:patientId - Get patient statement
 */

// ADDED: the Billing screen (search/filter/sort/table) had nothing to call
// — there was no GET / list endpoint for invoices at all, only get-by-id
// and get-by-patient. Mirrors listEncounters'/listAdmissions' route shape.
router.get(
  '/invoices',
  authenticate,
  authorize(...BILLING_MODULE_ROLES),
  validate(invoiceSearchSchema),
  billingController.searchInvoices
);

// ADDED: the "New Invoice" screen's line-item picker needs a real price
// list — service_catalogue exists in must_database.sql but had no route.
// Scoped to the same roles allowed to create invoices (BILLING_OFFICER,
// MEDICAL_DIRECTOR, SUPER_ADMIN, SYSTEM_ADMIN) since it's only used from
// that form.
router.get(
  '/services',
  authenticate,
  authorize(USER_ROLES.BILLING_OFFICER, USER_ROLES.MEDICAL_DIRECTOR, USER_ROLES.SUPER_ADMIN, USER_ROLES.SYSTEM_ADMIN), // FIX: admins couldn't see the create-invoice button's line-item picker
  validate(serviceSearchSchema),
  billingController.searchServices
);

router.post(
  '/invoices',
  authenticate,
  authorize(USER_ROLES.BILLING_OFFICER, USER_ROLES.MEDICAL_DIRECTOR, USER_ROLES.SUPER_ADMIN, USER_ROLES.SYSTEM_ADMIN), // FIX: admins can access the Billing screen (BILLING_MODULE_ROLES) but couldn't create invoices
  validate(invoiceCreateSchema),
  billingController.createInvoice
);

router.get(
  '/invoices/:id',
  authenticate,
  authorize(USER_ROLES.BILLING_OFFICER, USER_ROLES.MEDICAL_DIRECTOR, USER_ROLES.SUPER_ADMIN, USER_ROLES.SYSTEM_ADMIN), // FIX (RBAC audit): was missing authorize() entirely, then missing super_admin/system_admin
  billingController.getInvoice
);

router.get(
  '/invoices/patient/:patientId',
  authenticate,
  authorize(USER_ROLES.BILLING_OFFICER, USER_ROLES.MEDICAL_DIRECTOR, USER_ROLES.SUPER_ADMIN, USER_ROLES.SYSTEM_ADMIN), // FIX (RBAC audit): was missing authorize() entirely, then missing super_admin/system_admin
  billingController.getPatientInvoices
);

router.post(
  '/payments',
  authenticate,
  authorize(USER_ROLES.BILLING_OFFICER, USER_ROLES.RECEPTIONIST, USER_ROLES.SUPER_ADMIN, USER_ROLES.SYSTEM_ADMIN), // FIX: admins should have every billing action, not just view/create invoices — could open Billing and see the invoice detail's Record Payment button but never had the role for the endpoint behind it
  validate(paymentRecordSchema),
  billingController.recordPayment
);

router.get(
  '/payments/:id',
  authenticate,
  authorize(USER_ROLES.BILLING_OFFICER, USER_ROLES.RECEPTIONIST, USER_ROLES.MEDICAL_DIRECTOR, USER_ROLES.SUPER_ADMIN, USER_ROLES.SYSTEM_ADMIN), // FIX (RBAC audit): was missing authorize() entirely, then missing super_admin/system_admin
  billingController.getPayment
);

router.get(
  '/payments/invoice/:invoiceId',
  authenticate,
  authorize(USER_ROLES.BILLING_OFFICER, USER_ROLES.RECEPTIONIST, USER_ROLES.MEDICAL_DIRECTOR, USER_ROLES.SUPER_ADMIN, USER_ROLES.SYSTEM_ADMIN), // FIX (RBAC audit): was missing authorize() entirely, then missing super_admin/system_admin
  billingController.getInvoicePayments
);

router.post(
  '/adjustments',
  authenticate,
  authorize(USER_ROLES.BILLING_OFFICER, USER_ROLES.MEDICAL_DIRECTOR, USER_ROLES.SUPER_ADMIN, USER_ROLES.SYSTEM_ADMIN), // FIX: admins should have every billing action — the "Add adjustment" button is already visible to them (RolePermissions.canAccessInvoices includes admins) but the endpoint rejected them
  // FIX: was completely unvalidated — amount/adjustmentType went
  // straight to the DB with no schema check at all.
  validate(adjustmentCreateSchema),
  billingController.addAdjustment
);

// ADDED: no way to see adjustments already applied to an invoice — the
// invoice detail view needs this to show a full audit trail alongside
// payments. Requires migrations/2026080901_billing_adjustments.sql.
router.get(
  '/adjustments/invoice/:invoiceId',
  authenticate,
  authorize(USER_ROLES.BILLING_OFFICER, USER_ROLES.MEDICAL_DIRECTOR, USER_ROLES.SUPER_ADMIN, USER_ROLES.SYSTEM_ADMIN),
  billingController.getInvoiceAdjustments
);

router.get(
  '/statements/:patientId',
  authenticate,
  authorize(USER_ROLES.BILLING_OFFICER, USER_ROLES.MEDICAL_DIRECTOR, USER_ROLES.SUPER_ADMIN, USER_ROLES.SYSTEM_ADMIN), // FIX (RBAC audit): was missing authorize() entirely, then missing super_admin/system_admin
  billingController.getPatientStatement
);

module.exports = router;
