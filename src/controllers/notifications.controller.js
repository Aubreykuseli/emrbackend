const { supabase } = require('../config/supabase');
const { AppError, NotFoundError, DatabaseError, asyncHandler } = require('../utils/errors');

/**
 * Notifications Controller
 *
 * Personal inbox — every route here only ever reads/writes rows where
 * recipient_id = req.user.userId. There's no role restriction beyond
 * "authenticated", by design: every role sees their own bell/inbox.
 */

/**
 * GET /api/notifications
 * List the current user's notifications, newest first.
 * Query: page, limit, unreadOnly ('true'/'false')
 */
exports.listNotifications = asyncHandler(async (req, res) => {
  const userId = req.user.userId;
  const page = Math.max(parseInt(req.query.page, 10) || 1, 1);
  const limit = Math.min(Math.max(parseInt(req.query.limit, 10) || 20, 1), 100);
  const unreadOnly = req.query.unreadOnly === 'true';
  const from = (page - 1) * limit;
  const to = from + limit - 1;

  let query = supabase
    .from('notifications')
    .select('*', { count: 'exact' })
    .eq('recipient_id', userId)
    .order('created_at', { ascending: false })
    .range(from, to);

  if (unreadOnly) {
    query = query.eq('is_read', false);
  }

  const { data, error, count } = await query;
  if (error) throw new DatabaseError(`Failed to fetch notifications: ${error.message}`);

  res.status(200).json({
    success: true,
    data,
    pagination: {
      page,
      limit,
      total: count ?? data.length,
      pages: Math.max(Math.ceil((count ?? data.length) / limit), 1),
    },
  });
});

/**
 * GET /api/notifications/unread-count
 * Lightweight endpoint the bell icon polls — count only, no rows.
 */
exports.getUnreadCount = asyncHandler(async (req, res) => {
  const userId = req.user.userId;

  const { count, error } = await supabase
    .from('notifications')
    .select('id', { count: 'exact', head: true })
    .eq('recipient_id', userId)
    .eq('is_read', false);

  if (error) throw new DatabaseError(`Failed to fetch unread count: ${error.message}`);

  res.status(200).json({ success: true, data: { unreadCount: count ?? 0 } });
});

/**
 * PUT /api/notifications/:id/read
 * Mark a single notification as read. Scoped to recipient_id so one user
 * can never mark (or even discover the existence of) another user's
 * notification by guessing an id.
 */
exports.markRead = asyncHandler(async (req, res) => {
  const userId = req.user.userId;
  const { id } = req.params;

  const { data, error } = await supabase
    .from('notifications')
    .update({ is_read: true, read_at: new Date().toISOString() })
    .eq('id', id)
    .eq('recipient_id', userId)
    .select()
    .single();

  if (error || !data) {
    if (error && error.code !== 'PGRST116') {
      throw new DatabaseError(`Failed to mark notification as read: ${error.message}`);
    }
    throw new NotFoundError('Notification');
  }

  res.status(200).json({ success: true, data });
});

/**
 * PUT /api/notifications/read-all
 * Mark every unread notification for the current user as read — the
 * "mark all read" action on the Notifications screen.
 */
exports.markAllRead = asyncHandler(async (req, res) => {
  const userId = req.user.userId;

  const { data, error } = await supabase
    .from('notifications')
    .update({ is_read: true, read_at: new Date().toISOString() })
    .eq('recipient_id', userId)
    .eq('is_read', false)
    .select('id');

  if (error) throw new DatabaseError(`Failed to mark notifications as read: ${error.message}`);

  res.status(200).json({ success: true, data: { updated: data?.length ?? 0 } });
});

/**
 * DELETE /api/notifications/:id
 * Remove a single notification from the current user's inbox.
 */
exports.deleteNotification = asyncHandler(async (req, res) => {
  const userId = req.user.userId;
  const { id } = req.params;

  const { data, error } = await supabase
    .from('notifications')
    .delete()
    .eq('id', id)
    .eq('recipient_id', userId)
    .select('id')
    .single();

  if (error || !data) {
    if (error && error.code !== 'PGRST116') {
      throw new DatabaseError(`Failed to delete notification: ${error.message}`);
    }
    throw new NotFoundError('Notification');
  }

  res.status(200).json({ success: true, message: 'Notification deleted' });
});
