const express = require('express');
const { validate } = require('../utils/validators');
const {
  patientRegistrationSchema,
  patientSearchSchema,
  patientUpdateSchema,
  patientMergeSchema,
  paginationSchema,
} = require('../utils/validators');
const { authenticate, authorize, verifyDepartmentAccess } = require('../middleware/auth');
const { USER_ROLES } = require('../utils/constants');
const patientsController = require('../controllers/patients.controller');

const router = express.Router();

/**
 * Patient Routes
 * All routes require authentication
 */

/**
 * POST /api/patients
 * Register a new patient
 * Allowed roles: clinician, nurse, receptionist, medical_director, admin
 */
router.post(
  '/',
  authenticate,
  authorize(
    USER_ROLES.CLINICIAN,
    USER_ROLES.NURSE,
    USER_ROLES.RECEPTIONIST,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  validate(patientRegistrationSchema),
  patientsController.registerPatient
);

/**
 * GET /api/patients
 * Search patients (pagination, filters)
 * Query params: search, page, limit, orderBy
 */
router.get(
  '/',
  authenticate,
  validate(patientSearchSchema),
  patientsController.searchPatients
);

/**
 * GET /api/patients/:id
 * Get patient by ID with related data
 */
router.get(
  '/:id',
  authenticate,
  patientsController.getPatient
);

/**
 * PUT /api/patients/:id
 * Update patient information
 */
router.put(
  '/:id',
  authenticate,
  validate(patientUpdateSchema),
  patientsController.updatePatient
);

/**
 * GET /api/patients/:id/encounters
 * Get patient's encounter history
 */
router.get(
  '/:id/encounters',
  authenticate,
  validate(paginationSchema),
  patientsController.getPatientEncounters
);

/**
 * GET /api/patients/:id/consents
 * Get patient's consents
 */
router.get(
  '/:id/consents',
  authenticate,
  patientsController.getPatientConsents
);

/**
 * POST /api/patients/:id/consents
 * Record patient consent for care, teaching, research, data use
 * Allowed roles: clinician, nurse, medical_director, admin
 */
router.post(
  '/:id/consents',
  authenticate,
  authorize(
    USER_ROLES.CLINICIAN,
    USER_ROLES.NURSE,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  patientsController.recordConsent
);

/**
 * PUT /api/patients/:id/consents/:consentId
 * Update or withdraw patient consent
 * Allowed roles: clinician, nurse, medical_director, admin
 */
router.put(
  '/:id/consents/:consentId',
  authenticate,
  authorize(
    USER_ROLES.CLINICIAN,
    USER_ROLES.NURSE,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  patientsController.updateConsent
);

/**
 * GET /api/patients/:id/allergies
 * Get patient's allergies
 */
router.get(
  '/:id/allergies',
  authenticate,
  patientsController.getPatientAllergies
);

/**
 * POST /api/patients/merge
 * Merge duplicate patient records
 * Allowed roles: medical_director, data_manager, admin
 */
router.post(
  '/merge',
  authenticate,
  authorize(
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.DATA_MANAGER,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  validate(patientMergeSchema),
  patientsController.mergePatients
);

module.exports = router;
