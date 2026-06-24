const express = require('express');
const { validate } = require('../utils/validators');
const {
  vitalSignsCreateSchema,
  vitalSignsUpdateSchema,
  paginationSchema,
} = require('../utils/validators');
const { authenticate, authorize } = require('../middleware/auth');
const { USER_ROLES } = require('../utils/constants');
const vitalsController = require('../controllers/vitals.controller');

const router = express.Router();

/**
 * Vital Signs Routes
 * All routes require authentication
 */

/**
 * POST /api/vitals
 * Record vital signs for a patient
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
  validate(vitalSignsCreateSchema),
  vitalsController.recordVitals
);

/**
 * GET /api/vitals/:id
 * Get vital signs record by ID
 */
router.get(
  '/:id',
  authenticate,
  vitalsController.getVitals
);

/**
 * GET /api/vitals/patient/:patientId
 * Get vital signs history for a patient
 */
router.get(
  '/patient/:patientId',
  authenticate,
  validate(paginationSchema),
  vitalsController.getPatientVitals
);

/**
 * GET /api/vitals/encounter/:encounterId
 * Get vital signs for an encounter
 */
router.get(
  '/encounter/:encounterId',
  authenticate,
  validate(paginationSchema),
  vitalsController.getEncounterVitals
);

/**
 * PUT /api/vitals/:id
 * Update vital signs record
 */
router.put(
  '/:id',
  authenticate,
  validate(vitalSignsUpdateSchema),
  vitalsController.updateVitals
);

/**
 * GET /api/vitals/patient/:patientId/latest
 * Get latest vital signs for a patient
 */
router.get(
  '/patient/:patientId/latest',
  authenticate,
  vitalsController.getLatestVitals
);

module.exports = router;
