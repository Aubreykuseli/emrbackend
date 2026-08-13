const { supabase } = require('../config/supabase');

/**
 * Notifications Service
 *
 * Central place every controller calls to raise an in-app notification —
 * kept separate from the existing ad hoc `supabase.from('alerts').insert(...)`
 * calls scattered across incidents/lab/icu/emergency controllers. alerts
 * stays a broadcast clinical-safety log; notifications is the per-user
 * inbox the bell icon and Notifications screen read from.
 *
 * Every call here is fire-and-forget from the caller's perspective —
 * notification delivery failing should never roll back or block the
 * clinical action that triggered it, so every export swallows its own
 * errors (logs and returns) rather than throwing.
 */

/**
 * Create one notification for a single, known recipient.
 */
async function notifyUser({
  recipientId,
  type,
  severity = 'info',
  title,
  message,
  link = null,
  relatedId = null,
  relatedType = null,
  alertId = null,
  isSystemGenerated = true,
  triggeredBy = null,
}) {
  if (!recipientId) return { sent: 0, error: 'missing recipientId' };

  const { error } = await supabase.from('notifications').insert([
    {
      recipient_id: recipientId,
      type,
      severity,
      title,
      message,
      link,
      related_id: relatedId,
      related_type: relatedType,
      alert_id: alertId,
      is_system_generated: isSystemGenerated,
      triggered_by: triggeredBy,
    },
  ]);

  if (error) {
    console.error('[notifications.service] notifyUser failed:', error.message);
    return { sent: 0, error: error.message };
  }
  return { sent: 1, error: null };
}

/**
 * Fan a notification out to every active profile matching one or more
 * roles — one row per recipient, so read-state never gets shared. Use
 * this for "notify whoever's on duty in a role" events (critical ICU
 * observation, severe incident, immediate-triage arrival) rather than a
 * single broadcast row.
 */
async function notifyRoles({
  roles,
  type,
  severity = 'info',
  title,
  message,
  link = null,
  relatedId = null,
  relatedType = null,
  alertId = null,
  isSystemGenerated = true,
  triggeredBy = null,
  excludeUserId = null,
}) {
  const roleList = Array.isArray(roles) ? roles : [roles];
  if (roleList.length === 0) return { sent: 0, error: null };

  const { data: recipients, error: lookupError } = await supabase
    .from('profiles')
    .select('id')
    .in('role', roleList)
    .eq('is_active', true);

  if (lookupError) {
    console.error('[notifications.service] notifyRoles lookup failed:', lookupError.message);
    return { sent: 0, error: lookupError.message };
  }

  const rows = (recipients || [])
    .map((p) => p.id)
    .filter((id) => id && id !== excludeUserId)
    .map((recipientId) => ({
      recipient_id: recipientId,
      type,
      severity,
      title,
      message,
      link,
      related_id: relatedId,
      related_type: relatedType,
      alert_id: alertId,
      is_system_generated: isSystemGenerated,
      triggered_by: triggeredBy,
    }));

  if (rows.length === 0) return { sent: 0, error: null };

  const { error } = await supabase.from('notifications').insert(rows);
  if (error) {
    console.error('[notifications.service] notifyRoles insert failed:', error.message);
    return { sent: 0, error: error.message };
  }
  return { sent: rows.length, error: null };
}

module.exports = { notifyUser, notifyRoles };
