const express = require('express');
const { authenticate, authorize } = require('../middleware/auth');
const { USER_ROLES } = require('../utils/constants');
const {
  icuAdmissionSchema,
  icuObservationSchema,
  infusionSchema,
  validate,
} = require('../utils/validators');
const icuController = require('../controllers/icu.controller');

const router = express.Router();

/**
 * ICU / HDU / Critical Care Routes
 * M13: ICU module
 */

/**
 * POST /api/icu/admissions
 * Admit patient to ICU/HDU
 * Body: { patient_id, unit_type, acuity_level, indication }
 * Roles: clinician, medical_director, super_admin
 */
router.post(
  '/admissions',
  authenticate,
  authorize(
    USER_ROLES.CLINICIAN,
    USER_ROLES.SPECIALIST,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  validate(icuAdmissionSchema),
  icuController.admitToICU
);

/**
 * GET /api/icu/admissions/:id
 * Get ICU admission details
 */
router.get(
  '/admissions/:id',
  authenticate,
  icuController.getICUAdmission
);

/**
 * POST /api/icu/observations
 * Record ICU observation with EWS calculation
 * Body: { icu_admission_id, observation_data }
 * Roles: clinical_officer, nurse, clinician
 */
router.post(
  '/observations',
  authenticate,
  authorize(
    USER_ROLES.CLINICAL_OFFICER,
    USER_ROLES.NURSE,
    USER_ROLES.CLINICIAN,
    USER_ROLES.SUPER_ADMIN
  ),
  validate(icuObservationSchema),
  icuController.recordICUObservation
);

/**
 * GET /api/icu/observations/:admissionId
 * Get ICU observations
 * Query: ?limit=20&from_time=time
 */
router.get(
  '/observations/:admissionId',
  authenticate,
  icuController.getICUObservations
);

/**
 * POST /api/icu/infusions
 * Record infusion/IV therapy
 * Body: { icu_admission_id, drug_name, concentration, rate, route, indication }
 * Roles: nurse, clinician
 */
router.post(
  '/infusions',
  authenticate,
  authorize(
    USER_ROLES.NURSE,
    USER_ROLES.CLINICIAN,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  validate(infusionSchema),
  icuController.recordInfusion
);

/**
 * PUT /api/icu/infusions/:id/stop
 * Stop infusion
 * Body: { reason, end_time }
 */
router.put(
  '/infusions/:id/stop',
  authenticate,
  authorize(
    USER_ROLES.NURSE,
    USER_ROLES.CLINICIAN,
    USER_ROLES.SUPER_ADMIN
  ),
  icuController.stopInfusion
);

/**
 * POST /api/icu/discharge
 * Discharge from ICU
 * Body: { icu_admission_id, discharge_reason, disposition }
 * Roles: medical_director, clinician, super_admin
 */
router.post(
  '/discharge',
  authenticate,
  authorize(
    USER_ROLES.CLINICIAN,
    USER_ROLES.SPECIALIST,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.SUPER_ADMIN
  ),
  icuController.dischargeFromICU
);

/**
 * GET /api/icu/dashboard/:unitType
 * Get ICU dashboard stats
 * Routes: ICU, HDU, Critical_care
 */
router.get(
  '/dashboard/:unitType',
  authenticate,
  icuController.getICUDashboard
);

module.exports = router;
