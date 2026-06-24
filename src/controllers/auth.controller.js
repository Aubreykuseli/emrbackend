const bcrypt = require('bcryptjs');
const { supabase, supabaseAnonClient } = require('../config/supabase');
const {
  generateTokenPair,
  verifyRefreshToken,
  generateAccessToken,
} = require('../utils/jwt');
const {
  AuthenticationError,
  ValidationError,
  ConflictError,
  NotFoundError,
  DatabaseError,
  asyncHandler,
} = require('../utils/errors');
const { resetRateLimit, loginLimiter } = require('../middleware/rateLimiter');

/**
 * Authentication Controller
 * Handles user login, registration, token refresh, password management
 */

/**
 * User Registration
 * POST /api/auth/register
 */
const register = asyncHandler(async (req, res) => {
  const {
    email,
    password,
    fullName,
    role = 'receptionist',
    departmentId,
  } = req.validated;

  // Check if user already exists
  const { data: existingUser } = await supabase
    .from('profiles')
    .select('id')
    .eq('email', email)
    .single();

  if (existingUser) {
    throw new ConflictError(`User with email ${email} already exists`);
  }

  // Hash password
  const hashedPassword = await bcrypt.hash(
    password,
    parseInt(process.env.BCRYPT_ROUNDS) || 12
  );

  // Create user in Supabase auth using anon client
  const { data: authData, error: authError } = await supabaseAnonClient.auth.signUp({
    email,
    password,
  });

  if (authError) {
    throw new DatabaseError(`Failed to create user: ${authError.message}`);
  }

  const userId = authData.user.id;

  // Create user profile
  const { data: profile, error: profileError } = await supabase
    .from('profiles')
    .insert({
      id: userId,
      email,
      full_name: fullName,
      role,
      department_id: departmentId,
    })
    .select()
    .single();

  if (profileError) {
    throw new DatabaseError(`Failed to create user profile: ${profileError.message}`);
  }

  // Log registration
  await supabase.from('audit_logs').insert({
    user_id: userId,
    action: 'INSERT',
    table_name: 'profiles',
    record_id: userId,
    ip_address: req.auditContext.ip,
    user_agent: req.auditContext.userAgent,
  });

  res.status(201).json({
    success: true,
    message: 'User registered successfully',
    data: {
      userId,
      email,
      fullName,
      role,
    },
  });
});

/**
 * User Login
 * POST /api/auth/login
 */
const login = asyncHandler(async (req, res) => {
  const { email, password } = req.validated;
  const ip = req.ip || req.connection.remoteAddress;

  try {
    // Authenticate with Supabase using anon client
    const { data: authData, error: authError } = await supabaseAnonClient.auth.signInWithPassword({
      email,
      password,
    });

    if (authError || !authData.user) {
      throw new AuthenticationError('Invalid email or password');
    }

    const userId = authData.user.id;

    // Get user profile
    const { data: profile, error: profileError } = await supabase
      .from('profiles')
      .select('*')
      .eq('id', userId)
      .single();

    if (profileError || !profile) {
      throw new NotFoundError('User profile');
    }

    // Check if user is active
    if (!profile.is_active) {
      throw new AuthenticationError('User account is inactive');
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

    // Reset rate limit on successful login
    resetRateLimit(ip, loginLimiter);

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

  try {
    // Verify refresh token
    const decoded = verifyRefreshToken(refreshToken);

    // Get updated user profile
    const { data: profile, error } = await supabase
      .from('profiles')
      .select('*')
      .eq('id', decoded.userId)
      .single();

    if (error || !profile) {
      throw new NotFoundError('User');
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
      phone,
      specialization,
      is_active,
      last_login,
      created_at
    `)
    .eq('id', userId)
    .single();

  if (error || !profile) {
    throw new NotFoundError('User profile');
  }

  res.status(200).json({
    success: true,
    data: {
      userId: profile.id,
      email: profile.email,
      fullName: profile.full_name,
      role: profile.role,
      departmentId: profile.department_id,
      phone: profile.phone,
      specialization: profile.specialization,
      isActive: profile.is_active,
      lastLogin: profile.last_login,
      createdAt: profile.created_at,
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

module.exports = {
  register,
  login,
  refreshToken,
  logout,
  getCurrentUser,
  changePassword,
};
