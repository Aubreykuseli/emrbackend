const express = require('express');
const { authenticate, authorize } = require('../middleware/auth');
const { USER_ROLES, ALL_STAFF_ROLES } = require('../utils/constants');
const { validate, incidentSchema, incidentReviewSchema, incidentCloseSchema } = require('../utils/validators');
const incidentsController = require('../controllers/incidents.controller');

const router = express.Router();

/**
 * Incidents Routes
 * Clinical incident reporting, tracking, and governance
 * All routes require authentication
 */

/**
 * POST /api/incidents
 * Report a new clinical incident
 * Roles: any authenticated staff member (anyone can report) — explicit
 * ALL_STAFF_ROLES allow-list rather than bare `authenticate`, so a future
 * non-staff role (e.g. a Phase 10 patient-portal login) doesn't silently
 * inherit incident-reporting access just by having a valid token.
 */
router.post(
  '/',
  authenticate,
  authorize(...ALL_STAFF_ROLES),
  // FIX (incidents screen build-out): this route had no validate() call
  // at all, so req.validated was always undefined and reportIncident
  // crashed on every submission regardless of the ALL_STAFF_ROLES/
  // req.user.userId fixes already present in the controller.
  validate(incidentSchema),
  incidentsController.reportIncident
);

/**
 * GET /api/incidents
 * List incidents with filtering (patient, type, severity, status, date range)
 * Roles: super_admin, system_admin, medical_director, governance_officer
 */
router.get(
  '/',
  authenticate,
  authorize(
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.GOVERNANCE_OFFICER
  ),
  incidentsController.listIncidents
);

/**
 * GET /api/incidents/:id
 * Get incident details by ID
 * Roles: super_admin, system_admin, medical_director, governance_officer
 * FIX (RBAC audit): had no authorize() — any authenticated user could pull
 * any incident report by ID even though the list endpoint right above it
 * is locked to governance/admin roles. Matched to the same role list.
 * NOTE: this does not let a reporter view their own submitted incident —
 * that would need an ownership check in the controller if desired.
 */
router.get(
  '/:id',
  authenticate,
  authorize(
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.GOVERNANCE_OFFICER
  ),
  incidentsController.getIncident
);

/**
 * PUT /api/incidents/:id/review
 * Review and update incident (status, notes, root cause, corrective action)
 * Roles: super_admin, system_admin, medical_director, governance_officer
 */
router.put(
  '/:id/review',
  authenticate,
  authorize(
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.GOVERNANCE_OFFICER
  ),
  // FIX (incidents screen build-out): same missing-validate() bug as the
  // POST route above — req.validated was undefined so reviewIncident
  // crashed unconditionally.
  validate(incidentReviewSchema),
  incidentsController.reviewIncident
);

/**
 * PUT /api/incidents/:id/close
 * Close incident and mark as resolved
 * Roles: super_admin, system_admin, medical_director, governance_officer
 */
router.put(
  '/:id/close',
  authenticate,
  authorize(
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN,
    USER_ROLES.MEDICAL_DIRECTOR,
    USER_ROLES.GOVERNANCE_OFFICER
  ),
  // FIX (incidents screen build-out): same missing-validate() bug —
  // this route also had req.validated undefined, so closeIncident
  // crashed unconditionally.
  validate(incidentCloseSchema),
  incidentsController.closeIncident
);

/**
 * GET /api/incidents/reports/summary
 * Generate incident summary report by type, severity, status
 * Roles: super_admin, system_admin, governance_officer, data_manager
 */
router.get(
  '/reports/summary',
  authenticate,
  authorize(
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN,
    USER_ROLES.GOVERNANCE_OFFICER,
    USER_ROLES.DATA_MANAGER
  ),
  incidentsController.getIncidentSummary
);

module.exports = router;
