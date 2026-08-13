const { supabase } = require('../config/supabase');
const { DatabaseError, asyncHandler } = require('../utils/errors');

/**
 * Lookups Controller
 *
 * Read-only, lightweight "search dropdown" endpoints used by the frontend
 * to replace manual UUID / free-text entry with searchable pickers.
 * Available to any authenticated user (department & clinician lists are
 * needed by reception, nurses, and clinicians alike when booking
 * appointments, checking patients into a queue, etc).
 */

/**
 * GET /api/lookups/departments
 * Query: search (optional), limit (default 20, max 50)
 * Returns active departments, optionally filtered by name/code.
 */
const searchDepartments = asyncHandler(async (req, res) => {
  const search = (req.query.search || '').trim();
  const limit = Math.min(parseInt(req.query.limit, 10) || 20, 50);

  let query = supabase
    .from('departments')
    .select('id, name, code, type, floor, facility_id')
    .eq('is_active', true)
    .order('name', { ascending: true })
    .limit(limit);

  if (search) {
    query = query.or(`name.ilike.%${search}%,code.ilike.%${search}%`);
  }

  const { data, error } = await query;

  if (error) {
    throw new DatabaseError(`Failed to search departments: ${error.message}`);
  }

  res.status(200).json({
    success: true,
    data: (data || []).map((d) => ({
      id: d.id,
      name: d.name,
      code: d.code,
      type: d.type,
      floor: d.floor,
    })),
  });
});

/**
 * GET /api/lookups/clinicians
 * Query: search (optional name/employee no), departmentId (optional),
 *        role (optional — defaults to 'clinician'), limit (default 20, max 50)
 * Returns active staff for a given role, for assigning appointments,
 * theatre bookings (surgeon/anaesthetist), etc.
 *
 * FIX (theatre screen build-out): was hardcoded to role='clinician' only,
 * which meant the theatre booking form had no way to look up a surgeon
 * or anaesthetist by name. Added an optional `role` query param — still
 * defaults to 'clinician' so every existing caller (appointment/queue
 * pickers) is unaffected.
 */
const searchClinicians = asyncHandler(async (req, res) => {
  const search = (req.query.search || '').trim();
  const departmentId = (req.query.departmentId || '').trim();
  const role = (req.query.role || 'clinician').trim();
  const limit = Math.min(parseInt(req.query.limit, 10) || 20, 50);

  let query = supabase
    .from('profiles')
    .select('id, full_name, role, department_id, employee_no, specialization')
    .eq('role', role)
    .eq('is_active', true)
    .order('full_name', { ascending: true })
    .limit(limit);

  if (search) {
    query = query.or(`full_name.ilike.%${search}%,employee_no.ilike.%${search}%`);
  }

  if (departmentId) {
    query = query.eq('department_id', departmentId);
  }

  const { data, error } = await query;

  if (error) {
    throw new DatabaseError(`Failed to search clinicians: ${error.message}`);
  }

  res.status(200).json({
    success: true,
    data: (data || []).map((c) => ({
      id: c.id,
      fullName: c.full_name,
      employeeNo: c.employee_no,
      specialization: c.specialization,
      departmentId: c.department_id,
    })),
  });
});

module.exports = {
  searchDepartments,
  searchClinicians,
};
