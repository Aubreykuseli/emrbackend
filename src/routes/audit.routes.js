const express = require('express');
const { authenticate, authorize } = require('../middleware/auth');
const { USER_ROLES } = require('../utils/constants');
const auditController = require('../controllers/audit.controller');

const router = express.Router();

/**
 * Audit Routes
 * Query audit logs, compliance reporting, security review
 * All routes require authentication + authorization
 */

/**
 * GET /api/audit/logs
 * Query audit logs with filters (user, action, table, date range)
 * Roles: super_admin, system_admin, medical_director, governance_officer, data_manager
 */
router.get(
  '/logs',
  authenticate,
  authorize(
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.GOVERNANCE_OFFICER,
    USER_ROLES.DATA_MANAGER
  ),
  auditController.queryAuditLogs
);

/**
 * GET /api/audit/logs/:patientId
 * Get complete audit trail for a specific patient
 * Roles: super_admin, system_admin, medical_director, governance_officer, data_manager
 */
router.get(
  '/logs/:patientId',
  authenticate,
  authorize(
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.GOVERNANCE_OFFICER,
    USER_ROLES.DATA_MANAGER
  ),
  auditController.getPatientAuditTrail
);

/**
 * GET /api/audit/login-attempts
 * Get login attempts for security review
 * Roles: super_admin, system_admin, governance_officer
 */
router.get(
  '/login-attempts',
  authenticate,
  authorize(
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN,
    USER_ROLES.GOVERNANCE_OFFICER
  ),
  auditController.getLoginAttempts
);

/**
 * GET /api/audit/reports/user-activity
 * Generate user activity report
 * Roles: super_admin, system_admin, data_manager
 */
router.get(
  '/reports/user-activity',
  authenticate,
  authorize(
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN,
    USER_ROLES.DATA_MANAGER
  ),
  auditController.getUserActivityReport
);

/**
 * GET /api/audit/reports/data-modifications
 * Report on data modifications by table
 * Roles: super_admin, system_admin, governance_officer, data_manager
 */
router.get(
  '/reports/data-modifications',
  authenticate,
  authorize(
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN,
    USER_ROLES.GOVERNANCE_OFFICER,
    USER_ROLES.DATA_MANAGER
  ),
  auditController.getDataModificationReport
);

/**
 * GET /api/audit/compliance-summary
 * Generate compliance summary (audit events, logins, incidents, downtime)
 * Roles: super_admin, system_admin, governance_officer
 */
router.get(
  '/compliance-summary',
  authenticate,
  authorize(
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN,
    USER_ROLES.GOVERNANCE_OFFICER
  ),
  auditController.getComplianceSummary
);

module.exports = router;
