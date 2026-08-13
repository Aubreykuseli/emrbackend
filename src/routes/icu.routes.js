const express = require('express');
const { authenticate, authorize } = require('../middleware/auth');
const { USER_ROLES } = require('../utils/constants');
const {
  icuAdmissionSchema,
  icuAdmissionChangesSchema,
  icuObservationSchema,
  icuObservationChangesSchema,
  infusionSchema,
  infusionStopSchema,
  infusionChangesSchema,
  icuDischargeSchema,
  validate,
} = require('../utils/validators');
const icuController = require('../controllers/icu.controller');

const router = express.Router();

/**
 * ICU / HDU / Critical Care Routes
 *
 * FIX: stopInfusion (PUT /infusions/:id/stop) and dischargeFromICU
 * (POST /discharge) previously had no `validate()` middleware wired in at
 * all, so req.validated was always undefined in the controller. Also
 * added ICU_NURSE (was missing everywhere despite being exactly the role
 * this module is for) and SYSTEM_ADMIN (missing from several routes) for
 * consistency with every other clinical module's role lists.
 */

const ICU_WRITE_ROLES = [
  USER_ROLES.CLINICIAN,
  USER_ROLES.SPECIALIST,
  USER_ROLES.MEDICAL_DIRECTOR,
  USER_ROLES.SUPER_ADMIN,
  USER_ROLES.SYSTEM_ADMIN,
];

const ICU_OBSERVATION_ROLES = [
  USER_ROLES.CLINICAL_OFFICER,
  USER_ROLES.NURSE,
  USER_ROLES.ICU_NURSE,
  USER_ROLES.CLINICIAN,
  USER_ROLES.SPECIALIST,
  USER_ROLES.MEDICAL_DIRECTOR,
  USER_ROLES.SUPER_ADMIN,
  USER_ROLES.SYSTEM_ADMIN,
];

const ICU_INFUSION_ROLES = [
  USER_ROLES.NURSE,
  USER_ROLES.ICU_NURSE,
  USER_ROLES.CLINICIAN,
  USER_ROLES.SPECIALIST,
  USER_ROLES.MEDICAL_DIRECTOR,
  USER_ROLES.SUPER_ADMIN,
  USER_ROLES.SYSTEM_ADMIN,
];

// Broad read access — anyone who can see a patient's chart in a critical
// care context should be able to view ICU data, same role set as
// ICU_OBSERVATION_ROLES.
const ICU_READ_ROLES = ICU_OBSERVATION_ROLES;

/**
 * POST /api/icu/admissions
 * Admit patient to ICU/HDU (start critical-care documentation for an
 * already-admitted patient — see icu.controller.js's file header)
 */
router.post(
  '/admissions',
  authenticate,
  authorize(...ICU_WRITE_ROLES),
  validate(icuAdmissionSchema),
  icuController.admitToICU
);

/**
 * GET /api/icu/census
 * ADDED — active ICU/HDU patient list, grouped by unit type.
 */
router.get('/census', authenticate, authorize(...ICU_READ_ROLES), icuController.getICUCensus);

/**
 * GET /api/icu/admissions/changes
 * ADDED — offline delta-sync pull for the ICU census. Registered before
 * /admissions/:id below so Express doesn't try to match "changes" as an
 * :id param.
 */
router.get('/admissions/changes', authenticate, authorize(...ICU_READ_ROLES), validate(icuAdmissionChangesSchema), icuController.getICUAdmissionChanges);

/**
 * GET /api/icu/admissions/:id
 * Get ICU admission details
 */
router.get('/admissions/:id', authenticate, authorize(...ICU_READ_ROLES), icuController.getICUAdmission);

/**
 * POST /api/icu/observations
 * Record ICU observation (critical-care flowsheet entry)
 */
router.post(
  '/observations',
  authenticate,
  authorize(...ICU_OBSERVATION_ROLES),
  validate(icuObservationSchema),
  icuController.recordICUObservation
);

/**
 * GET /api/icu/observations/changes
 * ADDED — offline delta-sync pull across all admissions. Registered
 * before /observations/:admissionId for the same routing reason as
 * /admissions/changes above.
 */
router.get('/observations/changes', authenticate, authorize(...ICU_READ_ROLES), validate(icuObservationChangesSchema), icuController.getICUObservationChanges);

/**
 * GET /api/icu/observations/:admissionId
 * Get ICU observations
 * Query: ?limit=20&fromTime=<ISO datetime>
 */
router.get('/observations/:admissionId', authenticate, authorize(...ICU_READ_ROLES), icuController.getICUObservations);

/**
 * POST /api/icu/infusions
 * Record infusion/IV therapy
 */
router.post(
  '/infusions',
  authenticate,
  authorize(...ICU_INFUSION_ROLES),
  validate(infusionSchema),
  icuController.recordInfusion
);

/**
 * GET /api/icu/infusions/changes
 * ADDED — offline delta-sync pull across all admissions. Registered
 * before /infusions/:admissionId for the same routing reason as
 * /admissions/changes above.
 */
router.get('/infusions/changes', authenticate, authorize(...ICU_READ_ROLES), validate(infusionChangesSchema), icuController.getInfusionChanges);

/**
 * GET /api/icu/infusions/:admissionId
 * ADDED — list infusions (active + recently stopped) for an admission.
 */
router.get('/infusions/:admissionId', authenticate, authorize(...ICU_READ_ROLES), icuController.getInfusions);

/**
 * PUT /api/icu/infusions/:id/stop
 * Stop infusion
 */
router.put(
  '/infusions/:id/stop',
  authenticate,
  authorize(...ICU_INFUSION_ROLES),
  validate(infusionStopSchema),
  icuController.stopInfusion
);

/**
 * POST /api/icu/discharge
 * Close out an ICU critical-care episode
 */
router.post(
  '/discharge',
  authenticate,
  authorize(...ICU_WRITE_ROLES),
  validate(icuDischargeSchema),
  icuController.dischargeFromICU
);

/**
 * GET /api/icu/dashboard/:unitType
 * ICU unit dashboard — census + acuity indicators (icu | hdu)
 */
router.get('/dashboard/:unitType', authenticate, authorize(...ICU_READ_ROLES), icuController.getICUDashboard);

module.exports = router;
