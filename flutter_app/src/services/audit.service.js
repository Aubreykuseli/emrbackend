const { supabase } = require('../config/supabase');
const { AUDIT_ACTIONS } = require('../utils/constants');

/**
 * Audit Logging Service
 * Centralized service for logging all audit events
 */

/**
 * Log an action
 */
const logAction = async (auditContext, action, tableName, recordId, oldData = null, newData = null) => {
  try {
    await supabase.from('audit_logs').insert({
      user_id: auditContext.userId,
      action,
      table_name: tableName,
      record_id: recordId,
      old_data: oldData,
      new_data: newData,
      ip_address: auditContext.ip,
      user_agent: auditContext.userAgent,
      session_id: auditContext.requestId,
    });
  } catch (error) {
    console.error('Audit logging error:', error);
    // Don't throw - audit logging should not fail the main operation
  }
};

/**
 * Log user login
 */
const logLogin = async (auditContext, userId, email, success = true, failureReason = null) => {
  try {
    if (success) {
      await supabase.from('audit_logs').insert({
        user_id: userId,
        action: AUDIT_ACTIONS.LOGIN,
        table_name: 'profiles',
        record_id: userId,
        ip_address: auditContext.ip,
        user_agent: auditContext.userAgent,
      });
    }

    await supabase.from('login_attempts').insert({
      email,
      ip_address: auditContext.ip,
      success,
      failure_reason: failureReason,
    });
  } catch (error) {
    console.error('Login audit error:', error);
  }
};

/**
 * Log user logout
 */
const logLogout = async (auditContext, userId) => {
  try {
    await supabase.from('audit_logs').insert({
      user_id: userId,
      action: AUDIT_ACTIONS.LOGOUT,
      table_name: 'profiles',
      record_id: userId,
      ip_address: auditContext.ip,
      user_agent: auditContext.userAgent,
    });
  } catch (error) {
    console.error('Logout audit error:', error);
  }
};

/**
 * Log data export
 */
const logExport = async (auditContext, userId, dataType, filters = null) => {
  try {
    await supabase.from('audit_logs').insert({
      user_id: userId,
      action: AUDIT_ACTIONS.EXPORT,
      table_name: dataType,
      new_data: { filters },
      ip_address: auditContext.ip,
      user_agent: auditContext.userAgent,
    });
  } catch (error) {
    console.error('Export audit error:', error);
  }
};

/**
 * Log data access/view
 */
const logView = async (auditContext, userId, recordType, recordId) => {
  try {
    await supabase.from('audit_logs').insert({
      user_id: userId,
      action: AUDIT_ACTIONS.VIEW,
      table_name: recordType,
      record_id: recordId,
      ip_address: auditContext.ip,
      user_agent: auditContext.userAgent,
    });
  } catch (error) {
    console.error('View audit error:', error);
  }
};

/**
 * Get audit logs for a record
 */
const getRecordAuditTrail = async (tableName, recordId, limit = 50, offset = 0) => {
  try {
    const { data, error } = await supabase
      .from('audit_logs')
      .select(`
        *,
        user:profiles(full_name, email, role)
      `)
      .eq('table_name', tableName)
      .eq('record_id', recordId)
      .order('created_at', { ascending: false })
      .range(offset, offset + limit - 1);

    if (error) throw error;

    return data || [];
  } catch (error) {
    console.error('Audit trail fetch error:', error);
    return [];
  }
};

/**
 * Get audit logs for a user
 */
const getUserAuditTrail = async (userId, limit = 100, offset = 0, dateRange = null) => {
  try {
    let query = supabase
      .from('audit_logs')
      .select(`
        *,
        user:profiles(full_name, email, role)
      `)
      .eq('user_id', userId)
      .order('created_at', { ascending: false });

    if (dateRange) {
      const { from, to } = dateRange;
      query = query
        .gte('created_at', from)
        .lte('created_at', to);
    }

    const { data, error } = await query.range(offset, offset + limit - 1);

    if (error) throw error;

    return data || [];
  } catch (error) {
    console.error('User audit trail fetch error:', error);
    return [];
  }
};

/**
 * Get audit logs for a patient
 */
const getPatientAuditTrail = async (patientId, limit = 100, offset = 0) => {
  try {
    const { data, error } = await supabase
      .from('audit_logs')
      .select(`
        *,
        user:profiles(full_name, email, role)
      `)
      .eq('record_id', patientId)
      .in('table_name', ['patients', 'encounters', 'clinical_notes', 'prescriptions'])
      .order('created_at', { ascending: false })
      .range(offset, offset + limit - 1);

    if (error) throw error;

    return data || [];
  } catch (error) {
    console.error('Patient audit trail fetch error:', error);
    return [];
  }
};

/**
 * Search audit logs
 */
const searchAuditLogs = async (filters, limit = 100, offset = 0) => {
  try {
    let query = supabase
      .from('audit_logs')
      .select(`
        *,
        user:profiles(full_name, email, role)
      `);

    if (filters.userId) {
      query = query.eq('user_id', filters.userId);
    }

    if (filters.action) {
      query = query.eq('action', filters.action);
    }

    if (filters.tableName) {
      query = query.eq('table_name', filters.tableName);
    }

    if (filters.fromDate) {
      query = query.gte('created_at', filters.fromDate);
    }

    if (filters.toDate) {
      query = query.lte('created_at', filters.toDate);
    }

    query = query
      .order('created_at', { ascending: false })
      .range(offset, offset + limit - 1);

    const { data, error, count } = await query;

    if (error) throw error;

    return { data: data || [], count };
  } catch (error) {
    console.error('Audit log search error:', error);
    return { data: [], count: 0 };
  }
};

module.exports = {
  logAction,
  logLogin,
  logLogout,
  logExport,
  logView,
  getRecordAuditTrail,
  getUserAuditTrail,
  getPatientAuditTrail,
  searchAuditLogs,
};
