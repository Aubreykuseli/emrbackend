const express = require('express');
const { authenticate, authorize } = require('../middleware/auth');
const { USER_ROLES } = require('../utils/constants');
const {
  dialysisPatientRegistrationSchema,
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

/**
 * POST /api/dialysis/patients
 * Register patient for dialysis
 * Body: { patient_id, ckd_stage, comorbidities, vascular_access_type }
 * Roles: nephrologist, clinician, medical_director
 */
router.post(
  '/patients',
  authenticate,
  authorize(
    USER_ROLES.CLINICIAN,
    USER_ROLES.SPECIALIST,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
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
  dialysisController.getDialysisPatient
);

/**
 * PUT /api/dialysis/patients/:id/status
 * Update dialysis patient status
 * Body: { status }
 */
router.put(
  '/patients/:id/status',
  authenticate,
  authorize(
    USER_ROLES.CLINICIAN,
    USER_ROLES.SPECIALIST,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.SUPER_ADMIN
  ),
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
  dialysisController.getCKDDashboard
);

module.exports = router;
