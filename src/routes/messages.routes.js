const express = require('express');
const { authenticate, authorize } = require('../middleware/auth');
const { validate } = require('../utils/validators');
const {
  messageDirectorySchema,
  messageConversationCreateSchema,
  messageConversationParticipantsAddSchema,
  messageSendSchema,
  messageListQuerySchema,
  messageBroadcastCreateSchema,
} = require('../utils/validators');
const { ADMIN_ROLES } = require('../utils/constants');
const messagesController = require('../controllers/messages.controller');

const router = express.Router();

/**
 * Messages Routes
 * Internal staff messaging — direct/group threads any authenticated
 * staff member can start, plus admin broadcasts. Every route requires a
 * valid session; conversation-scoped routes additionally re-check
 * membership in the controller (message_conversation_participants) —
 * there is no role gate on messaging itself, only on who may broadcast.
 */

/**
 * GET /api/messages/directory
 * Recipient picker for "new message" — any active staff account.
 */
router.get('/directory', authenticate, validate(messageDirectorySchema), messagesController.getDirectory);

/**
 * GET /api/messages/conversations
 * The current user's inbox.
 */
router.get('/conversations', authenticate, messagesController.listConversations);

/**
 * POST /api/messages/conversations
 * Start (or reuse) a direct/group conversation.
 */
router.post(
  '/conversations',
  authenticate,
  validate(messageConversationCreateSchema),
  messagesController.createConversation
);

/**
 * GET /api/messages/unread-count
 * Total unread across every conversation — polled by the header icon.
 */
router.get('/unread-count', authenticate, messagesController.getUnreadCount);

/**
 * POST /api/messages/broadcast
 * Admins only. NOTE: registered before '/conversations/:id' style routes
 * matter less here since the path is distinct, but kept alongside the
 * rest of the fixed-path routes for readability.
 */
router.post(
  '/broadcast',
  authenticate,
  authorize(...ADMIN_ROLES),
  validate(messageBroadcastCreateSchema),
  messagesController.createBroadcast
);

/**
 * GET /api/messages/broadcast/:id/stats
 * Read-receipt summary — creator or any admin (checked in controller).
 */
router.get('/broadcast/:id/stats', authenticate, messagesController.getBroadcastStats);

/**
 * POST /api/messages/conversations/:id/participants
 * Add participants to a group conversation (owner or admin).
 */
router.post(
  '/conversations/:id/participants',
  authenticate,
  validate(messageConversationParticipantsAddSchema),
  messagesController.addParticipants
);

/**
 * DELETE /api/messages/conversations/:id/leave
 * Leave a group conversation.
 */
router.delete('/conversations/:id/leave', authenticate, messagesController.leaveConversation);

/**
 * PUT /api/messages/conversations/:id/read
 * Mark a conversation as read without opening it.
 */
router.put('/conversations/:id/read', authenticate, messagesController.markConversationRead);

/**
 * GET /api/messages/conversations/:id/messages
 * Paginated message history — opening page 1 marks the thread read.
 */
router.get(
  '/conversations/:id/messages',
  authenticate,
  validate(messageListQuerySchema),
  messagesController.listMessages
);

/**
 * POST /api/messages/conversations/:id/messages
 * Send a message into a conversation.
 */
router.post(
  '/conversations/:id/messages',
  authenticate,
  validate(messageSendSchema),
  messagesController.sendMessage
);

/**
 * DELETE /api/messages/messages/:messageId
 * Soft-delete a message (sender or admin).
 */
router.delete('/messages/:messageId', authenticate, messagesController.deleteMessage);

module.exports = router;
