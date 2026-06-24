const { createClient } = require('@supabase/supabase-js');
const { AppError, asyncHandler } = require('../utils/errors');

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
  const { page = 1, limit = 50, role, department_id, is_active = true } = req.query;
  const offset = (page - 1) * limit;

  let query = supabase
    .from('profiles')
    .select('id, email, full_name, role, department_id, employee_no, phone, is_active, last_login, created_at', { count: 'exact' });

  if (role) query = query.eq('role', role);
  if (department_id) query = query.eq('department_id', department_id);
  if (is_active !== undefined) query = query.eq('is_active', is_active === 'true');

  const { data, error, count } = await query
    .order('created_at', { ascending: false })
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
 * Roles: super_admin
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

  // Create auth user via Supabase (initial password)
  const tempPassword = Math.random().toString(36).slice(-12);
  const { data: authUser, error: authError } = await supabase.auth.admin.createUser({
    email,
    password: tempPassword,
    email_confirm: true,
  });

  if (authError) throw new AppError(authError.message, 400);

  // Create profile
  const { data: profile, error: profileError } = await supabase
    .from('profiles')
    .insert([{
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
    }])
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
      user_id: req.user.id,
      action: 'CREATE_USER',
      table_name: 'profiles',
      record_id: profile.id,
      new_data: profile,
      ip_address: req.ip,
      user_agent: req.get('user-agent'),
    }]);

  res.status(201).json({
    success: true,
    message: 'User created successfully. Temporary password sent to email.',
    data: {
      id: profile.id,
      email: profile.email,
      full_name: profile.full_name,
      role: profile.role,
      temp_password: tempPassword, // Only in response, never stored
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
  const { fullName, email, phone, specialization, licenseNo, isActive, departmentId } = req.validated;

  // Users can only update their own profile unless admin
  if (req.user.id !== id && !['super_admin', 'system_admin'].includes(req.user.role)) {
    throw new AppError('Unauthorized: can only update your own profile', 403);
  }

  // Prevent role or email changes except by super_admin
  if ((req.validated.role || email) && req.user.role !== 'super_admin') {
    throw new AppError('Unauthorized: only super_admin can change role or email', 403);
  }

  const updateData = {};
  if (fullName) updateData.full_name = fullName;
  if (email) updateData.email = email;
  if (phone) updateData.phone = phone;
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
      user_id: req.user.id,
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
 * Roles: super_admin only
 */
exports.updateUserRole = asyncHandler(async (req, res) => {
  const { id } = req.params;
  const { role, departmentIds } = req.validated;

  if (!role) {
    throw new AppError('Role is required', 400);
  }

  // Validate role exists in enum
  const validRoles = [
    'super_admin', 'system_admin', 'medical_director',
    'clinician', 'nurse', 'pharmacist', 'lab_scientist',
    'radiologist', 'radiographer', 'billing_officer',
    'receptionist', 'ward_clerk', 'dialysis_nurse',
    'icu_nurse', 'student', 'supervisor', 'data_manager',
    'governance_officer'
  ];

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
      user_id: req.user.id,
      action: 'UPDATE_USER_ROLE',
      table_name: 'profiles',
      record_id: id,
      old_data: { role: oldUser.role },
      new_data: { role: updatedUser.role, department_ids },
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
 * Roles: super_admin only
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
      user_id: req.user.id,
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
      updated_by: req.user.id,
      updated_at: new Date(),
    }], { onConflict: 'key' })
    .select()
    .single();

  if (error) throw new AppError(error.message, 500);

  // Audit log
  await supabase
    .from('audit_logs')
    .insert([{
      user_id: req.user.id,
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
