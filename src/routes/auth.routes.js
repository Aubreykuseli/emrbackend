const express = require('express');
const multer = require('multer');
const { validate } = require('../utils/validators');
const {
  loginSchema,
  refreshTokenSchema,
  changePasswordSchema,
  profileUpdateSchema,
  mfaVerifySchema,
  mfaValidateSchema,
  mfaDisableSchema,
  forgotPasswordSchema,
  verifyForgotPasswordOtpSchema,
  resetPasswordWithOtpSchema,
} = require('../utils/validators');
const { authenticate } = require('../middleware/auth');
const { loginRateLimit } = require('../middleware/rateLimiter');
const authController = require('../controllers/auth.controller');

const upload = multer({ storage: multer.memoryStorage(), limits: { fileSize: 10 * 1024 * 1024 } });

const router = express.Router();

/**
 * Authentication Routes
 */

// POST /api/auth/register removed — self-service signup is disabled.
// Accounts are now created exclusively by admins via POST /api/admin/users
// (super_admin only — see admin.routes.js / admin.controller.js createUser).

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
 * PUT /api/auth/profile
 * Update current user's profile information
 */
router.put(
  '/profile',
  authenticate,
  validate(profileUpdateSchema),
  authController.updateProfile
);

/**
 * POST /api/auth/profile/photo
 * Upload current user's profile photo
 */
router.post(
  '/profile/photo',
  authenticate,
  upload.single('photo'),
  authController.uploadProfilePhoto
);

/**
 * MFA Routes (Multi-Factor Authentication)
 * FIX (2FA build-out): none of these had a validate() schema wired in —
 * req.validated was always undefined, so every one of these endpoints
 * crashed before reaching any real logic. /mfa/validate is also now
 * rate-limited the same as /login, since it's a second unauthenticated
 * entry point that accepts a short numeric code.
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
  validate(mfaVerifySchema),
  require('../controllers/mfa.controller').verifyMFA
);

/**
 * POST /api/auth/mfa/validate
 * Second step of login for an MFA-enabled account — takes the
 * mfa_pending token issued by login() plus a TOTP or backup code.
 * Public endpoint (used after initial login, before real tokens exist).
 */
router.post(
  '/mfa/validate',
  loginRateLimit,
  validate(mfaValidateSchema),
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
  validate(mfaDisableSchema),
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

/**
 * Forgot Password (email OTP)
 * ADDED: self-service reset, verified the same way login's MFA step
 * verifies a code. All three are public (no `authenticate`) since the
 * whole point is recovering access without being logged in, and all
 * three are rate-limited the same as /login since each accepts either an
 * email or a short numeric code from an unauthenticated caller.
 */

/**
 * POST /api/auth/forgot-password
 * Body: { email }
 */
router.post(
  '/forgot-password',
  loginRateLimit,
  validate(forgotPasswordSchema),
  authController.forgotPassword
);

/**
 * POST /api/auth/forgot-password/verify
 * Body: { email, otp }
 */
router.post(
  '/forgot-password/verify',
  loginRateLimit,
  validate(verifyForgotPasswordOtpSchema),
  authController.verifyForgotPasswordOtp
);

/**
 * POST /api/auth/forgot-password/reset
 * Body: { resetToken, newPassword, confirmPassword }
 */
router.post(
  '/forgot-password/reset',
  loginRateLimit,
  validate(resetPasswordWithOtpSchema),
  authController.resetPasswordWithOtp
);

module.exports = router;
