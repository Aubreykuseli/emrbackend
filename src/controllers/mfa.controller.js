const crypto = require('crypto');
const speakeasy = require('speakeasy');
const { supabase, supabaseAnonClient } = require('../config/supabase');
const { AppError, AuthenticationError, NotFoundError, asyncHandler } = require('../utils/errors');
const { generateTokenPair, verifyMfaPendingToken } = require('../utils/jwt');

/**
 * MFA Controller (TOTP — Google Authenticator / any RFC 6238 app)
 *
 * FIX (2FA build-out): this entire controller was non-functional. Every
 * function used `req.user.id`, which doesn't exist (the auth middleware
 * sets `req.user.userId` — see middleware/auth.js) — so every MFA
 * operation for every user operated on the *literal* database key
 * `mfa_secret_undefined` / `mfa_secret_temp_undefined`. That's not just
 * "broken", it's a cross-user collision: two different accounts setting
 * up MFA would silently overwrite each other's secret under that shared
 * undefined-keyed row. verifyMFA and validateMFAToken also referenced an
 * undeclared `totp_token` (snake_case) instead of the destructured
 * `totpToken`, which would throw a ReferenceError before ever checking a
 * code — and none of these routes had a validate() schema wired in
 * (routes/auth.routes.js), so `req.validated` was always undefined and
 * requests crashed before reaching any of that anyway. Backup codes were
 * a hardcoded `[]` with a "generate in production" comment. And most
 * importantly: login() issued full, usable access/refresh tokens
 * *before* any MFA check — see auth.controller.js — so even a correctly
 * working TOTP check here would have provided zero actual security.
 *
 * All of that is fixed in this pass:
 *   - req.user.userId used throughout.
 *   - Secrets/backup codes live in a dedicated `user_mfa` table (see
 *     migrations/2026080701_user_mfa.sql), not a generic key-value hack.
 *   - Real, hashed (SHA-256), single-use backup codes are generated at
 *     setup time and returned once in plaintext.
 *   - login() now withholds real tokens when MFA is enabled, issuing a
 *     short-lived mfa_pending token instead (see utils/jwt.js) — real
 *     tokens are only issued here, in validateMFAToken, after the second
 *     factor actually checks out.
 *   - disableMFA now actually verifies the supplied password against
 *     Supabase auth instead of just checking that the field is non-empty.
 *   - Failed validation attempts are counted with a lockout, so the
 *     6-digit code space can't just be brute-forced.
 */

const MAX_FAILED_ATTEMPTS = 5;
const LOCKOUT_MINUTES = 15;
const BACKUP_CODE_COUNT = 10;

function generateBackupCodes(count = BACKUP_CODE_COUNT) {
  const randomGroup = () => crypto.randomBytes(4).toString('hex').toUpperCase().slice(0, 4);
  const codes = [];
  for (let i = 0; i < count; i += 1) {
    codes.push(`${randomGroup()}-${randomGroup()}`);
  }
  return codes;
}

function hashBackupCode(code) {
  return crypto.createHash('sha256').update(code.toUpperCase().trim()).digest('hex');
}

/**
 * POST /api/auth/mfa/setup
 * Generate a TOTP secret + QR code + a fresh set of backup codes.
 * Nothing is activated yet — is_enabled stays false until verifyMFA
 * confirms the user can actually generate a valid code. Safe to call
 * again (e.g. the user backed out of setup): each call overwrites the
 * previous *unconfirmed* attempt.
 */
exports.setupMFA = asyncHandler(async (req, res) => {
  const userId = req.user.userId;
  const { email } = req.user;

  const secret = speakeasy.generateSecret({
    name: `MUST EMR (${email})`,
    issuer: 'MUST Teaching Hospital',
    // FIX: `length` here is BYTES, not characters. 20 bytes (the
    // RFC 6238-recommended 128+ bit minimum) still produced a 32-char
    // key, which read as "too long" against the shorter keys people are
    // used to. Dropped to 10 bytes (80 bits) to match the old Google
    // Authenticator convention (16-char key) at the user's request —
    // below the RFC-recommended minimum but still standard practice in
    // many consumer apps and fine for TOTP's actual threat model (an
    // attacker gets ~30 seconds per guess window, not offline brute force).
    length: 10,
  });
  // FIX: previously rendered a full PNG server-side with QRCode.toDataURL()
  // and sent that ~24KB base64 data URL as `qr_code`. The Flutter client's
  // QrImageView is a client-side encoder — it expects the raw string to
  // encode (the otpauth:// URI), not a pre-rendered image. Feeding it the
  // base64 PNG blew past the QR code capacity limit and crashed the
  // screen (QrInputTooLongException). Send the short URI instead and let
  // the client render its own QR code from it.
  const qrCode = secret.otpauth_url;

  const backupCodes = generateBackupCodes();
  const backupCodeRecords = backupCodes.map((code) => ({ hash: hashBackupCode(code), used_at: null }));

  const { error } = await supabase
    .from('user_mfa')
    .upsert(
      [{
        user_id: userId,
        secret: secret.base32,
        is_enabled: false,
        backup_codes: backupCodeRecords,
        failed_attempts: 0,
        locked_until: null,
      }],
      { onConflict: 'user_id' }
    );

  if (error) {
    throw new AppError(`Failed to start MFA setup: ${error.message}`, 500);
  }

  res.status(200).json({
    success: true,
    message: 'MFA setup initiated. Scan the QR code, verify a code, and save your backup codes.',
    data: {
      secret: secret.base32,
      qr_code: qrCode,
      backup_codes: backupCodes, // plaintext — shown once, only hashes are stored
    },
  });
});

/**
 * POST /api/auth/mfa/verify
 * Confirms the user can generate a valid code from the secret issued by
 * setupMFA, and activates MFA on success.
 */
exports.verifyMFA = asyncHandler(async (req, res) => {
  const userId = req.user.userId;
  const { totpToken } = req.validated;

  const { data: mfaRow } = await supabase
    .from('user_mfa')
    .select('secret')
    .eq('user_id', userId)
    .single();

  if (!mfaRow || !mfaRow.secret) {
    throw new AppError('No MFA setup in progress. Call /mfa/setup first.', 400);
  }

  const verified = speakeasy.totp.verify({
    secret: mfaRow.secret,
    encoding: 'base32',
    token: totpToken,
    window: 2, // ~1 minute of clock drift tolerance either side
  });

  if (!verified) {
    throw new AuthenticationError('Invalid authentication code');
  }

  await supabase
    .from('user_mfa')
    .update({
      is_enabled: true,
      enabled_at: new Date().toISOString(),
      failed_attempts: 0,
      locked_until: null,
    })
    .eq('user_id', userId);

  await supabase.from('profiles').update({ mfa_enabled: true }).eq('id', userId);

  await supabase.from('audit_logs').insert({
    user_id: userId,
    action: 'UPDATE',
    table_name: 'user_mfa',
    record_id: userId,
    new_data: { mfa_enabled: true },
    ip_address: req.auditContext?.ip,
  });

  res.status(200).json({
    success: true,
    message: 'Two-factor authentication enabled',
    data: { mfa_enabled: true },
  });
});

/**
 * POST /api/auth/mfa/validate
 * Second step of login for an MFA-enabled account. Takes the
 * mfa_pending token issued by auth.controller.js's login() plus either
 * a TOTP code or a backup code, and — only on success — issues the real
 * access/refresh token pair. This is the actual security boundary; the
 * mfa_pending token alone grants nothing.
 */
exports.validateMFAToken = asyncHandler(async (req, res) => {
  const { mfaPendingToken, totpToken, backupCode } = req.validated;
  const userId = verifyMfaPendingToken(mfaPendingToken);

  const { data: mfaRow } = await supabase
    .from('user_mfa')
    .select('*')
    .eq('user_id', userId)
    .single();

  if (!mfaRow || !mfaRow.is_enabled) {
    throw new AppError('MFA is not enabled for this account', 400);
  }

  if (mfaRow.locked_until && new Date(mfaRow.locked_until) > new Date()) {
    throw new AuthenticationError(
      `Too many failed attempts. Try again after ${new Date(mfaRow.locked_until).toLocaleTimeString('en-GB', { hour: '2-digit', minute: '2-digit' })}.`
    );
  }

  let verified = false;
  let usedBackupCode = false;
  let remainingBackupCodes = null;

  if (totpToken) {
    verified = speakeasy.totp.verify({
      secret: mfaRow.secret,
      encoding: 'base32',
      token: totpToken,
      window: 2,
    });
  } else if (backupCode) {
    const hash = hashBackupCode(backupCode);
    const codes = Array.isArray(mfaRow.backup_codes) ? mfaRow.backup_codes : [];
    const match = codes.find((c) => c.hash === hash && !c.used_at);
    if (match) {
      verified = true;
      usedBackupCode = true;
      match.used_at = new Date().toISOString();
      await supabase.from('user_mfa').update({ backup_codes: codes }).eq('user_id', userId);
      remainingBackupCodes = codes.filter((c) => !c.used_at).length;
    }
  }

  if (!verified) {
    const failedAttempts = (mfaRow.failed_attempts || 0) + 1;
    const update = { failed_attempts: failedAttempts };
    if (failedAttempts >= MAX_FAILED_ATTEMPTS) {
      update.locked_until = new Date(Date.now() + LOCKOUT_MINUTES * 60 * 1000).toISOString();
    }
    await supabase.from('user_mfa').update(update).eq('user_id', userId);

    if (update.locked_until) {
      throw new AuthenticationError(`Too many failed attempts. Try again in ${LOCKOUT_MINUTES} minutes.`);
    }
    throw new AuthenticationError('Invalid authentication code');
  }

  await supabase
    .from('user_mfa')
    .update({ failed_attempts: 0, locked_until: null, last_verified_at: new Date().toISOString() })
    .eq('user_id', userId);

  const { data: profile, error: profileError } = await supabase
    .from('profiles')
    .select('*')
    .eq('id', userId)
    .single();

  if (profileError || !profile) {
    throw new NotFoundError('User profile');
  }
  if (!profile.is_active) {
    throw new AuthenticationError('User account is inactive');
  }

  const tokens = generateTokenPair(userId, profile.email, profile.role, profile.department_id);

  await supabase.from('profiles').update({ last_login: new Date().toISOString() }).eq('id', userId);

  await supabase.from('audit_logs').insert({
    user_id: userId,
    action: 'LOGIN',
    table_name: 'profiles',
    record_id: userId,
    new_data: { mfa_method: usedBackupCode ? 'backup_code' : 'totp' },
    ip_address: req.auditContext?.ip,
  });

  res.status(200).json({
    success: true,
    message: usedBackupCode ? 'Login successful (backup code used)' : 'Login successful',
    data: {
      accessToken: tokens.accessToken,
      refreshToken: tokens.refreshToken,
      user: {
        userId,
        email: profile.email,
        fullName: profile.full_name,
        role: profile.role,
        departmentId: profile.department_id,
        mfaEnabled: true,
      },
      ...(usedBackupCode && { backupCodesRemaining: remainingBackupCodes }),
    },
  });
});

/**
 * POST /api/auth/mfa/disable
 * FIX: previously only checked that `password` was a non-empty string —
 * never actually verified it. Now re-authenticates against Supabase
 * auth first, same as login(), before turning MFA off.
 */
exports.disableMFA = asyncHandler(async (req, res) => {
  const userId = req.user.userId;
  const { email } = req.user;
  const { password } = req.validated;

  const { error: signInError } = await supabaseAnonClient.auth.signInWithPassword({ email, password });
  if (signInError) {
    throw new AuthenticationError('Incorrect password');
  }

  await supabase
    .from('user_mfa')
    .update({ is_enabled: false, secret: null, backup_codes: [], failed_attempts: 0, locked_until: null })
    .eq('user_id', userId);

  await supabase.from('profiles').update({ mfa_enabled: false }).eq('id', userId);

  await supabase.from('audit_logs').insert({
    user_id: userId,
    action: 'UPDATE',
    table_name: 'user_mfa',
    record_id: userId,
    new_data: { mfa_enabled: false },
    ip_address: req.auditContext?.ip,
  });

  res.status(200).json({
    success: true,
    message: 'Two-factor authentication disabled',
    data: { mfa_enabled: false },
  });
});

/**
 * GET /api/auth/mfa/status
 */
exports.getMFAStatus = asyncHandler(async (req, res) => {
  const userId = req.user.userId;

  const { data: mfaRow } = await supabase
    .from('user_mfa')
    .select('is_enabled, backup_codes, enabled_at')
    .eq('user_id', userId)
    .single();

  const backupCodesRemaining = Array.isArray(mfaRow?.backup_codes)
    ? mfaRow.backup_codes.filter((c) => !c.used_at).length
    : 0;

  res.status(200).json({
    success: true,
    data: {
      mfa_enabled: mfaRow?.is_enabled || false,
      backup_codes_remaining: backupCodesRemaining,
      enabled_at: mfaRow?.enabled_at || null,
      user_id: userId,
    },
  });
});
