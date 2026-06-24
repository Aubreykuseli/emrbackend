const express = require('express');
const { validate } = require('../utils/validators');
const {
  labOrderCreateSchema,
  labResultCreateSchema,
  paginationSchema,
} = require('../utils/validators');
const { authenticate, authorize } = require('../middleware/auth');
const { USER_ROLES } = require('../utils/constants');
const labController = require('../controllers/lab.controller');

const router = express.Router();

/**
 * Lab Orders & Results Routes
 * All routes require authentication
 */

/**
 * POST /api/lab/orders
 * Create a new lab order
 * Allowed roles: clinician, nurse, medical_director, admin
 */
router.post(
  '/orders',
  authenticate,
  authorize(
    USER_ROLES.CLINICIAN,
    USER_ROLES.NURSE,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  validate(labOrderCreateSchema),
  labController.createLabOrder
);

/**
 * GET /api/lab/orders/:id
 * Get lab order by ID
 */
router.get(
  '/orders/:id',
  authenticate,
  labController.getLabOrder
);

/**
 * GET /api/lab/orders/patient/:patientId
 * Get all lab orders for a patient
 */
router.get(
  '/orders/patient/:patientId',
  authenticate,
  validate(paginationSchema),
  labController.getPatientLabOrders
);

/**
 * PUT /api/lab/orders/:id
 * Update lab order status
 */
router.put(
  '/orders/:id',
  authenticate,
  labController.updateLabOrder
);

/**
 * POST /api/lab/results
 * Enter lab results
 * Allowed roles: lab_scientist, medical_director, admin
 */
router.post(
  '/results',
  authenticate,
  authorize(
    USER_ROLES.LAB_SCIENTIST,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  validate(labResultCreateSchema),
  labController.createLabResult
);

/**
 * GET /api/lab/results/:id
 * Get lab result by ID
 */
router.get(
  '/results/:id',
  authenticate,
  labController.getLabResult
);

/**
 * GET /api/lab/results/order/:orderId
 * Get results for a specific order
 */
router.get(
  '/results/order/:orderId',
  authenticate,
  labController.getOrderResults
);

/**
 * GET /api/lab/results/patient/:patientId
 * Get all lab results for a patient
 */
router.get(
  '/results/patient/:patientId',
  authenticate,
  validate(paginationSchema),
  labController.getPatientLabResults
);

/**
 * POST /api/lab/results/:id/verify
 * Verify lab result
 */
router.post(
  '/results/:id/verify',
  authenticate,
  authorize(
    USER_ROLES.LAB_SCIENTIST,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  labController.verifyLabResult
);

module.exports = router;
