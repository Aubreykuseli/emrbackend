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

/**
 * GET /api/audit/reports/system-overview
 * Full whole-system report: KPIs, per-module stat cards (one entry per
 * sidebar module — patients, appointments, admissions, emergency,
 * encounters, vitals, clinical notes, laboratory, lab results,
 * prescriptions, nursing, imaging, pharmacy, billing, ICU, dialysis,
 * theatre, incidents, admin/users, audit, interop), role/status/payer
 * distributions for pie charts, and 7-day trends for line/bar charts.
 * This backs the Reports screen. Live snapshot — not date-filtered.
 * Roles: mirrors RolePermissions.canAccessReportsModule in the app
 * (admin/governance/clinical roles plus pharmacist, billing officer,
 * receptionist, lab scientist, radiologist, radiographer).
 */
router.get(
  '/reports/system-overview',
  authenticate,
  authorize(
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.GOVERNANCE_OFFICER,
    USER_ROLES.DATA_MANAGER,
    USER_ROLES.CLINICIAN,
    USER_ROLES.CLINICAL_OFFICER,
    USER_ROLES.SPECIALIST,
    USER_ROLES.SURGEON,
    USER_ROLES.ANESTHETIST,
    USER_ROLES.SURGICAL_COORDINATOR,
    USER_ROLES.NURSE,
    USER_ROLES.ICU_NURSE,
    USER_ROLES.PHARMACIST,
    USER_ROLES.BILLING_OFFICER,
    USER_ROLES.RECEPTIONIST,
    USER_ROLES.LAB_SCIENTIST,
    USER_ROLES.RADIOLOGIST,
    USER_ROLES.RADIOGRAPHER
  ),
  auditController.getSystemOverview
);

module.exports = router;
