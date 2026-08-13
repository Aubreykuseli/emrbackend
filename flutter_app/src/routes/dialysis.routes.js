const express = require('express');
const { authenticate, authorize } = require('../middleware/auth');
const { USER_ROLES } = require('../utils/constants');
const {
  dialysisPatientRegistrationSchema,
  dialysisPatientUpdateSchema,
  dialysisPatientSearchSchema,
  dialysisPatientStatusSchema,
  dialysisSessionSchema,
  dialysisPrescriptionSchema,
  validate,
} = require('../utils/validators');
const dialysisController = require('../controllers/dialysis.controller');

const router = express.Router();

/**
 * Dialysis & CKD Management Routes
 * M12: Dialysis module
 */

// Read access for the dialysis patient list/detail — same role set as
// dialysis.routes.js already used for GET /patients/:id and
// GET /ckd-dashboard/:patientId (and matches
// RolePermissions.canAccessDialysisModule on the Flutter side).
const DIALYSIS_READ_ROLES = [
  USER_ROLES.CLINICIAN,
  USER_ROLES.SPECIALIST,
  USER_ROLES.CLINICAL_OFFICER,
  USER_ROLES.NURSE,
  USER_ROLES.MEDICAL_DIRECTOR,
  USER_ROLES.SUPER_ADMIN,
  USER_ROLES.SYSTEM_ADMIN,
];

// Write access for registering/editing a dialysis-program patient — same
// role set dialysis.routes.js already used for POST /patients (matches
// RolePermissions.canManageDialysisPatients on the Flutter side).
const DIALYSIS_MANAGE_ROLES = [
  USER_ROLES.CLINICIAN,
  USER_ROLES.SPECIALIST,
  USER_ROLES.MEDICAL_DIRECTOR,
  USER_ROLES.SUPER_ADMIN,
  USER_ROLES.SYSTEM_ADMIN,
];

/**
 * GET /api/dialysis/patients
 * List/search dialysis-program patients (pagination, filters, sort).
 * Query params: search, page, limit, orderBy, orderDir, ckdStage, accessType, isActive
 *
 * ADDED: backs the new Dialysis screen's main list — must be registered
 * before GET '/patients/:id' or Express would try to match "patients" (with
 * no id segment) against the wrong route; registering the plain '/patients'
 * GET here is fine since it's a distinct path from '/patients/:id'.
 */
router.get(
  '/patients',
  authenticate,
  authorize(...DIALYSIS_READ_ROLES),
  validate(dialysisPatientSearchSchema),
  dialysisController.getDialysisPatients
);

/**
 * POST /api/dialysis/patients
 * Register patient for dialysis
 * Body: { patientId, ckdStage, dialysisStartDate, accessType, accessSite, targetWeightKg, dialysisFrequency }
 * Roles: clinician, specialist, medical_director, admins
 */
router.post(
  '/patients',
  authenticate,
  authorize(...DIALYSIS_MANAGE_ROLES),
  validate(dialysisPatientRegistrationSchema),
  dialysisController.registerDialysisPatient
);

/**
 * GET /api/dialysis/patients/:id
 * Get dialysis patient details
 */
router.get(
  '/patients/:id',
  authenticate,
  authorize(...DIALYSIS_READ_ROLES),
  dialysisController.getDialysisPatient
);

/**
 * PUT /api/dialysis/patients/:id
 * Update a dialysis patient's clinical/program details.
 * Body: { ckdStage, dialysisStartDate, accessType, accessSite, targetWeightKg, dialysisFrequency }
 *
 * ADDED: backs the Dialysis screen's Edit action.
 */
router.put(
  '/patients/:id',
  authenticate,
  authorize(...DIALYSIS_MANAGE_ROLES),
  validate(dialysisPatientUpdateSchema),
  dialysisController.updateDialysisPatient
);

/**
 * PUT /api/dialysis/patients/:id/status
 * Activate/deactivate a dialysis-program patient.
 * Body: { isActive }
 */
router.put(
  '/patients/:id/status',
  authenticate,
  authorize(...DIALYSIS_MANAGE_ROLES),
  validate(dialysisPatientStatusSchema),
  dialysisController.updateDialysisPatientStatus
);

/**
 * POST /api/dialysis/sessions
 * Record dialysis session
 * Body: { dialysis_patient_id, session_date, duration_minutes, modality, ultrafiltration }
 * Roles: clinical_officer, nurse
 */
router.post(
  '/sessions',
  authenticate,
  authorize(
    USER_ROLES.CLINICAL_OFFICER,
    USER_ROLES.NURSE,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  validate(dialysisSessionSchema),
  dialysisController.createDialysisSession
);

/**
 * GET /api/dialysis/sessions/:patientId
 * Get dialysis sessions
 * Query: ?limit=10&from_date=date&to_date=date
 */
router.get(
  '/sessions/:patientId',
  authenticate,
  authorize(
    USER_ROLES.CLINICIAN,
    USER_ROLES.SPECIALIST,
    USER_ROLES.CLINICAL_OFFICER,
    USER_ROLES.NURSE,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  dialysisController.getDialysisSessions
);

/**
 * POST /api/dialysis/prescriptions
 * Create dialysis prescription
 * Body: { dialysis_patient_id, modality, frequency, duration }
 * Roles: nephrologist, clinician
 */
router.post(
  '/prescriptions',
  authenticate,
  authorize(
    USER_ROLES.CLINICIAN,
    USER_ROLES.SPECIALIST,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.SUPER_ADMIN
  ),
  validate(dialysisPrescriptionSchema),
  dialysisController.createDialysisPrescription
);

/**
 * GET /api/dialysis/ckd-dashboard/:patientId
 * Get CKD patient dashboard
 */
router.get(
  '/ckd-dashboard/:patientId',
  authenticate,
  authorize(
    USER_ROLES.CLINICIAN,
    USER_ROLES.SPECIALIST,
    USER_ROLES.CLINICAL_OFFICER,
    USER_ROLES.NURSE,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  dialysisController.getCKDDashboard
);

module.exports = router;
