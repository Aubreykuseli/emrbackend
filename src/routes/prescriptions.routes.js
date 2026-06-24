const express = require('express');
const { validate } = require('../utils/validators');
const {
  prescriptionCreateSchema,
  prescriptionUpdateSchema,
  paginationSchema,
} = require('../utils/validators');
const { authenticate, authorize } = require('../middleware/auth');
const { USER_ROLES } = require('../utils/constants');
const prescriptionsController = require('../controllers/prescriptions.controller');

const router = express.Router();

/**
 * Prescriptions & Pharmacy Routes
 * All routes require authentication
 */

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
  prescriptionsController.getPrescription
);

/**
 * GET /api/prescriptions/patient/:patientId
 * Get all prescriptions for a patient
 */
router.get(
  '/patient/:patientId',
  authenticate,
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
  validate(prescriptionUpdateSchema),
  prescriptionsController.updatePrescription
);

/**
 * POST /api/prescriptions/:id/dispense
 * Record dispensing of medication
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
  prescriptionsController.dispensePrescription
);

/**
 * POST /api/prescriptions/:id/cancel
 * Cancel a prescription
 */
router.post(
  '/:id/cancel',
  authenticate,
  prescriptionsController.cancelPrescription
);

/**
 * GET /api/prescriptions/encounter/:encounterId
 * Get all prescriptions for an encounter
 */
router.get(
  '/encounter/:encounterId',
  authenticate,
  validate(paginationSchema),
  prescriptionsController.getEncounterPrescriptions
);

module.exports = router;
