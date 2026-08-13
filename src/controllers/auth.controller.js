const fs = require('fs');
const path = require('path');
const crypto = require('crypto');
const { supabase, supabaseAnonClient } = require('../config/supabase');
const {
  generateTokenPair,
  generateMfaPendingToken,
  verifyRefreshToken,
  generateAccessToken,
  generatePasswordResetToken,
  verifyPasswordResetToken,
} = require('../utils/jwt');
const {
  AuthenticationError,
  ValidationError,
  NotFoundError,
  AppError,
  DatabaseError,
  asyncHandler,
} = require('../utils/errors');
const { AUDIT_ACTIONS } = require('../utils/constants');
const { resetRateLimit, loginLimiter } = require('../middleware/rateLimiter');
const emailService = require('../services/email.service');

/**
 * Authentication Controller
 * Handles user login, token refresh, and password management
 */

/**
 * User Login
 * POST /api/auth/login
 */
const login = asyncHandler(async (req, res) => {
  const { email, password } = req.validated;
  const ip = req.ip || req.connection.remoteAddress;

  try {
    // Verify credentials via anon client (correct password check)
    const { data: signInData, error: signInError } = await supabaseAnonClient.auth.signInWithPassword({
      email,
      password,
    });

    // If anon client fails, look up the user to distinguish wrong-password
    // from email-not-confirmed (Supabase returns the same error for both).
    // There is no supabase.auth.admin.getUserByEmail — the admin API only
    // exposes getUserById, so resolve the id via our own profiles table first.
    if (signInError || !signInData?.user) {
      const { data: existingProfile, error: profileLookupError } = await supabase
        .from('profiles')
        .select('id')
        .eq('email', email)
        .single();

      if (profileLookupError || !existingProfile) {
        // User doesn't exist
        throw new AuthenticationError('Invalid email or password');
      }

      const { data: adminUser, error: adminErr } = await supabase.auth.admin.getUserById(
        existingProfile.id
      );
      if (adminErr || !adminUser?.user) {
        throw new AuthenticationError('Invalid email or password');
      }
      // User exists but signIn failed — could be wrong password OR unconfirmed email
      // For unconfirmed: confirm them server-side then retry
      if (!adminUser.user.email_confirmed_at) {
        await supabase.auth.admin.updateUserById(adminUser.user.id, { email_confirm: true });
        const { data: retryData, error: retryError } = await supabaseAnonClient.auth.signInWithPassword({
          email,
          password,
        });
        if (retryError || !retryData?.user) {
          throw new AuthenticationError('Invalid email or password');
        }
        signInData.user = retryData.user;
      } else {
        throw new AuthenticationError('Invalid email or password');
      }
    }

    const userId = signInData.user.id;

    // Get user profile
    const { data: profile, error: profileError } = await supabase
      .from('profiles')
      .select('*, departments(id, name)')
      .eq('id', userId)
      .single();

    if (profileError || !profile) {
      throw new NotFoundError('User profile');
    }

    // Check if user is active
    if (!profile.is_active) {
      throw new AuthenticationError('User account is inactive');
    }

    // Reset rate limit on successful password check (whether or not MFA
    // follows — the password itself was correct).
    resetRateLimit(ip, loginLimiter);

    // FIX (2FA build-out): this used to fall straight through to
    // generateTokenPair() regardless of profile.mfa_enabled, issuing a
    // full, immediately-usable access/refresh token pair — the
    // mfaEnabled flag in the response was purely informational, and
    // nothing on the server actually withheld access pending a second
    // factor. Any direct API call (or a modified client) could use those
    // tokens right away and skip the MFA prompt entirely. Now: if MFA is
    // enabled, no real tokens are issued here at all — only a short-lived
    // mfa_pending token that mfa.controller.js's validateMFAToken
    // exchanges for real tokens after the second factor actually checks
    // out.
    if (profile.mfa_enabled) {
      const mfaPendingToken = generateMfaPendingToken(userId);

      await supabase.from('audit_logs').insert({
        user_id: userId,
        action: 'LOGIN_MFA_PENDING',
        table_name: 'profiles',
        record_id: userId,
        ip_address: ip,
        user_agent: req.auditContext.userAgent,
      });

      return res.status(200).json({
        success: true,
        message: 'Password verified. Enter your authentication code to finish signing in.',
        data: {
          mfaRequired: true,
          mfaPendingToken,
          userId,
          email,
        },
      });
    }

    // Generate tokens
    const tokens = generateTokenPair(userId, email, profile.role, profile.department_id);

    // Update last login
    await supabase
      .from('profiles')
      .update({ last_login: new Date().toISOString() })
      .eq('id', userId);

    // Log login
    await supabase.from('audit_logs').insert({
      user_id: userId,
      action: 'LOGIN',
      table_name: 'profiles',
      record_id: userId,
      ip_address: ip,
      user_agent: req.auditContext.userAgent,
    });

    res.status(200).json({
      success: true,
      message: 'Login successful',
      data: {
        accessToken: tokens.accessToken,
        refreshToken: tokens.refreshToken,
        user: {
          userId,
          email,
          fullName: profile.full_name,
          role: profile.role,
          departmentId: profile.department_id,
          departmentName: profile.departments?.name ?? null,
          mfaEnabled: false,
        },
      },
    });
  } catch (error) {
    // Log failed login attempt (try-catch, don't let logging errors affect response)
    try {
      await supabase.from('login_attempts').insert({
        email,
        ip_address: ip,
        success: false,
        failure_reason: error.message,
      });
    } catch (logError) {
      // Silently ignore audit logging failures
      console.error('Failed to log login attempt:', logError);
    }

    throw error;
  }
});

/**
 * Refresh Access Token
 * POST /api/auth/refresh
 */
const refreshToken = asyncHandler(async (req, res) => {
  const { refreshToken } = req.validated;

  if (!refreshToken) {
    throw new ValidationError('Refresh token is required', {
      refreshToken: 'Missing or empty refresh token',
    });
  }

  try {
    // Verify refresh token - this will throw if expired
    const decoded = verifyRefreshToken(refreshToken);

    // Get updated user profile
    const { data: profile, error } = await supabase
      .from('profiles')
      .select('*')
      .eq('id', decoded.userId)
      .single();

    if (error || !profile) {
      // FIX: NotFoundError always appends " not found" to its argument —
      // this full sentence already ended in "not found", producing
      // "...token refresh not found". Use AppError with the exact intended
      // message instead.
      throw new AppError('User profile not found after token refresh', 404);
    }

    if (!profile.is_active) {
      throw new AuthenticationError('User account is inactive');
    }

    // Generate new token pair
    const tokens = generateTokenPair(
      decoded.userId,
      decoded.email,
      profile.role,
      profile.department_id
    );

    res.status(200).json({
      success: true,
      message: 'Token refreshed successfully',
      data: {
        accessToken: tokens.accessToken,
        refreshToken: tokens.refreshToken,
      },
    });
  } catch (error) {
    // Re-throw to be handled by error middleware
    if (error.name === 'AuthenticationError' || error.message.includes('expired')) {
      // Wrap in AuthenticationError if it's not already
      throw new AuthenticationError(error.message || 'Token refresh failed');
    }
    throw error;
  }
});

/**
 * Logout
 * POST /api/auth/logout
 */
const logout = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;

  // Log logout
  await supabase.from('audit_logs').insert({
    user_id: userId,
    action: 'LOGOUT',
    table_name: 'profiles',
    record_id: userId,
    ip_address: req.auditContext.ip,
    user_agent: req.auditContext.userAgent,
  });

  res.status(200).json({
    success: true,
    message: 'Logged out successfully',
  });
});

/**
 * Get Current User
 * GET /api/auth/me
 */
const getCurrentUser = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;

  const { data: profile, error } = await supabase
    .from('profiles')
    .select(`
      id,
      email,
      full_name,
      role,
      department_id,
      employee_no,
      license_no,
      phone,
      specialization,
      image_url,
      is_active,
      mfa_enabled,
      last_login,
      created_at,
      updated_at,
      departments(id, name)
    `)
    .eq('id', userId)
    .single();

  if (error || !profile) {
    throw new NotFoundError('User profile');
  }

  // A user whose token is still valid but whose account has since been
  // deactivated should not keep getting a successful /me response —
  // otherwise a deactivated account can carry on using the app until the
  // access token naturally expires.
  if (!profile.is_active) {
    throw new AuthenticationError('User account is inactive');
  }

  res.status(200).json({
    success: true,
    data: {
      userId: profile.id,
      email: profile.email,
      fullName: profile.full_name,
      role: profile.role,
      // FIX: was only sending the raw department_id UUID — the Flutter
      // ProfileScreen/UserModel has no way to turn a bare id into a
      // display name, so it fell back to showing the UUID itself.
      // Joining `departments(id, name)` here lets UserModel.fromJson
      // (which already handles a joined-object shape) resolve the real
      // department name.
      departmentId: profile.department_id,
      departmentName: profile.departments?.name ?? null,
      employeeNo: profile.employee_no,
      licenseNo: profile.license_no,
      phone: profile.phone,
      specialization: profile.specialization,
      imageUrl: profile.image_url,
      isActive: profile.is_active,
      mfaEnabled: profile.mfa_enabled,
      lastLogin: profile.last_login,
      createdAt: profile.created_at,
      updatedAt: profile.updated_at,
    },
  });
});

// Roles allowed to self-edit their own `specialization` — mirrors
// RolePermissions.isClinicalRole(...) on the Flutter side exactly (see
// role_constants.dart). licenseNo/employeeNo/email/role/department stay
// admin-managed only (see admin.controller.js's updateUser) — those are
// identity/credential fields, not self-editable profile info.
const CLINICAL_SELF_EDIT_ROLES = [
  'clinician',
  'nurse',
  'icu_nurse',
  'clinical_officer',
  'specialist',
  'surgeon',
  'anesthetist',
  'surgical_coordinator',
  'medical_director',
];

/**
 * Update current user's profile
 * PUT /api/auth/profile
 */
const updateProfile = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const { fullName, phone, specialization } = req.validated;

  const updateData = {
    full_name: fullName.trim(),
    updated_at: new Date().toISOString(),
  };
  if (phone !== undefined) {
    updateData.phone = phone;
  }
  // ADDED: specialization was previously always read-only (no field in
  // profileUpdateSchema at all) — clinical roles can now self-edit it.
  // Silently ignored (not an error) for non-clinical roles rather than
  // rejecting the request, since the Flutter form only shows this field
  // to clinical roles in the first place — a stray value here from a
  // tampered request just gets dropped, not applied.
  if (specialization !== undefined && CLINICAL_SELF_EDIT_ROLES.includes(req.user?.role)) {
    updateData.specialization = specialization.trim();
  }

  const { data: profile, error } = await supabase
    .from('profiles')
    .update(updateData)
    .eq('id', userId)
    .select('*, departments(id, name)')
    .single();

  if (error || !profile) {
    throw new NotFoundError('User profile');
  }

  await supabase.from('audit_logs').insert({
    user_id: userId,
    action: AUDIT_ACTIONS.UPDATE,
    table_name: 'profiles',
    record_id: userId,
    new_data: { full_name: profile.full_name, phone: profile.phone, specialization: profile.specialization },
    ip_address: req.auditContext.ip,
    user_agent: req.auditContext.userAgent,
  });

  res.status(200).json({
    success: true,
    data: {
      userId: profile.id,
      email: profile.email,
      fullName: profile.full_name,
      role: profile.role,
      // FIX: see the same fix in getCurrentUser above — was only sending
      // the raw department_id UUID with nothing to resolve it to a name,
      // so ProfileScreen showed the UUID after every profile save too.
      departmentId: profile.department_id,
      departmentName: profile.departments?.name ?? null,
      employeeNo: profile.employee_no,
      licenseNo: profile.license_no,
      phone: profile.phone,
      specialization: profile.specialization,
      imageUrl: profile.image_url,
      isActive: profile.is_active,
      mfaEnabled: profile.mfa_enabled,
      lastLogin: profile.last_login,
      createdAt: profile.created_at,
      updatedAt: profile.updated_at,
    },
  });
});

/**
 * Upload current user's profile photo
 * POST /api/auth/profile/photo
 */
const uploadProfilePhoto = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;

  if (!req.file) {
    throw new ValidationError('No photo uploaded');
  }

  const allowedTypes = ['image/jpeg', 'image/png', 'image/webp'];
  if (!allowedTypes.includes(req.file.mimetype)) {
    throw new ValidationError('Unsupported image type. Allowed types: JPG, PNG, WEBP');
  }

  const extension = path.extname(req.file.originalname).toLowerCase();
  const safeExtension = ['.jpg', '.jpeg', '.png', '.webp'].includes(extension)
    ? extension
    : '.jpg';
  const filename = `${userId}-${Date.now()}${safeExtension}`;
  const storagePath = `profiles/${filename}`;

  const { error: uploadError } = await supabase.storage
    .from('uploads')
    .upload(storagePath, req.file.buffer, {
      contentType: req.file.mimetype,
      upsert: false,
    });

  if (uploadError) {
    throw new DatabaseError(`Failed to upload photo: ${uploadError.message}`);
  }

  const { data: publicUrlData } = supabase.storage.from('uploads').getPublicUrl(storagePath);
  const imageUrl = publicUrlData.publicUrl;

  const { data: profile, error } = await supabase
    .from('profiles')
    .update({ image_url: imageUrl, updated_at: new Date().toISOString() })
    .eq('id', userId)
    .select()
    .single();

  if (error || !profile) {
    throw new NotFoundError('User profile');
  }

  await supabase.from('audit_logs').insert({
    user_id: userId,
    action: AUDIT_ACTIONS.UPDATE,
    table_name: 'profiles',
    record_id: userId,
    new_data: { image_url: imageUrl },
    ip_address: req.auditContext.ip,
    user_agent: req.auditContext.userAgent,
  });

  res.status(200).json({
    success: true,
    message: 'Profile photo uploaded successfully',
    data: {
      userId,
      imageUrl,
    },
  });
});

/**
 * Change Password
 * POST /api/auth/change-password
 */
const changePassword = asyncHandler(async (req, res) => {
  const userId = req.user?.userId;
  const { currentPassword, newPassword } = req.validated;

  // Verify current password using anon client
  const { data: authData, error: authError } = await supabaseAnonClient.auth.signInWithPassword({
    email: req.user?.email,
    password: currentPassword,
  });

  if (authError) {
    throw new AuthenticationError('Current password is incorrect');
  }

  // Update password using the anon client with the new password
  const { error: updateError } = await supabaseAnonClient.auth.updateUser({
    password: newPassword,
  }, {
    headers: {
      Authorization: `Bearer ${authData.session?.access_token}`,
    },
  });

  if (updateError) {
    throw new DatabaseError(`Failed to update password: ${updateError.message}`);
  }

  // Log password change
  await supabase.from('audit_logs').insert({
    user_id: userId,
    action: 'UPDATE',
    table_name: 'profiles',
    record_id: userId,
    ip_address: req.auditContext.ip,
    user_agent: req.auditContext.userAgent,
  });

  res.status(200).json({
    success: true,
    message: 'Password changed successfully',
  });
});

// ============================================================
// FORGOT PASSWORD (email OTP)
// ADDED: self-service password reset, verified the same way login's MFA
// step verifies a code — see mfa.controller.js's validateMFAToken and
// utils/jwt.js's mfa-pending-token pair, which this deliberately mirrors:
//   1. forgotPassword: emails a 6-digit OTP, valid for 10 minutes.
//   2. verifyForgotPasswordOtp: checks the OTP (with the same
//      attempt-count + lockout pattern user_mfa uses) and, only on
//      success, issues a short-lived passwordResetToken — the OTP itself
//      is never accepted directly by the final step.
//   3. resetPasswordWithOtp: takes that token (proving the OTP step
//      already succeeded) plus a new password, and actually changes it.
// ============================================================

const OTP_EXPIRY_MINUTES = 10;
const OTP_MAX_FAILED_ATTEMPTS = 5;
const OTP_LOCKOUT_MINUTES = 15;

function generateOtp() {
  // 6-digit numeric code, zero-padded (crypto.randomInt is CSPRNG-backed,
  // unlike Math.random()).
  return crypto.randomInt(0, 1000000).toString().padStart(6, '0');
}

function hashOtp(otp) {
  return crypto.createHash('sha256').update(otp.trim()).digest('hex');
}

/**
 * POST /api/auth/forgot-password
 * Body: { email }
 * Public endpoint. Always responds with the same generic message whether
 * or not the email matches an account — the response must not leak
 * account existence to an unauthenticated caller.
 */
const forgotPassword = asyncHandler(async (req, res) => {
  const { email } = req.validated;

  const genericMessage = 'If an account exists for that email, a verification code has been sent.';

  const { data: profile } = await supabase
    .from('profiles')
    .select('id, email, full_name, is_active')
    .eq('email', email)
    .maybeSingle();

  if (!profile || !profile.is_active) {
    // Don't reveal whether the account exists or is disabled — same
    // response either way.
    res.status(200).json({ success: true, message: genericMessage });
    return;
  }

  const otp = generateOtp();
  const expiresAt = new Date(Date.now() + OTP_EXPIRY_MINUTES * 60 * 1000).toISOString();

  const { error: upsertError } = await supabase
    .from('password_reset_otps')
    .upsert(
      [{
        user_id: profile.id,
        otp_hash: hashOtp(otp),
        expires_at: expiresAt,
        failed_attempts: 0,
        locked_until: null,
        consumed_at: null,
      }],
      { onConflict: 'user_id' }
    );

  if (upsertError) {
    throw new DatabaseError(`Failed to start password reset: ${upsertError.message}`);
  }

  const emailResult = await emailService.sendPasswordResetOtpEmail({
    to: profile.email,
    fullName: profile.full_name,
    otp,
    expiresInMinutes: OTP_EXPIRY_MINUTES,
  });
  if (!emailResult.sent) {
    console.error('forgotPassword: OTP email failed to send:', emailResult.error);
  }

  await supabase.from('audit_logs').insert({
    user_id: profile.id,
    action: 'PASSWORD_RESET_REQUESTED',
    table_name: 'profiles',
    record_id: profile.id,
    ip_address: req.auditContext?.ip,
    user_agent: req.auditContext?.userAgent,
  });

  res.status(200).json({ success: true, message: genericMessage });
});

/**
 * POST /api/auth/forgot-password/verify
 * Body: { email, otp }
 * Public endpoint, rate-limited the same as login (see auth.routes.js) —
 * this accepts a short numeric code from an unauthenticated caller, same
 * exposure as /mfa/validate.
 */
const verifyForgotPasswordOtp = asyncHandler(async (req, res) => {
  const { email, otp } = req.validated;

  const genericError = 'Invalid or expired code';

  const { data: profile } = await supabase
    .from('profiles')
    .select('id, is_active')
    .eq('email', email)
    .maybeSingle();

  if (!profile || !profile.is_active) {
    throw new AuthenticationError(genericError);
  }

  const { data: otpRow } = await supabase
    .from('password_reset_otps')
    .select('*')
    .eq('user_id', profile.id)
    .maybeSingle();

  if (!otpRow) {
    throw new AuthenticationError(genericError);
  }

  if (otpRow.locked_until && new Date(otpRow.locked_until) > new Date()) {
    throw new AuthenticationError(
      `Too many failed attempts. Try again after ${new Date(otpRow.locked_until).toLocaleTimeString('en-GB', { hour: '2-digit', minute: '2-digit' })}.`
    );
  }

  if (otpRow.consumed_at) {
    throw new AuthenticationError('This code has already been used. Please request a new one.');
  }

  if (new Date(otpRow.expires_at) < new Date()) {
    throw new AuthenticationError('This code has expired. Please request a new one.');
  }

  const matches = otpRow.otp_hash === hashOtp(otp);

  if (!matches) {
    const failedAttempts = (otpRow.failed_attempts || 0) + 1;
    const update = { failed_attempts: failedAttempts };
    if (failedAttempts >= OTP_MAX_FAILED_ATTEMPTS) {
      update.locked_until = new Date(Date.now() + OTP_LOCKOUT_MINUTES * 60 * 1000).toISOString();
    }
    await supabase.from('password_reset_otps').update(update).eq('user_id', profile.id);

    if (update.locked_until) {
      throw new AuthenticationError(`Too many failed attempts. Try again in ${OTP_LOCKOUT_MINUTES} minutes.`);
    }
    throw new AuthenticationError(genericError);
  }

  await supabase
    .from('password_reset_otps')
    .update({ consumed_at: new Date().toISOString(), failed_attempts: 0, locked_until: null })
    .eq('user_id', profile.id);

  const resetToken = generatePasswordResetToken(profile.id);

  await supabase.from('audit_logs').insert({
    user_id: profile.id,
    action: 'PASSWORD_RESET_OTP_VERIFIED',
    table_name: 'profiles',
    record_id: profile.id,
    ip_address: req.auditContext?.ip,
    user_agent: req.auditContext?.userAgent,
  });

  res.status(200).json({
    success: true,
    message: 'Code verified',
    data: { resetToken },
  });
});

/**
 * POST /api/auth/forgot-password/reset
 * Body: { resetToken, newPassword, confirmPassword }
 * Public endpoint. resetToken is the short-lived token issued by
 * verifyForgotPasswordOtp — it alone proves the OTP step already
 * succeeded; the OTP code is never sent to this endpoint.
 */
const resetPasswordWithOtp = asyncHandler(async (req, res) => {
  const { resetToken, newPassword } = req.validated;
  const userId = verifyPasswordResetToken(resetToken);

  // Defense in depth: the JWT alone proves *a* successful OTP verification
  // happened at some point in the last 10 minutes, but tying it to a
  // still-present, consumed OTP row (and deleting that row right after)
  // means the same resetToken can't be replayed to reset the password a
  // second time within its remaining lifetime.
  const { data: otpRow } = await supabase
    .from('password_reset_otps')
    .select('consumed_at')
    .eq('user_id', userId)
    .maybeSingle();

  if (!otpRow || !otpRow.consumed_at) {
    throw new AuthenticationError('Invalid password reset session. Please start again.');
  }

  const { data: profile, error: profileError } = await supabase
    .from('profiles')
    .select('id, email, is_active')
    .eq('id', userId)
    .single();

  if (profileError || !profile || !profile.is_active) {
    throw new NotFoundError('User account');
  }

  const { error: updateError } = await supabase.auth.admin.updateUserById(userId, {
    password: newPassword,
  });

  if (updateError) {
    throw new DatabaseError(`Failed to reset password: ${updateError.message}`);
  }

  // Single-use: once the password has actually been changed, this
  // resetToken (and the OTP verification it was tied to) can't be reused.
  await supabase.from('password_reset_otps').delete().eq('user_id', userId);

  await supabase.from('audit_logs').insert({
    user_id: userId,
    action: 'PASSWORD_RESET_COMPLETED',
    table_name: 'profiles',
    record_id: userId,
    ip_address: req.auditContext?.ip,
    user_agent: req.auditContext?.userAgent,
  });

  res.status(200).json({
    success: true,
    message: 'Password reset successfully. You can now sign in with your new password.',
  });
});

module.exports = {
  login,
  refreshToken,
  logout,
  getCurrentUser,
  updateProfile,
  uploadProfilePhoto,
  changePassword,
  forgotPassword,
  verifyForgotPasswordOtp,
  resetPasswordWithOtp,
};