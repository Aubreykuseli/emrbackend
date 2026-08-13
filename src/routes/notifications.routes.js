const express = require('express');
const { authenticate } = require('../middleware/auth');
const notificationsController = require('../controllers/notifications.controller');

const router = express.Router();

/**
 * Notifications Routes
 * Personal in-app notification inbox — every route just needs a valid
 * session (no authorize() role gate): every role sees their own bell
 * icon and their own notifications only, enforced in the controller via
 * recipient_id = req.user.userId on every query.
 */

/**
 * GET /api/notifications
 * List the current user's notifications (paginated, newest first).
 */
router.get('/', authenticate, notificationsController.listNotifications);

/**
 * GET /api/notifications/unread-count
 * Unread count only — this is the one the bell icon polls.
 */
router.get('/unread-count', authenticate, notificationsController.getUnreadCount);

/**
 * PUT /api/notifications/read-all
 * Mark every unread notification as read.
 * NOTE: registered before '/:id/read' so 'read-all' is never swallowed
 * by the ':id' param route.
 */
router.put('/read-all', authenticate, notificationsController.markAllRead);

/**
 * PUT /api/notifications/:id/read
 * Mark a single notification as read.
 */
router.put('/:id/read', authenticate, notificationsController.markRead);

/**
 * DELETE /api/notifications/:id
 * Remove a single notification from the inbox.
 */
router.delete('/:id', authenticate, notificationsController.deleteNotification);

module.exports = router;
