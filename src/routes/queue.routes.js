const express = require('express');
const { authenticate, authorize } = require('../middleware/auth');
const { USER_ROLES } = require('../utils/constants');
const {
  queueCheckInSchema,
  queueStatusUpdateSchema,
  validate,
} = require('../utils/validators');
const queueController = require('../controllers/queue.controller');

const router = express.Router();

/**
 * Queue Management Routes
 * Patient queue tracking and status updates
 */

/**
 * POST /api/queue/checkin
 * Check in patient to department queue
 * Body: { appointment_id, department_id }
 * Roles: receptionist, clinical_officer, nurse, clinician
 */
router.post(
  '/checkin',
  authenticate,
  authorize(
    USER_ROLES.RECEPTIONIST,
    USER_ROLES.CLINICAL_OFFICER,
    USER_ROLES.NURSE,
    USER_ROLES.CLINICIAN,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  validate(queueCheckInSchema),
  queueController.checkInPatient
);

/**
 * GET /api/queue
 * Get department queue
 * Query: ?dept=dept_id&status=waiting,called,in_consultation
 * Roles: Authenticated
 */
router.get(
  '/',
  authenticate,
  queueController.getQueueByDepartment
);

/**
 * GET /api/queue/:id
 * Get queue entry details
 */
router.get(
  '/:id',
  authenticate,
  queueController.getQueueEntry
);

/**
 * PUT /api/queue/:id/call
 * Call next patient
 * Roles: receptionist, clinical_officer, nurse
 */
router.put(
  '/:id/call',
  authenticate,
  authorize(
    USER_ROLES.RECEPTIONIST,
    USER_ROLES.CLINICAL_OFFICER,
    USER_ROLES.NURSE,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  queueController.callPatient
);

/**
 * PUT /api/queue/:id/status
 * Update queue status
 * Body: { status, notes }
 * Roles: clinical_officer, nurse, clinician
 */
router.put(
  '/:id/status',
  authenticate,
  authorize(
    USER_ROLES.CLINICAL_OFFICER,
    USER_ROLES.NURSE,
    USER_ROLES.CLINICIAN,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  validate(queueStatusUpdateSchema),
  queueController.updateQueueStatus
);

/**
 * GET /api/queue/stats/:deptId
 * Get queue statistics
 */
router.get(
  '/stats/:deptId',
  authenticate,
  queueController.getQueueStats
);

module.exports = router;
