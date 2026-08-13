const express = require('express');
const { validate } = require('../utils/validators');
const {
  labOrderCreateSchema,
  labOrderStatusUpdateSchema,
  labResultCreateSchema,
  labOrderSearchSchema,
  labResultSearchSchema,
  labOrderChangesSchema,
  paginationSchema,
} = require('../utils/validators');
const { authenticate, authorize } = require('../middleware/auth');
const { USER_ROLES } = require('../utils/constants');
const labController = require('../controllers/lab.controller');

// FIX (RBAC audit): almost every GET/PUT below had no authorize() at all —
// any authenticated role could read or (via PUT /orders/:id, with zero role
// check) modify lab orders and results for any patient.
const LAB_ORDER_ROLES = [
  USER_ROLES.CLINICIAN,
  USER_ROLES.CLINICAL_OFFICER,
  USER_ROLES.SPECIALIST,
  USER_ROLES.NURSE,
  USER_ROLES.LAB_SCIENTIST,
  USER_ROLES.MEDICAL_DIRECTOR,
  USER_ROLES.SUPER_ADMIN,
  USER_ROLES.SYSTEM_ADMIN,
];
const LAB_RESULT_ROLES = [
  USER_ROLES.CLINICIAN,
  USER_ROLES.CLINICAL_OFFICER,
  USER_ROLES.SPECIALIST,
  USER_ROLES.NURSE,
  USER_ROLES.LAB_SCIENTIST,
  USER_ROLES.MEDICAL_DIRECTOR,
  USER_ROLES.SUPER_ADMIN,
  USER_ROLES.SYSTEM_ADMIN,
];

const router = express.Router();

/**
 * Lab Orders & Results Routes
 * All routes require authentication
 */

/**
 * GET /api/lab/orders
 * List/search all lab orders (paginated, filterable, sortable)
 * ADDED: was missing entirely — the Laboratory screen's main list calls
 * exactly this path and had nowhere to go before this.
 */
router.get(
  '/orders',
  authenticate,
  authorize(...LAB_ORDER_ROLES),
  validate(labOrderSearchSchema),
  labController.listLabOrders
);

/**
 * GET /api/lab/orders/changes
 * Delta pull for the offline sync engine — must be registered before
 * GET /orders/:id below, same reasoning as GET /encounters/changes.
 */
router.get(
  '/orders/changes',
  authenticate,
  authorize(...LAB_ORDER_ROLES),
  validate(labOrderChangesSchema),
  labController.getLabOrderChanges
);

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
  authorize(...LAB_ORDER_ROLES),
  labController.getLabOrder
);

/**
 * GET /api/lab/orders/patient/:patientId
 * Get all lab orders for a patient
 */
router.get(
  '/orders/patient/:patientId',
  authenticate,
  authorize(...LAB_ORDER_ROLES),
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
  authorize(...LAB_ORDER_ROLES),
  validate(labOrderStatusUpdateSchema),
  labController.updateLabOrder
);

/**
 * GET /api/lab/results
 * List/search all lab results (paginated, filterable, sortable)
 * ADDED: results were only ever viewable nested under their order before
 * this — the new standalone Lab Results screen calls this path directly.
 * Registered before POST /results and GET /results/:id, same reasoning
 * as GET /orders vs POST /orders/GET /orders/:id above.
 */
router.get(
  '/results',
  authenticate,
  authorize(...LAB_RESULT_ROLES),
  validate(labResultSearchSchema),
  labController.listLabResults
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
  authorize(...LAB_RESULT_ROLES),
  labController.getLabResult
);

/**
 * GET /api/lab/results/order/:orderId
 * Get results for a specific order
 */
router.get(
  '/results/order/:orderId',
  authenticate,
  authorize(...LAB_RESULT_ROLES),
  labController.getOrderResults
);

/**
 * GET /api/lab/results/patient/:patientId
 * Get all lab results for a patient
 */
router.get(
  '/results/patient/:patientId',
  authenticate,
  authorize(...LAB_RESULT_ROLES),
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
