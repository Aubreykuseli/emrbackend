const express = require('express');
const { authenticate, authorize } = require('../middleware/auth');
const { USER_ROLES } = require('../utils/constants');
const {
  nursingAssessmentSchema,
  carePlanSchema,
  woundCareSchema,
  marSchema,
  nursingListSchema,
  validate,
} = require('../utils/validators');
const nursingController = require('../controllers/nursing.controller');

const router = express.Router();

/**
 * Nursing Documentation & Care Management Routes
 * M07: Nursing module - assessments, care plans, wound care, MAR
 *
 * FIX (nursing screen build-out): every route here had super_admin but
 * was missing system_admin, unlike every other module in this codebase
 * (patients, admissions, lab, prescriptions, etc., which all include
 * both). Added system_admin throughout for consistency.
 */

/**
 * GET /api/nursing/all
 * ADDED so the Nursing screen shows every patient's nursing records —
 * across all four record types — in one unified table by default,
 * instead of requiring a patient to be selected first. Same read-role
 * set as the per-patient GET routes below.
 */
router.get(
  '/all',
  authenticate,
  authorize(
    USER_ROLES.NURSE,
    USER_ROLES.ICU_NURSE,
    USER_ROLES.CLINICIAN,
    USER_ROLES.CLINICAL_OFFICER,
    USER_ROLES.PHARMACIST,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  validate(nursingListSchema),
  nursingController.listAllNursingRecords
);

/**
 * POST /api/nursing/assessments
 * Create nursing assessment (Triage, vitals, nursing notes)
 * Roles: nurse, icu_nurse, clinician, medical_director, super_admin
 */
router.post(
  '/assessments',
  authenticate,
  authorize(
    USER_ROLES.NURSE,
    USER_ROLES.ICU_NURSE,
    USER_ROLES.CLINICIAN,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  validate(nursingAssessmentSchema),
  nursingController.createNursingAssessment
);

/**
 * GET /api/nursing/assessments/:patientId
 * Get nursing assessments
 * Query: ?limit=10&type=initial,follow_up
 */
router.get(
  '/assessments/:patientId',
  authenticate,
  authorize(
    USER_ROLES.NURSE,
    USER_ROLES.ICU_NURSE,
    USER_ROLES.CLINICIAN,
    USER_ROLES.CLINICAL_OFFICER,
    USER_ROLES.PHARMACIST,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  nursingController.getNursingAssessments
);

/**
 * POST /api/nursing/care-plans
 * Create care plan (Nursing notes, care coordination)
 * Roles: nurse, icu_nurse, clinician, medical_director
 */
router.post(
  '/care-plans',
  authenticate,
  authorize(
    USER_ROLES.NURSE,
    USER_ROLES.ICU_NURSE,
    USER_ROLES.CLINICIAN,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  validate(carePlanSchema),
  nursingController.createCarePlan
);

/**
 * GET /api/nursing/care-plans/:patientId
 * Get active care plan
 */
router.get(
  '/care-plans/:patientId',
  authenticate,
  authorize(
    USER_ROLES.NURSE,
    USER_ROLES.ICU_NURSE,
    USER_ROLES.CLINICIAN,
    USER_ROLES.CLINICAL_OFFICER,
    USER_ROLES.PHARMACIST,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  nursingController.getCarePlan
);

/**
 * PUT /api/nursing/care-plans/:id
 * Update care plan
 * Body: { interventions, expected_outcomes, status }
 */
router.put(
  '/care-plans/:id',
  authenticate,
  authorize(
    USER_ROLES.NURSE,
    USER_ROLES.ICU_NURSE,
    USER_ROLES.CLINICIAN,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  validate(carePlanSchema.partial()),
  nursingController.updateCarePlan
);

/**
 * POST /api/nursing/wound-care
 * Record wound assessment (Wound care documentation)
 * Roles: nurse, clinician, medical_director
 */
router.post(
  '/wound-care',
  authenticate,
  authorize(
    USER_ROLES.NURSE,
    USER_ROLES.CLINICIAN,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  validate(woundCareSchema),
  nursingController.recordWoundCare
);

/**
 * GET /api/nursing/wound-care/:patientId
 * Get wound care history
 */
router.get(
  '/wound-care/:patientId',
  authenticate,
  authorize(
    USER_ROLES.NURSE,
    USER_ROLES.ICU_NURSE,
    USER_ROLES.CLINICIAN,
    USER_ROLES.CLINICAL_OFFICER,
    USER_ROLES.PHARMACIST,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  nursingController.getWoundCareHistory
);

/**
 * POST /api/nursing/mar
 * Record medication administration
 * Body: { patient_id, prescription_id, drug_name, dose, time_administered, route, notes }
 * Roles: nurse, pharmacist
 */
router.post(
  '/mar',
  authenticate,
  authorize(
    USER_ROLES.NURSE,
    USER_ROLES.PHARMACIST,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  validate(marSchema),
  nursingController.recordMedicationAdministration
);

/**
 * GET /api/nursing/mar/:patientId
 * Get medication administration records
 * Query: ?from_date=date&to_date=date&limit=20
 */
router.get(
  '/mar/:patientId',
  authenticate,
  authorize(
    USER_ROLES.NURSE,
    USER_ROLES.ICU_NURSE,
    USER_ROLES.CLINICIAN,
    USER_ROLES.CLINICAL_OFFICER,
    USER_ROLES.PHARMACIST,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  nursingController.getMedicationAdministrationRecords
);

/**
 * POST /api/nursing/mar/:marId/verify
 * Verify medication administration
 * Roles: clinician, medical_director, pharmacist
 */
router.post(
  '/mar/:marId/verify',
  authenticate,
  authorize(
    USER_ROLES.CLINICAL_OFFICER,
    USER_ROLES.CLINICIAN,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  nursingController.verifyMedicationAdministration
);

module.exports = router;
