const express = require('express');
const { authenticate, authorize, authorizeSelfOrRoles } = require('../middleware/auth');
const { validate } = require('../utils/validators');
const {
  userCreateSchema,
  userUpdateSchema,
  userRoleUpdateSchema,
  userListQuerySchema,
  userPasswordResetSchema,
  systemConfigUpdateSchema,
} = require('../utils/validators');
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
  validate(userListQuerySchema),
  adminController.listUsers
);

/**
 * POST /api/admin/users
 * Create a new user account
 * Roles: super_admin, system_admin
 */
router.post(
  '/users',
  authenticate,
  authorize(USER_ROLES.SUPER_ADMIN, USER_ROLES.SYSTEM_ADMIN), // FIX: system_admin can also create users
  validate(userCreateSchema),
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
 * Roles: super_admin, system_admin (any user); everyone else: own profile only
 *
 * FIX (RBAC audit): route previously had `authenticate` only, no
 * route-level role/ownership check — the ownership+role restriction
 * lived solely in adminController.updateUser. authorizeSelfOrRoles adds
 * the same check explicitly at the route layer as defense-in-depth, so
 * the access policy is visible here like every other route in this file
 * and doesn't depend on the controller never regressing.
 */
router.put(
  '/users/:id',
  authenticate,
  authorizeSelfOrRoles('id', [USER_ROLES.SUPER_ADMIN, USER_ROLES.SYSTEM_ADMIN]),
  validate(userUpdateSchema),
  adminController.updateUser
);

/**
 * PUT /api/admin/users/:id/role
 * Update user role and department assignments
 * Roles: super_admin, system_admin
 */
router.put(
  '/users/:id/role',
  authenticate,
  authorize(USER_ROLES.SUPER_ADMIN, USER_ROLES.SYSTEM_ADMIN), // FIX: system_admin can also assign roles
  validate(userRoleUpdateSchema),
  adminController.updateUserRole
);

/**
 * PUT /api/admin/users/:id/password
 * Admin-driven password reset for a user
 * Roles: super_admin, system_admin
 */
router.put(
  '/users/:id/password',
  authenticate,
  authorize(USER_ROLES.SUPER_ADMIN, USER_ROLES.SYSTEM_ADMIN),
  validate(userPasswordResetSchema),
  adminController.resetUserPassword
);

/**
 * DELETE /api/admin/users/:id
 * Deactivate user (soft delete)
 * Roles: super_admin, system_admin
 */
router.delete(
  '/users/:id',
  authenticate,
  authorize(USER_ROLES.SUPER_ADMIN, USER_ROLES.SYSTEM_ADMIN), // FIX: system_admin can also deactivate users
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
  validate(systemConfigUpdateSchema),
  adminController.updateSystemConfig
);

module.exports = router;
