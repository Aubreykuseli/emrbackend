const express = require('express');
const { validate } = require('../utils/validators');
const {
  admissionCreateSchema,
  admissionUpdateSchema,
  admissionSearchSchema,
  admissionChangesSchema,
  admissionTransferSchema,
  admissionDischargeSchema,
  paginationSchema,
} = require('../utils/validators');
const { authenticate, authorize } = require('../middleware/auth');
const { USER_ROLES } = require('../utils/constants');
const admissionsController = require('../controllers/admissions.controller');

const router = express.Router();

/**
 * Admissions & Ward Management Routes
 * All routes require authentication
 */

/**
 * POST /api/admissions
 * Create a new admission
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
  validate(admissionCreateSchema),
  admissionsController.createAdmission
);

/**
 * GET /api/admissions
 * List/search all admissions (paginated, filterable by status/type)
 * ADDED: was missing entirely — the Admissions screen's main list calls
 * exactly this path and had nowhere to go, so it always rendered empty.
 */
router.get(
  '/',
  authenticate,
  authorize(
    USER_ROLES.CLINICIAN,
    USER_ROLES.NURSE,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  validate(admissionSearchSchema),
  admissionsController.listAdmissions
);

/**
 * GET /api/wards
 * List all active wards (for ward-selection dropdowns)
 * ADDED: was missing — Flutter's WardBedPicker calls this exact path to
 * populate the ward dropdown, but it didn't exist, so the dropdown always
 * came back empty.
 * FIX: must be registered BEFORE GET /:id below — /:id is a single-segment
 * param route and would otherwise swallow /wards as id="wards" and never
 * reach this handler (confirmed this shadowing behavior with a quick test).
 */
router.get(
  '/wards',
  authenticate,
  authorize(
    USER_ROLES.CLINICIAN,
    USER_ROLES.NURSE,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  admissionsController.getAllWards
);

/**
 * GET /api/admissions/changes
 * Delta pull for the offline sync engine — must be registered before
 * GET /:id below for the same single-segment-shadowing reason documented
 * on GET /wards above.
 */
router.get(
  '/changes',
  authenticate,
  authorize(
    USER_ROLES.CLINICIAN,
    USER_ROLES.NURSE,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  validate(admissionChangesSchema),
  admissionsController.getAdmissionChanges
);

/**
 * GET /api/admissions/:id
 * Get admission by ID
 */
router.get(
  '/:id',
  authenticate,
  authorize(
    USER_ROLES.CLINICIAN,
    USER_ROLES.NURSE,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  admissionsController.getAdmission
);

/**
 * GET /api/admissions/patient/:patientId
 * Get all admissions for a patient
 */
router.get(
  '/patient/:patientId',
  authenticate,
  validate(paginationSchema),
  authorize(
    USER_ROLES.CLINICIAN,
    USER_ROLES.NURSE,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  admissionsController.getPatientAdmissions
);

/**
 * PUT /api/admissions/:id
 * Update admission information
 */
router.put(
  '/:id',
  authenticate,
  validate(admissionUpdateSchema),
  authorize(
    USER_ROLES.CLINICIAN,
    USER_ROLES.NURSE,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  admissionsController.updateAdmission
);

/**
 * POST /api/admissions/:id/transfer
 * Transfer patient to another ward
 * FIX: this route never ran `validate(admissionTransferSchema)`, so
 * `transferPatient`'s `req.validated` destructure always threw and every
 * transfer request 500'd before reaching the database.
 */
router.post(
  '/:id/transfer',
  authenticate,
  authorize(
    USER_ROLES.CLINICIAN,
    USER_ROLES.NURSE,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  validate(admissionTransferSchema),
  admissionsController.transferPatient
);

/**
 * POST /api/admissions/:id/discharge
 * Discharge patient from ward
 * FIX: same missing-validate bug as /transfer above — dischargePatient's
 * req.validated destructure always threw a 500 with no schema wired in.
 */
router.post(
  '/:id/discharge',
  authenticate,
  authorize(
    USER_ROLES.CLINICIAN,
    USER_ROLES.NURSE,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  validate(admissionDischargeSchema),
  admissionsController.dischargePatient
);

/**
 * GET /api/wards/:wardId/beds
 * Get available beds in a ward
 */
router.get(
  '/wards/:wardId/beds',
  authenticate,
  authorize(
    USER_ROLES.CLINICIAN,
    USER_ROLES.NURSE,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  admissionsController.getWardBeds
);

/**
 * GET /api/wards/:wardId/occupancy
 * Get ward occupancy status
 */
router.get(
  '/wards/:wardId/occupancy',
  authenticate,
  authorize(
    USER_ROLES.CLINICIAN,
    USER_ROLES.NURSE,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  admissionsController.getWardOccupancy
);

module.exports = router;
