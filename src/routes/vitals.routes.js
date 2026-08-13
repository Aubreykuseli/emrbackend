const express = require('express');
const { validate } = require('../utils/validators');
const {
  vitalSignsCreateSchema,
  vitalSignsUpdateSchema,
  vitalsSearchSchema,
  vitalsChangesSchema,
  paginationSchema,
} = require('../utils/validators');
const { authenticate, authorize } = require('../middleware/auth');
const { USER_ROLES } = require('../utils/constants');
const vitalsController = require('../controllers/vitals.controller');

// FIX (RBAC audit): every route below POST was only wrapped in
// `authenticate` — any authenticated role could list, view, or edit any
// patient's vital signs. Restricted to clinical roles who record/review
// vitals, matching the existing POST / role list.
const VITALS_ROLES = [
  USER_ROLES.CLINICIAN,
  USER_ROLES.CLINICAL_OFFICER,
  USER_ROLES.SPECIALIST,
  USER_ROLES.NURSE,
  USER_ROLES.ICU_NURSE,
  USER_ROLES.MEDICAL_DIRECTOR,
  USER_ROLES.SUPER_ADMIN,
  USER_ROLES.SYSTEM_ADMIN,
];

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
 * GET /api/vitals
 * List/search all vitals records (paginated, filterable, sortable)
 * ADDED: was missing entirely — the Vitals screen's main list calls
 * exactly this path and had nowhere to go before this.
 */
router.get(
  '/',
  authenticate,
  authorize(...VITALS_ROLES),
  validate(vitalsSearchSchema),
  vitalsController.listVitals
);

/**
 * GET /api/vitals/changes
 * Delta pull for the offline sync engine — must be registered before
 * GET /:id below, same reasoning as GET /encounters/changes.
 */
router.get(
  '/changes',
  authenticate,
  authorize(...VITALS_ROLES),
  validate(vitalsChangesSchema),
  vitalsController.getVitalsChanges
);

/**
 * GET /api/vitals/:id
 * Get vital signs record by ID
 */
router.get(
  '/:id',
  authenticate,
  authorize(...VITALS_ROLES),
  vitalsController.getVitals
);

/**
 * GET /api/vitals/patient/:patientId
 * Get vital signs history for a patient
 */
router.get(
  '/patient/:patientId',
  authenticate,
  authorize(...VITALS_ROLES),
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
  authorize(...VITALS_ROLES),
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
  authorize(...VITALS_ROLES),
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
  authorize(...VITALS_ROLES),
  vitalsController.getLatestVitals
);

module.exports = router;
