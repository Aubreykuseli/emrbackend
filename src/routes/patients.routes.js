const express = require('express');
const { validate } = require('../utils/validators');
const {
  patientRegistrationSchema,
  patientSearchSchema,
  patientUpdateSchema,
  patientChangesSchema,
  patientMergeSchema,
  patientConsentCreateSchema,
  patientConsentUpdateSchema,
  allergyCreateSchema,
  paginationSchema,
} = require('../utils/validators');
const { authenticate, authenticateFromQueryOrHeader, authorize } = require('../middleware/auth');
const { USER_ROLES } = require('../utils/constants');
const patientsController = require('../controllers/patients.controller');

// FIX (RBAC audit): was CLINICIAN/NURSE/RECEPTIONIST/MEDICAL_DIRECTOR/admins
// only — that blocked every other clinical role's own workflows (e.g. a
// pharmacist could not open a patient to run an allergy check before
// dispensing, a lab scientist could not confirm patient identity on a
// specimen, radiology/theatre/ICU staff could not pull up the patient they
// were actively treating). Expanded to every role that legitimately needs
// read/write access to the patient index per the brief's module list.
// DELETE and /merge remain separately restricted below to admin/medical
// leadership only.
const PATIENT_API_ROLES = [
  USER_ROLES.CLINICIAN,
  USER_ROLES.CLINICAL_OFFICER,
  USER_ROLES.SPECIALIST,
  USER_ROLES.SURGEON,
  USER_ROLES.ANESTHETIST,
  USER_ROLES.SURGICAL_COORDINATOR,
  USER_ROLES.NURSE,
  USER_ROLES.ICU_NURSE,
  USER_ROLES.PHARMACIST,
  USER_ROLES.LAB_SCIENTIST,
  USER_ROLES.RADIOLOGIST,
  USER_ROLES.BILLING_OFFICER,
  USER_ROLES.RECEPTIONIST,
  USER_ROLES.MEDICAL_DIRECTOR,
  USER_ROLES.SUPER_ADMIN,
  USER_ROLES.SYSTEM_ADMIN,
];
const multer = require('multer');
const upload = multer({ storage: multer.memoryStorage(), limits: { fileSize: 10 * 1024 * 1024 } });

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
  authorize(...PATIENT_API_ROLES),
  validate(patientSearchSchema),
  patientsController.searchPatients
);

/**
 * GET /api/patients/changes
 * Delta pull for the offline sync engine — must be registered before
 * GET /:id or Express would match "changes" as an :id param.
 */
router.get(
  '/changes',
  authenticate,
  authorize(...PATIENT_API_ROLES),
  validate(patientChangesSchema),
  patientsController.getPatientChanges
);

/**
 * Import/Export routes
 */
// Allow export/import to authenticate via header or `?authToken=` (browser fallback)
router.post('/import', authenticateFromQueryOrHeader, authorize(USER_ROLES.DATA_MANAGER, USER_ROLES.SUPER_ADMIN, USER_ROLES.SYSTEM_ADMIN), upload.single('file'), patientsController.importPatients);
router.get('/export', authenticateFromQueryOrHeader, authorize(USER_ROLES.DATA_MANAGER, USER_ROLES.SUPER_ADMIN, USER_ROLES.SYSTEM_ADMIN), patientsController.exportPatients);

/**
 * POST /api/patients/:id/photo
 * Upload patient profile photo
 */
router.post(
  '/:id/photo',
  authenticate,
  authorize(...PATIENT_API_ROLES),
  upload.single('photo'),
  patientsController.uploadPatientPhoto
);

/**
 * GET /api/patients/:id
 * Get patient by ID with related data
 */
router.get(
  '/:id',
  authenticate,
  authorize(...PATIENT_API_ROLES),
  patientsController.getPatient
);

/**
 * PUT /api/patients/:id
 * Update patient information
 */
router.put(
  '/:id',
  authenticate,
  authorize(...PATIENT_API_ROLES),
  validate(patientUpdateSchema),
  patientsController.updatePatient
);

/**
 * DELETE /api/patients/:id
 * Delete patient record
 */
router.delete(
  '/:id',
  authenticate,
  authorize(
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  patientsController.deletePatient
);

/**
 * GET /api/patients/:id/encounters
 * Get patient's encounter history
 */
router.get(
  '/:id/encounters',
  authenticate,
  authorize(...PATIENT_API_ROLES),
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
  authorize(...PATIENT_API_ROLES),
  patientsController.getPatientConsents
);

// (Duplicate import/export declarations removed)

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
  validate(patientConsentCreateSchema),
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
  validate(patientConsentUpdateSchema),
  patientsController.updateConsent
);

/**
 * GET /api/patients/:id/allergies
 * Get patient's allergies
 */
router.get(
  '/:id/allergies',
  authenticate,
  authorize(...PATIENT_API_ROLES),
  patientsController.getPatientAllergies
);

/**
 * POST /api/patients/:id/allergies
 * Record a new allergy for a patient
 */
router.post(
  '/:id/allergies',
  authenticate,
  authorize(...PATIENT_API_ROLES),
  validate(allergyCreateSchema),
  patientsController.recordAllergy
);

/**
 * DELETE /api/patients/:id/allergies/:allergyId
 * Deactivate (soft-delete) an allergy record
 */
router.delete(
  '/:id/allergies/:allergyId',
  authenticate,
  authorize(...PATIENT_API_ROLES),
  patientsController.removeAllergy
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
