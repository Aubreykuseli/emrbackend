const express = require('express');
const { authenticate, authorize } = require('../middleware/auth');
const { USER_ROLES } = require('../utils/constants');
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
 * Roles: Any authenticated user (anyone can report)
 */
router.post(
  '/',
  authenticate,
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
 * Roles: Authenticated users
 */
router.get(
  '/:id',
  authenticate,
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
