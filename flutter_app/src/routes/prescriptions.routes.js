const express = require('express');
const { validate } = require('../utils/validators');
const {
  prescriptionCreateSchema,
  prescriptionUpdateSchema,
  prescriptionDispenseSchema,
  prescriptionCancelSchema,
  prescriptionSearchSchema,
  prescriptionChangesSchema,
  paginationSchema,
} = require('../utils/validators');
const { authenticate, authorize } = require('../middleware/auth');
const { USER_ROLES } = require('../utils/constants');
const prescriptionsController = require('../controllers/prescriptions.controller');

// FIX (RBAC audit): GET/PUT/cancel below had no authorize() — any
// authenticated role could read, edit, or cancel any patient's
// prescriptions. Dispense stays pharmacist-only (unchanged).
const PRESCRIPTION_ROLES = [
  USER_ROLES.CLINICIAN,
  USER_ROLES.CLINICAL_OFFICER,
  USER_ROLES.SPECIALIST,
  USER_ROLES.NURSE,
  USER_ROLES.PHARMACIST,
  USER_ROLES.MEDICAL_DIRECTOR,
  USER_ROLES.SUPER_ADMIN,
  USER_ROLES.SYSTEM_ADMIN,
];

const router = express.Router();

/**
 * Prescriptions & Pharmacy Routes
 * All routes require authentication
 */

/**
 * GET /api/prescriptions
 * List/search all prescriptions (paginated, filterable, sortable)
 * ADDED (prescriptions screen build-out): mirrors GET /api/lab/orders —
 * was missing entirely; this is what backs the pharmacist dispensing
 * queue and the clinician-facing prescriptions list.
 */
router.get(
  '/',
  authenticate,
  authorize(...PRESCRIPTION_ROLES),
  validate(prescriptionSearchSchema),
  prescriptionsController.listPrescriptions
);

/**
 * GET /api/prescriptions/changes
 * Delta pull for the offline sync engine — must be registered before
 * GET /:id below, same reasoning as GET /lab/orders/changes.
 * ADDED (offline support build-out).
 */
router.get(
  '/changes',
  authenticate,
  authorize(...PRESCRIPTION_ROLES),
  validate(prescriptionChangesSchema),
  prescriptionsController.getPrescriptionChanges
);

/**
 * POST /api/prescriptions
 * Create a new prescription
 * Allowed roles: clinician, nurse, medical_director, admin
 */
router.post(
  '/',
  authenticate,
  authorize(
    USER_ROLES.CLINICIAN,
    USER_ROLES.NURSE,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  validate(prescriptionCreateSchema),
  prescriptionsController.createPrescription
);

/**
 * GET /api/prescriptions/:id
 * Get prescription by ID
 */
router.get(
  '/:id',
  authenticate,
  authorize(...PRESCRIPTION_ROLES),
  prescriptionsController.getPrescription
);

/**
 * GET /api/prescriptions/patient/:patientId
 * Get all prescriptions for a patient
 */
router.get(
  '/patient/:patientId',
  authenticate,
  authorize(...PRESCRIPTION_ROLES),
  validate(paginationSchema),
  prescriptionsController.getPatientPrescriptions
);

/**
 * PUT /api/prescriptions/:id
 * Update prescription
 */
router.put(
  '/:id',
  authenticate,
  authorize(...PRESCRIPTION_ROLES),
  validate(prescriptionUpdateSchema),
  prescriptionsController.updatePrescription
);

/**
 * POST /api/prescriptions/:id/dispense
 * Record dispensing of medication
 * FIX (prescriptions screen build-out): was missing validate() entirely —
 * the controller destructures req.validated, which was always undefined
 * here, so every dispense request crashed with a 500 before this fix.
 */
router.post(
  '/:id/dispense',
  authenticate,
  authorize(
    USER_ROLES.PHARMACIST,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  validate(prescriptionDispenseSchema),
  prescriptionsController.dispensePrescription
);

/**
 * POST /api/prescriptions/:id/cancel
 * Cancel a prescription
 * FIX (prescriptions screen build-out): same missing-validate() bug as
 * dispense above — req.validated.reason was always undefined, crashing
 * every cancel request with a 500.
 */
router.post(
  '/:id/cancel',
  authenticate,
  authorize(...PRESCRIPTION_ROLES),
  validate(prescriptionCancelSchema),
  prescriptionsController.cancelPrescription
);

/**
 * GET /api/prescriptions/encounter/:encounterId
 * Get all prescriptions for an encounter
 */
router.get(
  '/encounter/:encounterId',
  authenticate,
  authorize(...PRESCRIPTION_ROLES),
  validate(paginationSchema),
  prescriptionsController.getEncounterPrescriptions
);

module.exports = router;
