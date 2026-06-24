const express = require('express');
const { validate } = require('../utils/validators');
const {
  loginSchema,
  registerSchema,
  refreshTokenSchema,
  changePasswordSchema,
} = require('../utils/validators');
const { authenticate } = require('../middleware/auth');
const { loginRateLimit } = require('../middleware/rateLimiter');
const authController = require('../controllers/auth.controller');

const router = express.Router();

/**
 * Authentication Routes
 */

/**
 * POST /api/auth/register
 * Register a new user
 * Public endpoint
 */
router.post(
  '/register',
  validate(registerSchema),
  authController.register
);

/**
 * POST /api/auth/login
 * Authenticate user and return tokens
 * Rate limited: 5 attempts per 15 minutes
 * Public endpoint
 */
router.post(
  '/login',
  loginRateLimit,
  validate(loginSchema),
  authController.login
);

/**
 * POST /api/auth/refresh
 * Refresh access token using refresh token
 * Public endpoint
 */
router.post(
  '/refresh',
  validate(refreshTokenSchema),
  authController.refreshToken
);

/**
 * POST /api/auth/logout
 * Logout current user
 * Protected endpoint
 */
router.post(
  '/logout',
  authenticate,
  authController.logout
);

/**
 * GET /api/auth/me
 * Get current user profile
 * Protected endpoint
 */
router.get(
  '/me',
  authenticate,
  authController.getCurrentUser
);

/**
 * POST /api/auth/change-password
 * Change current user password
 * Protected endpoint
 */
router.post(
  '/change-password',
  authenticate,
  validate(changePasswordSchema),
  authController.changePassword
);

/**
 * MFA Routes (Multi-Factor Authentication)
 */

/**
 * POST /api/auth/mfa/setup
 * Generate TOTP secret and QR code
 * Protected endpoint
 */
router.post(
  '/mfa/setup',
  authenticate,
  require('../controllers/mfa.controller').setupMFA
);

/**
 * POST /api/auth/mfa/verify
 * Verify TOTP token and activate MFA
 * Protected endpoint
 */
router.post(
  '/mfa/verify',
  authenticate,
  require('../controllers/mfa.controller').verifyMFA
);

/**
 * POST /api/auth/mfa/validate
 * Validate TOTP token during login
 * Public endpoint (used after initial login)
 */
router.post(
  '/mfa/validate',
  require('../controllers/mfa.controller').validateMFAToken
);

/**
 * POST /api/auth/mfa/disable
 * Disable MFA for current user
 * Protected endpoint
 */
router.post(
  '/mfa/disable',
  authenticate,
  require('../controllers/mfa.controller').disableMFA
);

/**
 * GET /api/auth/mfa/status
 * Check MFA status for current user
 * Protected endpoint
 */
router.get(
  '/mfa/status',
  authenticate,
  require('../controllers/mfa.controller').getMFAStatus
);

module.exports = router;
