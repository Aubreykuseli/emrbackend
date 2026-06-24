const express = require('express');
const { authenticate, authorize } = require('../middleware/auth');
const { validate } = require('../utils/validators');
const { USER_ROLES } = require('../utils/constants');
const adminController = require('../controllers/admin.controller');

const router = express.Router();

/**
 * Admin Routes
 * User management, role assignment, system configuration
 * All routes require authentication + authorization
 */

/**
 * GET /api/admin/users
 * List all users with pagination and filtering
 * Roles: super_admin, system_admin, medical_director
 */
router.get(
  '/users',
  authenticate,
  authorize(
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN,
    USER_ROLES.MEDICAL_DIRECTOR
  ),
  adminController.listUsers
);

/**
 * POST /api/admin/users
 * Create a new user account
 * Roles: super_admin only
 */
router.post(
  '/users',
  authenticate,
  authorize(USER_ROLES.SUPER_ADMIN),
  adminController.createUser
);

/**
 * GET /api/admin/users/:id
 * Get user details by ID
 * Roles: super_admin, system_admin, medical_director
 */
router.get(
  '/users/:id',
  authenticate,
  authorize(
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN,
    USER_ROLES.MEDICAL_DIRECTOR
  ),
  adminController.getUser
);

/**
 * PUT /api/admin/users/:id
 * Update user information
 * Roles: super_admin, system_admin (own profile), user (own profile)
 */
router.put(
  '/users/:id',
  authenticate,
  adminController.updateUser
);

/**
 * PUT /api/admin/users/:id/role
 * Update user role and department assignments
 * Roles: super_admin only
 */
router.put(
  '/users/:id/role',
  authenticate,
  authorize(USER_ROLES.SUPER_ADMIN),
  adminController.updateUserRole
);

/**
 * DELETE /api/admin/users/:id
 * Deactivate user (soft delete)
 * Roles: super_admin only
 */
router.delete(
  '/users/:id',
  authenticate,
  authorize(USER_ROLES.SUPER_ADMIN),
  adminController.deleteUser
);

/**
 * GET /api/admin/system-config
 * Get system configuration values
 * Roles: super_admin, system_admin
 */
router.get(
  '/system-config',
  authenticate,
  authorize(
    USER_ROLES.SUPER_ADMIN,
    USER_ROLES.SYSTEM_ADMIN
  ),
  adminController.getSystemConfig
);

/**
 * PUT /api/admin/system-config/:key
 * Update system configuration value
 * Roles: super_admin only
 */
router.put(
  '/system-config/:key',
  authenticate,
  authorize(USER_ROLES.SUPER_ADMIN),
  adminController.updateSystemConfig
);

module.exports = router;
