const jwt = require('jsonwebtoken');
const { AuthenticationError } = require('./errors');

/**
 * JWT Token Utilities
 * Handles token generation, verification, and refresh
 */

/**
 * Generate access token
 */
const generateAccessToken = (payload) => {
  const secret = process.env.JWT_SECRET;
  const expiresIn = process.env.JWT_ACCESS_EXPIRE || '15m';

  if (!secret) {
    throw new Error('JWT_SECRET is not configured');
  }

  return jwt.sign(payload, secret, { expiresIn });
};

/**
 * Generate refresh token
 */
const generateRefreshToken = (payload) => {
  const secret = process.env.JWT_REFRESH_SECRET;
  const expiresIn = process.env.JWT_REFRESH_EXPIRE || '7d';

  if (!secret) {
    throw new Error('JWT_REFRESH_SECRET is not configured');
  }

  return jwt.sign(payload, secret, { expiresIn });
};

/**
 * Generate token pair (access + refresh)
 */
const generateTokenPair = (userId, email, role, departmentId = null) => {
  const payload = {
    userId,
    email,
    role,
    departmentId,
    iat: Math.floor(Date.now() / 1000),
  };

  return {
    accessToken: generateAccessToken(payload),
    refreshToken: generateRefreshToken(payload),
  };
};

/**
 * ADDED (2FA build-out): short-lived token issued by login() when a user's
 * password is correct but MFA is still required, and consumed by
 * mfa.controller.js's validateMFAToken to actually finish authenticating.
 *
 * This exists because login() previously issued full, immediately-usable
 * access/refresh tokens *regardless* of mfa_enabled — the MFA check was
 * enforced only by the Flutter client choosing to show a verification
 * screen before treating the session as authenticated, while a valid
 * token pair had already been generated and stored. Any direct API call,
 * or a modified/different client, could skip the prompt entirely and use
 * the real tokens immediately. A distinct, narrowly-scoped, 5-minute
 * token that is NOT accepted by `authenticate` (see middleware/auth.js —
 * it calls verifyAccessToken, not this) closes that gap: nothing is
 * usable against a protected route until the second factor is verified.
 */
const generateMfaPendingToken = (userId) => {
  const secret = process.env.JWT_SECRET;
  if (!secret) {
    throw new Error('JWT_SECRET is not configured');
  }
  return jwt.sign({ userId, type: 'mfa_pending' }, secret, { expiresIn: '5m' });
};

/**
 * Verifies an MFA-pending token and returns the userId it was issued
 * for. Throws AuthenticationError on anything invalid/expired/wrong-type
 * — including a normal access token being passed here by mistake, since
 * it won't have `type: 'mfa_pending'`.
 */
const verifyMfaPendingToken = (token) => {
  const secret = process.env.JWT_SECRET;
  if (!secret) {
    throw new Error('JWT_SECRET is not configured');
  }
  let decoded;
  try {
    decoded = jwt.verify(token, secret);
  } catch (error) {
    if (error.name === 'TokenExpiredError') {
      throw new AuthenticationError('MFA session expired. Please log in again.');
    }
    throw new AuthenticationError('Invalid MFA session. Please log in again.');
  }
  if (decoded.type !== 'mfa_pending' || !decoded.userId) {
    throw new AuthenticationError('Invalid MFA session. Please log in again.');
  }
  return decoded.userId;
};

/**
 * ADDED (forgot-password OTP build-out): short-lived token issued by
 * verifyForgotPasswordOtp after the emailed code checks out, and consumed
 * by resetPasswordWithOtp to actually set the new password. Exactly the
 * same shape/purpose as generateMfaPendingToken above — the OTP alone
 * proves the person controls the email inbox, but nothing should be able
 * to change the password just by re-sending the same OTP value to a
 * different endpoint; this narrowly-scoped, 10-minute token (matching the
 * OTP's own expiry) is the actual thing resetPasswordWithOtp checks.
 */
const generatePasswordResetToken = (userId) => {
  const secret = process.env.JWT_SECRET;
  if (!secret) {
    throw new Error('JWT_SECRET is not configured');
  }
  return jwt.sign({ userId, type: 'password_reset' }, secret, { expiresIn: '10m' });
};

/**
 * Verifies a password-reset token and returns the userId it was issued
 * for. Throws AuthenticationError on anything invalid/expired/wrong-type.
 */
const verifyPasswordResetToken = (token) => {
  const secret = process.env.JWT_SECRET;
  if (!secret) {
    throw new Error('JWT_SECRET is not configured');
  }
  let decoded;
  try {
    decoded = jwt.verify(token, secret);
  } catch (error) {
    if (error.name === 'TokenExpiredError') {
      throw new AuthenticationError('Password reset session expired. Please start again.');
    }
    throw new AuthenticationError('Invalid password reset session. Please start again.');
  }
  if (decoded.type !== 'password_reset' || !decoded.userId) {
    throw new AuthenticationError('Invalid password reset session. Please start again.');
  }
  return decoded.userId;
};

/**
 * Verify access token
 */
const verifyAccessToken = (token) => {
  const secret = process.env.JWT_SECRET;

  if (!secret) {
    throw new Error('JWT_SECRET is not configured');
  }

  try {
    return jwt.verify(token, secret);
  } catch (error) {
    if (error.name === 'TokenExpiredError') {
      throw new AuthenticationError('Access token has expired');
    } else if (error.name === 'JsonWebTokenError') {
      throw new AuthenticationError('Invalid access token');
    }
    throw new AuthenticationError('Token verification failed');
  }
};

/**
 * Verify refresh token
 */
const verifyRefreshToken = (token) => {
  const secret = process.env.JWT_REFRESH_SECRET;

  if (!secret) {
    throw new Error('JWT_REFRESH_SECRET is not configured');
  }

  try {
    return jwt.verify(token, secret);
  } catch (error) {
    if (error.name === 'TokenExpiredError') {
      throw new AuthenticationError('Refresh token has expired');
    } else if (error.name === 'JsonWebTokenError') {
      throw new AuthenticationError('Invalid refresh token');
    }
    throw new AuthenticationError('Token verification failed');
  }
};

/**
 * Decode token without verification (for debugging)
 */
const decodeToken = (token) => {
  try {
    return jwt.decode(token);
  } catch (error) {
    return null;
  }
};

/**
 * Extract token from Authorization header
 */
const extractToken = (authHeader) => {
  if (!authHeader) {
    return null;
  }

  const parts = authHeader.split(' ');
  if (parts.length !== 2 || parts[0].toLowerCase() !== 'bearer') {
    return null;
  }

  return parts[1];
};

module.exports = {
  generateAccessToken,
  generateRefreshToken,
  generateTokenPair,
  generateMfaPendingToken,
  verifyMfaPendingToken,
  generatePasswordResetToken,
  verifyPasswordResetToken,
  verifyAccessToken,
  verifyRefreshToken,
  decodeToken,
  extractToken,
};
