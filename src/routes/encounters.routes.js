const express = require('express');
const { validate } = require('../utils/validators');
const {
  encounterCreateSchema,
  encounterUpdateSchema,
  encounterCloseSchema,
  encounterSearchSchema,
  paginationSchema,
} = require('../utils/validators');
const { authenticate, authorize } = require('../middleware/auth');
const { USER_ROLES } = require('../utils/constants');
const encountersController = require('../controllers/encounters.controller');

const router = express.Router();

/**
 * Encounter Routes
 * All routes require authentication
 */

/**
 * POST /api/encounters
 * Create a new patient encounter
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
  validate(encounterCreateSchema),
  encountersController.createEncounter
);

/**
 * GET /api/encounters/:id
 * Get encounter by ID with full details
 */
router.get(
  '/:id',
  authenticate,
  encountersController.getEncounter
);

/**
 * PUT /api/encounters/:id
 * Update encounter information
 */
router.put(
  '/:id',
  authenticate,
  validate(encounterUpdateSchema),
  encountersController.updateEncounter
);

/**
 * GET /api/encounters/patient/:patientId
 * Get all encounters for a patient
 */
router.get(
  '/patient/:patientId',
  authenticate,
  validate(paginationSchema),
  encountersController.getPatientEncounters
);

/**
 * POST /api/encounters/:id/close
 * Close/complete an encounter
 */
router.post(
  '/:id/close',
  authenticate,
  validate(encounterCloseSchema),
  encountersController.closeEncounter
);

module.exports = router;
