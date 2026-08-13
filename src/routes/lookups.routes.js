const express = require('express');
const { authenticate, authorize } = require('../middleware/auth');
const { ALL_STAFF_ROLES } = require('../utils/constants');
const lookupsController = require('../controllers/lookups.controller');

const router = express.Router();

/**
 * Lookup Routes
 *
 * Backs the searchable dropdown / autocomplete pickers in the frontend
 * (department picker, clinician picker) so users never have to manually
 * type or paste a UUID. Open to any authenticated staff member — reception,
 * nursing, and clinical staff all need to look up departments/clinicians
 * when booking appointments or checking patients into a queue.
 *
 * FIX (RBAC audit): switched from bare `authenticate` to an explicit
 * ALL_STAFF_ROLES allow-list, so this stays "any staff" on purpose
 * rather than "any valid token" — a future non-staff role wouldn't
 * silently get access.
 */

/**
 * GET /api/lookups/departments
 * Query: search, limit
 */
router.get('/departments', authenticate, authorize(...ALL_STAFF_ROLES), lookupsController.searchDepartments);

/**
 * GET /api/lookups/clinicians
 * Query: search, departmentId, limit
 */
router.get('/clinicians', authenticate, authorize(...ALL_STAFF_ROLES), lookupsController.searchClinicians);

module.exports = router;
