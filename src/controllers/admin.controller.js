const { createClient } = require('@supabase/supabase-js');
const { AppError, asyncHandler } = require('../utils/errors');
const { USER_ROLES } = require('../utils/constants');
const { generateTempPassword } = require('../utils/generatePassword');
const emailService = require('../services/email.service');
const { notifyUser } = require('../services/notifications.service');

const supabase = createClient(
  process.env.SUPABASE_URL,
  process.env.SUPABASE_SERVICE_ROLE_KEY
);

/**
 * Admin Controller
 * User management, role assignment, system configuration
 */

/**
 * GET /api/admin/users
 * List all users with pagination, filtering
 * Roles: super_admin, system_admin, medical_director
 */
exports.listUsers = asyncHandler(async (req, res) => {
  const {
    page = 1,
    limit = 50,
    role,
    department_id,
    is_active = true,
    search,
    orderBy = 'created_at',
    orderDir = 'desc',
  } = req.query;
  const offset = (page - 1) * limit;

  let query = supabase
    .from('profiles')
    .select('id, email, full_name, role, department_id, employee_no, phone, is_active, last_login, created_at', { count: 'exact' });

  if (role) query = query.eq('role', role);
  if (department_id) query = query.eq('department_id', department_id);
  if (is_active !== undefined) {
    const wantActive = is_active === 'true' || is_active === true;
    // FIX: rows created before `is_active` existed (or inserted directly via
    // SQL without the column set) have is_active = NULL, not TRUE. A strict
    // `.eq('is_active', true)` silently excludes them — the list looks
    // empty even though users exist. Treat NULL as active so legacy/raw
    // rows still show up; only an explicit `false` excludes a row.
    if (wantActive) {
      query = query.or('is_active.eq.true,is_active.is.null');
    } else {
      query = query.eq('is_active', false);
    }
  }
  if (search) {
    const pattern = `%${search}%`;
    query = query.or(
      `full_name.ilike.${pattern},email.ilike.${pattern},employee_no.ilike.${pattern},phone.ilike.${pattern}`
    );
  }

  const allowedOrderBy = ['created_at', 'email', 'full_name', 'role', 'last_login'];
  const orderField = allowedOrderBy.includes(orderBy) ? orderBy : 'created_at';
  const ascending = orderDir === 'asc';

  const { data, error, count } = await query
    .order(orderField, { ascending })
    .range(offset, offset + limit - 1);

  if (error) throw new AppError(error.message, 500);

  res.status(200).json({
    success: true,
    data,
    pagination: {
      page: parseInt(page),
      limit: parseInt(limit),
      total: count,
      pages: Math.ceil(count / limit),
    },
  });
});

/**
 * POST /api/admin/users
 * Create a new user
 * Roles: super_admin, system_admin
 */
exports.createUser = asyncHandler(async (req, res) => {
  const { email, fullName, role, departmentId, employeeNo, phone, specialization, licenseNo } = req.validated;

  // Validate required fields
  if (!email || !fullName || !role) {
    throw new AppError('Missing required fields: email, fullName, role', 400);
  }

  // Check if user already exists
  const { data: existingUser } = await supabase
    .from('profiles')
    .select('id')
    .eq('email', email)
    .single();

  if (existingUser) {
    throw new AppError('User with this email already exists', 409);
  }

  // Admins never set a password directly — every account is provisioned
  // with a crypto-random temporary password that is emailed to the new
  // user. This avoids weak/reused admin-chosen passwords and keeps the
  // admin from ever having to know or transcribe a user's credentials.
  const finalPassword = generateTempPassword();
  const { data: authUser, error: authError } = await supabase.auth.admin.createUser({
    email,
    password: finalPassword,
    email_confirm: true,
  });

  if (authError) throw new AppError(authError.message, 400);

  // Create profile.
  // FIX: upsert-on-id instead of insert. Some Supabase projects have a
  // `handle_new_user()` trigger on auth.users that auto-inserts a bare
  // public.profiles row (id + email only) the instant
  // auth.admin.createUser() runs. When that trigger exists, this
  // follow-up write is no longer the first insert at that id — a plain
  // .insert() collides with it ("duplicate key value violates unique
  // constraint profiles_pkey") even though the auth user is brand new.
  // upsert() is safe here specifically because authUser.user.id is a
  // freshly minted UUID from Supabase Auth for THIS new user — the only
  // row that can already exist at that id is the trigger's own stub for
  // the same account, so filling it in with the real data is correct
  // either way (trigger present or not).
  const { data: profile, error: profileError } = await supabase
    .from('profiles')
    .upsert([{
      id: authUser.user.id,
      email,
      full_name: fullName,
      role,
      department_id: departmentId,
      employee_no: employeeNo,
      phone,
      specialization,
      license_no: licenseNo,
      is_active: true,
    }], { onConflict: 'id' })
    .select()
    .single();

  if (profileError) {
    // Rollback auth user if profile creation fails
    await supabase.auth.admin.deleteUser(authUser.user.id);
    throw new AppError(profileError.message, 500);
  }

  // Log action
  await supabase
    .from('audit_logs')
    .insert([{
      user_id: req.user.userId,
      action: 'CREATE_USER',
      table_name: 'profiles',
      record_id: profile.id,
      new_data: profile,
      ip_address: req.ip,
      user_agent: req.get('user-agent'),
    }]);

  // Best-effort department name for the welcome email — never blocks
  // user creation if the lookup fails.
  let departmentName;
  if (departmentId) {
    const { data: dept } = await supabase
      .from('departments')
      .select('name')
      .eq('id', departmentId)
      .single();
    departmentName = dept?.name;
  }

  const emailResult = await emailService.sendWelcomeEmail({
    to: email,
    fullName,
    role,
    tempPassword: finalPassword,
    employeeNo,
    departmentName,
  });

  // Audit whether the welcome email actually went out — useful for
  // support to trace "user says they never got their login" reports.
  await supabase
    .from('audit_logs')
    .insert([{
      user_id: req.user.userId,
      action: 'SEND_WELCOME_EMAIL',
      table_name: 'profiles',
      record_id: profile.id,
      new_data: { email_sent: emailResult.sent, error: emailResult.error || null },
      ip_address: req.ip,
      user_agent: req.get('user-agent'),
    }]);

  // ADDED (notifications build-out): a welcome bell notification waiting
  // the first time the new user logs in, independent of whether the
  // welcome email actually landed.
  await notifyUser({
    recipientId: profile.id,
    type: 'account_welcome',
    severity: 'info',
    title: 'Welcome to MustTeach EMR',
    message: `Your account has been created as ${role.replace(/_/g, ' ')}. Complete your profile to get started.`,
    link: 'profile',
    relatedId: profile.id,
    relatedType: 'profile',
    triggeredBy: req.user.userId,
  });

  res.status(201).json({
    success: true,
    message: emailResult.sent
      ? 'User created successfully. Welcome email with login details sent.'
      : 'User created successfully, but the welcome email could not be sent. Share the temporary password with the user securely.',
    data: {
      id: profile.id,
      email: profile.email,
      full_name: profile.full_name,
      role: profile.role,
      email_sent: emailResult.sent,
      // Only ever included as a fallback when the email failed to send —
      // if delivery succeeded, the password is never echoed back over the
      // API or shown in the UI.
      temp_password: emailResult.sent ? undefined : finalPassword,
    },
  });
});

/**
 * GET /api/admin/users/:id
 * Get user details by ID
 * Roles: super_admin, system_admin, medical_director
 */
exports.getUser = asyncHandler(async (req, res) => {
  const { id } = req.params;

  const { data: user, error } = await supabase
    .from('profiles')
    .select(`
      id,
      email,
      full_name,
      role,
      department_id,
      employee_no,
      phone,
      specialization,
      license_no,
      is_active,
      last_login,
      created_at,
      updated_at,
      departments(id, name, type)
    `)
    .eq('id', id)
    .single();

  if (error) throw new AppError('User not found', 404);

  res.status(200).json({
    success: true,
    data: user,
  });
});

/**
 * PUT /api/admin/users/:id
 * Update user information
 * Roles: super_admin, system_admin, medical_director (own), user (own profile)
 */
exports.updateUser = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const { fullName, email, phone, employeeNo, specialization, licenseNo, isActive, departmentId } = req.validated;

  // Users can only update their own profile unless admin
  if (req.user.userId !== id && !['super_admin', 'system_admin'].includes(req.user.role)) {
    throw new AppError('Unauthorized: can only update your own profile', 403);
  }

  // Prevent role or email changes except by super_admin / system_admin
  if ((req.validated.role || email) && !['super_admin', 'system_admin'].includes(req.user.role)) {
    throw new AppError('Unauthorized: only super_admin or system_admin can change role or email', 403);
  }

  // FIX (RBAC audit): departmentId and isActive were previously
  // updatable by a non-admin editing "their own" profile. departmentId
  // feeds verifyDepartmentAccess elsewhere in the API, so a user could
  // reassign themselves into a department they don't belong to and
  // widen their own effective access. isActive is an account-status
  // flag, not a profile field, and should only ever be admin-controlled
  // (e.g. reactivating a deactivated account should not be self-service).
  if ((departmentId || isActive !== undefined) && !['super_admin', 'system_admin'].includes(req.user.role)) {
    throw new AppError('Unauthorized: only super_admin or system_admin can change department or active status', 403);
  }

  const updateData = {};
  if (fullName) updateData.full_name = fullName;
  if (email) updateData.email = email;
  if (phone) updateData.phone = phone;
  if (employeeNo) updateData.employee_no = employeeNo;
  if (specialization) updateData.specialization = specialization;
  if (licenseNo) updateData.license_no = licenseNo;
  if (isActive !== undefined) updateData.is_active = isActive;
  if (departmentId) updateData.department_id = departmentId;

  updateData.updated_at = new Date();

  const { data: oldUser } = await supabase
    .from('profiles')
    .select('*')
    .eq('id', id)
    .single();

  const { data: updatedUser, error } = await supabase
    .from('profiles')
    .update(updateData)
    .eq('id', id)
    .select()
    .single();

  if (error) throw new AppError(error.message, 500);

  // Audit log
  await supabase
    .from('audit_logs')
    .insert([{
      user_id: req.user.userId,
      action: 'UPDATE_USER',
      table_name: 'profiles',
      record_id: id,
      old_data: oldUser,
      new_data: updatedUser,
      ip_address: req.ip,
      user_agent: req.get('user-agent'),
    }]);

  res.status(200).json({
    success: true,
    message: 'User updated successfully',
    data: updatedUser,
  });
});

/**
 * PUT /api/admin/users/:id/role
 * Update user role and department assignments
 * Roles: super_admin, system_admin
 */
exports.updateUserRole = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const { role, departmentIds } = req.validated;

  if (!role) {
    throw new AppError('Role is required', 400);
  }

  // Validate role exists in enum — single source of truth (USER_ROLES),
  // was previously a hand-maintained duplicate list that could drift.
  const validRoles = Object.values(USER_ROLES);

  if (!validRoles.includes(role)) {
    throw new AppError(`Invalid role: ${role}`, 400);
  }

  const { data: oldUser } = await supabase
    .from('profiles')
    .select('*')
    .eq('id', id)
    .single();

  // Update role
  const { data: updatedUser, error: roleError } = await supabase
    .from('profiles')
    .update({ role, updated_at: new Date() })
    .eq('id', id)
    .select()
    .single();

  if (roleError) throw new AppError(roleError.message, 500);

  // Update department assignments if provided
  if (departmentIds && Array.isArray(departmentIds)) {
    // Delete existing assignments
    await supabase
      .from('user_departments')
      .delete()
      .eq('user_id', id);

    // Insert new assignments
    const departmentRecords = departmentIds.map((deptId, idx) => ({
      user_id: id,
      department_id: deptId,
      is_primary: idx === 0,
    }));

    const { error: deptError } = await supabase
      .from('user_departments')
      .insert(departmentRecords);

    if (deptError) throw new AppError(deptError.message, 500);
  }

  // Audit log
  await supabase
    .from('audit_logs')
    .insert([{
      user_id: req.user.userId,
      action: 'UPDATE_USER_ROLE',
      table_name: 'profiles',
      record_id: id,
      old_data: { role: oldUser.role },
      new_data: { role: updatedUser.role, departmentIds },
      ip_address: req.ip,
      user_agent: req.get('user-agent'),
    }]);

  res.status(200).json({
    success: true,
    message: 'User role updated successfully',
    data: updatedUser,
  });
});

/**
 * DELETE /api/admin/users/:id
 * Deactivate user (soft delete)
 * Roles: super_admin, system_admin
 */
exports.deleteUser = asyncHandler(async (req, res) => {
  const { id } = req.params;

  const { data: user, error: getError } = await supabase
    .from('profiles')
    .select('*')
    .eq('id', id)
    .single();

  if (getError) throw new AppError('User not found', 404);

  // Soft delete - deactivate
  const { data: deactivated, error: deleteError } = await supabase
    .from('profiles')
    .update({ is_active: false, updated_at: new Date() })
    .eq('id', id)
    .select()
    .single();

  if (deleteError) throw new AppError(deleteError.message, 500);

  // Audit log
  await supabase
    .from('audit_logs')
    .insert([{
      user_id: req.user.userId,
      action: 'DEACTIVATE_USER',
      table_name: 'profiles',
      record_id: id,
      old_data: user,
      new_data: deactivated,
      ip_address: req.ip,
      user_agent: req.get('user-agent'),
    }]);

  res.status(200).json({
    success: true,
    message: 'User deactivated successfully',
    data: deactivated,
  });
});

/**
 * PUT /api/admin/users/:id/password
 * Admin-driven password reset for a user
 * Roles: super_admin, system_admin
 */
exports.resetUserPassword = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const { newPassword } = req.validated;

  const { data: user, error: getError } = await supabase
    .from('profiles')
    .select('id, email')
    .eq('id', id)
    .single();

  if (getError) throw new AppError('User not found', 404);

  const { error: authError } = await supabase.auth.admin.updateUserById(id, {
    password: newPassword,
  });

  if (authError) throw new AppError(authError.message, 400);

  // Audit log — never store the password itself
  await supabase
    .from('audit_logs')
    .insert([{
      user_id: req.user.userId,
      action: 'RESET_USER_PASSWORD',
      table_name: 'profiles',
      record_id: id,
      old_data: null,
      new_data: { email: user.email },
      ip_address: req.ip,
      user_agent: req.get('user-agent'),
    }]);

  // Notify the user their password changed and give them the new one —
  // best-effort, never blocks the reset itself.
  const { data: profileForName } = await supabase
    .from('profiles')
    .select('full_name')
    .eq('id', id)
    .single();

  const emailResult = await emailService.sendPasswordResetEmail({
    to: user.email,
    fullName: profileForName?.full_name,
    tempPassword: newPassword,
  });

  res.status(200).json({
    success: true,
    message: emailResult.sent
      ? 'Password reset successfully. The user has been emailed their new password.'
      : 'Password reset successfully, but the notification email could not be sent.',
    data: { email_sent: emailResult.sent },
  });
});

/**
 * GET /api/admin/system-config
 * Get system configuration values
 * Roles: super_admin, system_admin
 */
exports.getSystemConfig = asyncHandler(async (req, res) => {
  const { data: config, error } = await supabase
    .from('system_config')
    .select('key, value, description');

  if (error) throw new AppError(error.message, 500);

  // Convert to key-value object
  const configObj = {};
  config.forEach(item => {
    configObj[item.key] = item.value;
  });

  res.status(200).json({
    success: true,
    data: configObj,
    full: config,
  });
});

/**
 * PUT /api/admin/system-config/:key
 * Update system configuration
 * Roles: super_admin only
 */
exports.updateSystemConfig = asyncHandler(async (req, res) => {
  const { key } = req.params;
  const { value, description } = req.validated;

  if (!value) {
    throw new AppError('Value is required', 400);
  }

  const { data: config, error } = await supabase
    .from('system_config')
    .upsert([{
      key,
      value,
      description,
      updated_by: req.user.userId,
      updated_at: new Date(),
    }], { onConflict: 'key' })
    .select()
    .single();

  if (error) throw new AppError(error.message, 500);

  // Audit log
  await supabase
    .from('audit_logs')
    .insert([{
      user_id: req.user.userId,
      action: 'UPDATE_CONFIG',
      table_name: 'system_config',
      record_id: key,
      new_data: { [key]: value },
      ip_address: req.ip,
      user_agent: req.get('user-agent'),
    }]);

  res.status(200).json({
    success: true,
    message: 'Configuration updated successfully',
    data: config,
  });
});
