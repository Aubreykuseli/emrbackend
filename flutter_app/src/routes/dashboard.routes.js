const express = require('express');
const { authenticate } = require('../middleware/auth');
const { ALL_STAFF_ROLES } = require('../utils/constants');
const { authorize } = require('../middleware/auth');
const dashboardController = require('../controllers/dashboard.controller');

const router = express.Router();

/**
 * GET /api/dashboard/summary
 * Role-scoped home-screen stats, insight cards, charts, and recent
 * activity. Open to any authenticated staff role — the content itself
 * is filtered by req.user.role inside the controller, mirroring the
 * home_screen.dart RBAC groups (admin/governance, clinical, pharmacist,
 * billing, default).
 */
router.get(
  '/summary',
  authenticate,
  authorize(...ALL_STAFF_ROLES),
  dashboardController.getSummary
);

module.exports = router;
