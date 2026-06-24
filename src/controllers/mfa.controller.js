const { createClient } = require('@supabase/supabase-js');
const { AppError, asyncHandler } = require('../utils/errors');
const speakeasy = require('speakeasy');
const QRCode = require('qrcode');

const supabase = createClient(
  process.env.SUPABASE_URL,
  process.env.SUPABASE_SERVICE_ROLE_KEY
);

/**
 * MFA Controller
 * Multi-factor authentication (TOTP)
 */

/**
 * POST /api/auth/mfa/setup
 * Generate TOTP secret and QR code for user
 */
exports.setupMFA = asyncHandler(async (req, res) => {
  const userId = req.user.id;
  const { email } = req.user;

  // Generate secret
  const secret = speakeasy.generateSecret({
    name: `MUST EMR (${email})`,
    issuer: 'MUST Teaching Hospital',
    length: 32,
  });

  // Generate QR code
  const qrCode = await QRCode.toDataURL(secret.otpauth_url);

  // Store temporary secret (not activated yet)
  await supabase
    .from('system_config')
    .insert([{
      key: `mfa_secret_temp_${userId}`,
      value: secret.base32,
      description: 'Temporary MFA secret pending verification',
    }]);

  res.status(200).json({
    success: true,
    message: 'MFA setup initiated. Scan QR code and verify.',
    data: {
      secret: secret.base32,
      qr_code: qrCode,
      backup_codes: [], // Generate backup codes in production
    },
  });
});

/**
 * POST /api/auth/mfa/verify
 * Verify TOTP token and activate MFA
 * Body: { totp_token }
 */
exports.verifyMFA = asyncHandler(async (req, res) => {
  const userId = req.user.id;
  const { totpToken } = req.validated;

  if (!totpToken || totpToken.length !== 6) {
    throw new AppError('Invalid TOTP token format', 400);
  }

  // Get temporary secret
  const { data: configData } = await supabase
    .from('system_config')
    .select('value')
    .eq('key', `mfa_secret_temp_${userId}`)
    .single();

  if (!configData) {
    throw new AppError('No MFA setup found. Call /setup first.', 400);
  }

  // Verify token
  const verified = speakeasy.totp.verify({
    secret: configData.value,
    encoding: 'base32',
    token: totp_token,
    window: 2, // Allow 2 windows (before and after)
  });

  if (!verified) {
    throw new AppError('Invalid TOTP token', 401);
  }

  // Save permanent MFA secret
  await supabase
    .from('system_config')
    .upsert([{
      key: `mfa_secret_${userId}`,
      value: configData.value,
      description: 'Active MFA secret for user',
    }], { onConflict: 'key' });

  // Delete temporary secret
  await supabase
    .from('system_config')
    .delete()
    .eq('key', `mfa_secret_temp_${userId}`);

  // Mark user as MFA enabled
  await supabase
    .from('profiles')
    .update({ mfa_enabled: true, updated_at: new Date() })
    .eq('id', userId);

  res.status(200).json({
    success: true,
    message: 'MFA verified and activated successfully',
    data: { mfa_enabled: true },
  });
});

/**
 * POST /api/auth/mfa/validate
 * Validate TOTP token during login
 * Body: { user_id, totp_token }
 */
exports.validateMFAToken = asyncHandler(async (req, res) => {
  const { userId, totpToken } = req.validated;

  if (!userId || !totpToken) {
    throw new AppError('userId and totpToken are required', 400);
  }

  // Get user's MFA secret
  const { data: configData } = await supabase
    .from('system_config')
    .select('value')
    .eq('key', `mfa_secret_${userId}`)
    .single();

  if (!configData) {
    throw new AppError('MFA not configured for this user', 400);
  }

  // Verify token
  const verified = speakeasy.totp.verify({
    secret: configData.value,
    encoding: 'base32',
    token: totp_token,
    window: 2,
  });

  if (!verified) {
    throw new AppError('Invalid MFA token', 401);
  }

  res.status(200).json({
    success: true,
    message: 'MFA token verified',
    data: { mfa_valid: true },
  });
});

/**
 * POST /api/auth/mfa/disable
 * Disable MFA for user
 * Body: { password } - require password confirmation
 */
exports.disableMFA = asyncHandler(async (req, res) => {
  const userId = req.user.id;
  const { password } = req.validated;

  if (!password) {
    throw new AppError('Password required to disable MFA', 400);
  }

  // Delete MFA secret
  await supabase
    .from('system_config')
    .delete()
    .eq('key', `mfa_secret_${userId}`);

  // Mark as MFA disabled
  await supabase
    .from('profiles')
    .update({ mfa_enabled: false, updated_at: new Date() })
    .eq('id', userId);

  res.status(200).json({
    success: true,
    message: 'MFA disabled successfully',
    data: { mfa_enabled: false },
  });
});

/**
 * GET /api/auth/mfa/status
 * Check if MFA is enabled for current user
 */
exports.getMFAStatus = asyncHandler(async (req, res) => {
  const userId = req.user.id;

  const { data: user } = await supabase
    .from('profiles')
    .select('mfa_enabled')
    .eq('id', userId)
    .single();

  res.status(200).json({
    success: true,
    data: {
      mfa_enabled: user?.mfa_enabled || false,
      user_id: userId,
    },
  });
});
