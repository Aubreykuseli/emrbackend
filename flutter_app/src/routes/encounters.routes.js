const express = require('express');
const { validate } = require('../utils/validators');
const {
  encounterCreateSchema,
  encounterUpdateSchema,
  encounterCloseSchema,
  encounterSearchSchema,
  encounterChangesSchema,
  paginationSchema,
} = require('../utils/validators');
const { authenticate, authorize } = require('../middleware/auth');
const { USER_ROLES } = require('../utils/constants');
const encountersController = require('../controllers/encounters.controller');

// FIX (RBAC audit): list/get/update/close/patient-history were only wrapped
// in `authenticate` with no `authorize()` at all — any authenticated role
// (billing officer, receptionist, ward clerk, student...) could read or
// modify every clinical encounter in the system. Restricted to the roles
// that actually run encounters, matching the existing POST / role list.
const ENCOUNTER_ROLES = [
  USER_ROLES.CLINICIAN,
  USER_ROLES.CLINICAL_OFFICER,
  USER_ROLES.SPECIALIST,
  USER_ROLES.SURGEON,
  USER_ROLES.NURSE,
  USER_ROLES.ICU_NURSE,
  USER_ROLES.MEDICAL_DIRECTOR,
  USER_ROLES.SUPER_ADMIN,
  USER_ROLES.SYSTEM_ADMIN,
];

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
 * GET /api/encounters
 * List/search all encounters (paginated, filterable by status/type/dept)
 * ADDED: was missing entirely — the Encounters screen's main list calls
 * exactly this path and had nowhere to go, so it always rendered empty.
 */
router.get(
  '/',
  authenticate,
  authorize(...ENCOUNTER_ROLES),
  validate(encounterSearchSchema),
  encountersController.listEncounters
);

/**
 * GET /api/encounters/changes
 * Delta pull for the offline sync engine — must be registered before
 * GET /:id below; /:id is a single-segment param route and would
 * otherwise swallow /changes as id="changes" and never reach this
 * handler (same shadowing behavior documented on GET /admissions/changes).
 */
router.get(
  '/changes',
  authenticate,
  authorize(...ENCOUNTER_ROLES),
  validate(encounterChangesSchema),
  encountersController.getEncounterChanges
);

/**
 * GET /api/encounters/:id
 * Get encounter by ID with full details
 */
router.get(
  '/:id',
  authenticate,
  authorize(...ENCOUNTER_ROLES),
  encountersController.getEncounter
);

/**
 * PUT /api/encounters/:id
 * Update encounter information
 */
router.put(
  '/:id',
  authenticate,
  authorize(...ENCOUNTER_ROLES),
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
  authorize(...ENCOUNTER_ROLES),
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
  authorize(...ENCOUNTER_ROLES),
  validate(encounterCloseSchema),
  encountersController.closeEncounter
);

module.exports = router;
