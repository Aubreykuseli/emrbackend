const express = require('express');
const { validate } = require('../utils/validators');
const {
  admissionCreateSchema,
  admissionUpdateSchema,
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
 * GET /api/admissions/:id
 * Get admission by ID
 */
router.get(
  '/:id',
  authenticate,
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
  admissionsController.updateAdmission
);

/**
 * POST /api/admissions/:id/transfer
 * Transfer patient to another ward
 */
router.post(
  '/:id/transfer',
  authenticate,
  admissionsController.transferPatient
);

/**
 * POST /api/admissions/:id/discharge
 * Discharge patient from ward
 */
router.post(
  '/:id/discharge',
  authenticate,
  admissionsController.dischargePatient
);

/**
 * GET /api/wards/:wardId/beds
 * Get available beds in a ward
 */
router.get(
  '/wards/:wardId/beds',
  authenticate,
  admissionsController.getWardBeds
);

/**
 * GET /api/wards/:wardId/occupancy
 * Get ward occupancy status
 */
router.get(
  '/wards/:wardId/occupancy',
  authenticate,
  admissionsController.getWardOccupancy
);

module.exports = router;
