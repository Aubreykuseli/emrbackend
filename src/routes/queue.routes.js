const express = require('express');
const { authenticate, authorize } = require('../middleware/auth');
const { USER_ROLES, ALL_STAFF_ROLES } = require('../utils/constants');
const {
  queueCheckInSchema,
  queueStatusUpdateSchema,
  queueChangesSchema,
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
    USER_ROLES.MEDICAL_DIRECTOR,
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
 * Roles: any authenticated staff member — every clinical/reception role
 * needs to see who's waiting in their department.
 * FIX (RBAC audit): explicit ALL_STAFF_ROLES allow-list instead of bare
 * `authenticate`.
 */
router.get(
  '/',
  authenticate,
  authorize(...ALL_STAFF_ROLES),
  queueController.getQueueByDepartment
);

/**
 * GET /api/queue/changes
 * Delta pull for the offline sync engine — must be registered before
 * GET /:id or Express would match "changes" as an :id param.
 */
router.get(
  '/changes',
  authenticate,
  authorize(
    USER_ROLES.RECEPTIONIST,
    USER_ROLES.CLINICAL_OFFICER,
    USER_ROLES.NURSE,
    USER_ROLES.CLINICIAN,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  validate(queueChangesSchema),
  queueController.getQueueChanges
);

/**
 * GET /api/queue/:id
 * Get queue entry details
 * FIX (RBAC audit): explicit ALL_STAFF_ROLES allow-list instead of bare
 * `authenticate`.
 */
router.get(
  '/:id',
  authenticate,
  authorize(...ALL_STAFF_ROLES),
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
 * FIX (RBAC audit): explicit ALL_STAFF_ROLES allow-list instead of bare
 * `authenticate`.
 */
router.get(
  '/stats/:deptId',
  authenticate,
  authorize(...ALL_STAFF_ROLES),
  queueController.getQueueStats
);

module.exports = router;
