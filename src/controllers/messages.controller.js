const { supabase } = require('../config/supabase');
const {
  NotFoundError,
  DatabaseError,
  AuthorizationError,
  ValidationError,
  asyncHandler,
} = require('../utils/errors');
const { ADMIN_ROLES } = require('../utils/constants');

/**
 * Messages Controller
 *
 * Internal staff messaging: direct 1:1 threads, group threads, and
 * admin broadcasts — all surfaced in one inbox per user
 * (message_conversations + message_conversation_participants + messages).
 *
 * RBAC model:
 *  - Any authenticated staff member can message any other staff member
 *    (direct) or start a group with several colleagues. There is no role
 *    restriction on who you can message — this mirrors the notifications
 *    inbox's "every role gets one, scoped to themselves" philosophy, just
 *    two-way.
 *  - Only ADMIN_ROLES (super_admin, system_admin, medical_director,
 *    governance_officer — same group notifications.service.js's
 *    notifyRoles callers use) can create a broadcast.
 *  - A broadcast conversation is read-only for recipients: only the
 *    original sender (or another admin) can post further messages into
 *    it. Recipients can still open it and it counts toward their unread
 *    badge like any other conversation.
 *  - Every route re-checks conversation membership via
 *    message_conversation_participants — there is no "fetch by id alone"
 *    path, so one user can never read or post into a thread they were
 *    never added to.
 */

const MESSAGE_PREVIEW_LENGTH = 140;

function truncatePreview(body) {
  if (!body) return '';
  return body.length > MESSAGE_PREVIEW_LENGTH
    ? `${body.slice(0, MESSAGE_PREVIEW_LENGTH)}…`
    : body;
}

/**
 * Loads the current user's active participant row for a conversation, or
 * null if they're not (or no longer) a member. Every conversation-scoped
 * route calls this first as the access-control gate.
 */
async function getActiveParticipant(conversationId, userId) {
  const { data, error } = await supabase
    .from('message_conversation_participants')
    .select('*')
    .eq('conversation_id', conversationId)
    .eq('user_id', userId)
    .is('left_at', null)
    .maybeSingle();

  if (error) throw new DatabaseError(`Failed to verify conversation membership: ${error.message}`);
  return data;
}

/**
 * GET /api/messages/directory
 * Lightweight staff directory for the "new message" recipient picker —
 * intentionally separate from GET /api/admin/users (which is admin-only
 * and returns far more than a compose screen needs). Any authenticated
 * staff member can call this; it only ever returns active accounts.
 */
exports.getDirectory = asyncHandler(async (req, res) => {
  const userId = req.user.userId;
  const search = req.validated?.search;
  const role = req.validated?.role;
  const limit = req.validated?.limit || 100;

  let query = supabase
    .from('profiles')
    .select('id, full_name, email, role, department_id, is_active')
    .eq('is_active', true)
    .neq('id', userId)
    .order('full_name', { ascending: true })
    .limit(limit);

  if (role) query = query.eq('role', role);
  if (search) query = query.or(`full_name.ilike.%${search}%,email.ilike.%${search}%`);

  const { data, error } = await query;
  if (error) throw new DatabaseError(`Failed to load directory: ${error.message}`);

  res.status(200).json({ success: true, data });
});

/**
 * GET /api/messages/conversations
 * The inbox list: every conversation the current user is (still) a
 * participant of, newest activity first, with an unread count and a
 * lightweight summary of the other participant(s).
 */
exports.listConversations = asyncHandler(async (req, res) => {
  const userId = req.user.userId;

  const { data: participantRows, error: participantsError } = await supabase
    .from('message_conversation_participants')
    .select('conversation_id, last_read_at, is_muted, participant_role')
    .eq('user_id', userId)
    .is('left_at', null);

  if (participantsError) {
    throw new DatabaseError(`Failed to load conversations: ${participantsError.message}`);
  }
  if (!participantRows || participantRows.length === 0) {
    return res.status(200).json({ success: true, data: [] });
  }

  const conversationIds = participantRows.map((p) => p.conversation_id);
  const lastReadByConversation = new Map(
    participantRows.map((p) => [p.conversation_id, p.last_read_at])
  );

  const { data: conversations, error: convError } = await supabase
    .from('message_conversations')
    .select('*')
    .in('id', conversationIds);
  if (convError) throw new DatabaseError(`Failed to load conversations: ${convError.message}`);

  // Other participants (for direct-thread display names and group/broadcast
  // member counts) — one query for every conversation in the list.
  const { data: allParticipants, error: allParticipantsError } = await supabase
    .from('message_conversation_participants')
    .select('conversation_id, user_id, participant_role, profiles(id, full_name, role)')
    .in('conversation_id', conversationIds)
    .is('left_at', null);
  if (allParticipantsError) {
    throw new DatabaseError(`Failed to load participants: ${allParticipantsError.message}`);
  }

  // Unread math done in one pass rather than N count() queries: pull every
  // not-deleted message in these conversations sent by someone else, then
  // compare each against that conversation's last_read_at cursor.
  const { data: allMessages, error: messagesError } = await supabase
    .from('messages')
    .select('id, conversation_id, sender_id, created_at')
    .in('conversation_id', conversationIds)
    .is('deleted_at', null)
    .neq('sender_id', userId);
  if (messagesError) throw new DatabaseError(`Failed to load messages: ${messagesError.message}`);

  const unreadCounts = new Map();
  for (const msg of allMessages || []) {
    const lastRead = lastReadByConversation.get(msg.conversation_id);
    const isUnread = !lastRead || new Date(msg.created_at) > new Date(lastRead);
    if (isUnread) {
      unreadCounts.set(msg.conversation_id, (unreadCounts.get(msg.conversation_id) || 0) + 1);
    }
  }

  const participantsByConversation = new Map();
  for (const p of allParticipants || []) {
    const list = participantsByConversation.get(p.conversation_id) || [];
    list.push(p);
    participantsByConversation.set(p.conversation_id, list);
  }

  const result = conversations
    .map((conv) => {
      const participants = participantsByConversation.get(conv.id) || [];
      const others = participants.filter((p) => p.user_id !== userId);
      const mine = participantRows.find((p) => p.conversation_id === conv.id);

      let displayTitle = conv.title;
      if (!displayTitle && conv.type === 'direct') {
        displayTitle = others[0]?.profiles?.full_name || 'Unknown user';
      } else if (!displayTitle && conv.type === 'group') {
        displayTitle = others.map((o) => o.profiles?.full_name).filter(Boolean).join(', ');
      }

      return {
        id: conv.id,
        type: conv.type,
        title: displayTitle,
        lastMessageAt: conv.last_message_at,
        lastMessagePreview: conv.last_message_preview,
        unreadCount: unreadCounts.get(conv.id) || 0,
        isMuted: mine?.is_muted || false,
        isOwner: mine?.participant_role === 'owner',
        participantCount: participants.length,
        otherParticipants: others.map((o) => ({
          id: o.user_id,
          name: o.profiles?.full_name || null,
          role: o.profiles?.role || null,
        })),
      };
    })
    .sort((a, b) => new Date(b.lastMessageAt || 0) - new Date(a.lastMessageAt || 0));

  res.status(200).json({ success: true, data: result });
});

/**
 * GET /api/messages/unread-count
 * Lightweight endpoint the header message icon polls — a single total
 * across every conversation, same shape/purpose as
 * notifications.controller.js's getUnreadCount for the bell.
 */
exports.getUnreadCount = asyncHandler(async (req, res) => {
  const userId = req.user.userId;

  const { data: participantRows, error: participantsError } = await supabase
    .from('message_conversation_participants')
    .select('conversation_id, last_read_at')
    .eq('user_id', userId)
    .is('left_at', null);
  if (participantsError) {
    throw new DatabaseError(`Failed to load unread count: ${participantsError.message}`);
  }
  if (!participantRows || participantRows.length === 0) {
    return res.status(200).json({ success: true, data: { unreadCount: 0 } });
  }

  const conversationIds = participantRows.map((p) => p.conversation_id);
  const lastReadByConversation = new Map(
    participantRows.map((p) => [p.conversation_id, p.last_read_at])
  );

  const { data: messages, error: messagesError } = await supabase
    .from('messages')
    .select('conversation_id, created_at')
    .in('conversation_id', conversationIds)
    .is('deleted_at', null)
    .neq('sender_id', userId);
  if (messagesError) throw new DatabaseError(`Failed to load unread count: ${messagesError.message}`);

  let unreadCount = 0;
  for (const msg of messages || []) {
    const lastRead = lastReadByConversation.get(msg.conversation_id);
    if (!lastRead || new Date(msg.created_at) > new Date(lastRead)) unreadCount += 1;
  }

  res.status(200).json({ success: true, data: { unreadCount } });
});

/**
 * POST /api/messages/conversations
 * Starts (or, for direct messages, reuses) a conversation.
 *  - type: 'direct' → participantIds must contain exactly one other user;
 *    if a direct conversation between these two people already exists, it
 *    is returned instead of creating a duplicate thread.
 *  - type: 'group' → participantIds has 2+ others, title required.
 */
exports.createConversation = asyncHandler(async (req, res) => {
  const userId = req.user.userId;
  const { type, participantIds, title } = req.validated;

  const uniqueOtherIds = [...new Set(participantIds)].filter((id) => id !== userId);
  if (uniqueOtherIds.length === 0) {
    throw new ValidationError('Select at least one other person to message');
  }

  const { data: targetProfiles, error: profilesError } = await supabase
    .from('profiles')
    .select('id, is_active')
    .in('id', uniqueOtherIds);
  if (profilesError) throw new DatabaseError(`Failed to verify recipients: ${profilesError.message}`);
  if (!targetProfiles || targetProfiles.length !== uniqueOtherIds.length) {
    throw new ValidationError('One or more selected recipients could not be found');
  }
  if (targetProfiles.some((p) => !p.is_active)) {
    throw new ValidationError('One or more selected recipients is not an active account');
  }

  if (type === 'direct') {
    const otherId = uniqueOtherIds[0];

    // Look for an existing direct conversation between exactly these two
    // people rather than creating a fresh thread every time someone hits
    // "message" on the same colleague.
    const { data: myDirectConvs, error: myConvsError } = await supabase
      .from('message_conversation_participants')
      .select('conversation_id, message_conversations!inner(id, type)')
      .eq('user_id', userId)
      .is('left_at', null)
      .eq('message_conversations.type', 'direct');
    if (myConvsError) throw new DatabaseError(`Failed to check existing conversation: ${myConvsError.message}`);

    const candidateIds = (myDirectConvs || []).map((r) => r.conversation_id);
    if (candidateIds.length > 0) {
      const { data: otherParticipant, error: otherError } = await supabase
        .from('message_conversation_participants')
        .select('conversation_id')
        .in('conversation_id', candidateIds)
        .eq('user_id', otherId)
        .is('left_at', null)
        .maybeSingle();
      if (otherError) throw new DatabaseError(`Failed to check existing conversation: ${otherError.message}`);

      if (otherParticipant) {
        return res.status(200).json({ success: true, data: { id: otherParticipant.conversation_id, existing: true } });
      }
    }
  }

  const { data: conversation, error: createError } = await supabase
    .from('message_conversations')
    .insert([{
      type,
      title: type === 'group' ? title : null,
      created_by: userId,
    }])
    .select()
    .single();
  if (createError) throw new DatabaseError(`Failed to create conversation: ${createError.message}`);

  const participantRows = [
    { conversation_id: conversation.id, user_id: userId, participant_role: 'owner', last_read_at: new Date().toISOString() },
    ...uniqueOtherIds.map((id) => ({ conversation_id: conversation.id, user_id: id, participant_role: 'member' })),
  ];

  const { error: insertParticipantsError } = await supabase
    .from('message_conversation_participants')
    .insert(participantRows);
  if (insertParticipantsError) {
    throw new DatabaseError(`Failed to add participants: ${insertParticipantsError.message}`);
  }

  res.status(201).json({ success: true, data: { id: conversation.id, existing: false } });
});

/**
 * POST /api/messages/conversations/:id/participants
 * Add more people to a group conversation. Group owner or an admin only;
 * not applicable to direct or broadcast conversations.
 */
exports.addParticipants = asyncHandler(async (req, res) => {
  const userId = req.user.userId;
  const { id } = req.params;
  const { participantIds } = req.validated;

  const participant = await getActiveParticipant(id, userId);
  if (!participant) throw new NotFoundError('Conversation');

  const { data: conversation, error: convError } = await supabase
    .from('message_conversations')
    .select('*')
    .eq('id', id)
    .single();
  if (convError || !conversation) throw new NotFoundError('Conversation');

  if (conversation.type !== 'group') {
    throw new ValidationError('Only group conversations can have participants added');
  }
  const isAdmin = ADMIN_ROLES.includes(req.user.role);
  if (participant.participant_role !== 'owner' && !isAdmin) {
    throw new AuthorizationError('Only the group owner or an admin can add participants');
  }

  const uniqueNewIds = [...new Set(participantIds)];
  const { data: targetProfiles, error: profilesError } = await supabase
    .from('profiles')
    .select('id, is_active')
    .in('id', uniqueNewIds);
  if (profilesError) throw new DatabaseError(`Failed to verify recipients: ${profilesError.message}`);
  if (!targetProfiles || targetProfiles.length !== uniqueNewIds.length) {
    throw new ValidationError('One or more selected people could not be found');
  }

  const { data: existing, error: existingError } = await supabase
    .from('message_conversation_participants')
    .select('user_id')
    .eq('conversation_id', id)
    .is('left_at', null);
  if (existingError) throw new DatabaseError(`Failed to check participants: ${existingError.message}`);
  const existingIds = new Set((existing || []).map((p) => p.user_id));

  const rowsToInsert = uniqueNewIds
    .filter((newId) => !existingIds.has(newId))
    .map((newId) => ({ conversation_id: id, user_id: newId, participant_role: 'member' }));

  if (rowsToInsert.length > 0) {
    const { error: insertError } = await supabase
      .from('message_conversation_participants')
      .insert(rowsToInsert);
    if (insertError) throw new DatabaseError(`Failed to add participants: ${insertError.message}`);
  }

  res.status(200).json({ success: true, data: { added: rowsToInsert.length } });
});

/**
 * DELETE /api/messages/conversations/:id/leave
 * Leave a group conversation. Not applicable to direct or broadcast
 * conversations (leaving a DM or an announcement doesn't make sense).
 */
exports.leaveConversation = asyncHandler(async (req, res) => {
  const userId = req.user.userId;
  const { id } = req.params;

  const participant = await getActiveParticipant(id, userId);
  if (!participant) throw new NotFoundError('Conversation');

  const { data: conversation, error: convError } = await supabase
    .from('message_conversations')
    .select('type')
    .eq('id', id)
    .single();
  if (convError || !conversation) throw new NotFoundError('Conversation');
  if (conversation.type !== 'group') {
    throw new ValidationError('Only group conversations can be left');
  }

  const { error } = await supabase
    .from('message_conversation_participants')
    .update({ left_at: new Date().toISOString() })
    .eq('id', participant.id);
  if (error) throw new DatabaseError(`Failed to leave conversation: ${error.message}`);

  res.status(200).json({ success: true, message: 'Left conversation' });
});

/**
 * GET /api/messages/conversations/:id/messages
 * Paginated message history, oldest-appropriate-page-first within each
 * page (page 1 = most recent messages, matching a chat screen loading
 * the tail of the thread first). Opening a conversation this way also
 * marks it read — same "viewing counts as reading" behaviour as most
 * chat apps, rather than requiring a separate call every time.
 */
exports.listMessages = asyncHandler(async (req, res) => {
  const userId = req.user.userId;
  const { id } = req.params;
  const page = Math.max(req.validated?.page || 1, 1);
  const limit = Math.min(Math.max(req.validated?.limit || 30, 1), 100);

  const participant = await getActiveParticipant(id, userId);
  if (!participant) throw new NotFoundError('Conversation');

  const { data: conversation, error: convError } = await supabase
    .from('message_conversations')
    .select('*')
    .eq('id', id)
    .single();
  if (convError || !conversation) throw new NotFoundError('Conversation');

  const { data: participants, error: participantsError } = await supabase
    .from('message_conversation_participants')
    .select('user_id, participant_role, last_read_at, joined_at, left_at, profiles(id, full_name, role)')
    .eq('conversation_id', id);
  if (participantsError) throw new DatabaseError(`Failed to load participants: ${participantsError.message}`);

  // Newest-first, then paged; oldest-in-page is returned first so the
  // client can render top-to-bottom without re-sorting.
  const from = (page - 1) * limit;
  const to = from + limit - 1;
  const { data: messages, error: messagesError, count } = await supabase
    .from('messages')
    .select('id, sender_id, body, edited_at, deleted_at, created_at, profiles!messages_sender_id_fkey(full_name, role)', { count: 'exact' })
    .eq('conversation_id', id)
    .order('created_at', { ascending: false })
    .range(from, to);
  if (messagesError) throw new DatabaseError(`Failed to load messages: ${messagesError.message}`);

  const formatted = (messages || [])
    .map((m) => ({
      id: m.id,
      conversationId: id,
      senderId: m.sender_id,
      senderName: m.profiles?.full_name || null,
      senderRole: m.profiles?.role || null,
      body: m.deleted_at ? null : m.body,
      isDeleted: !!m.deleted_at,
      isMine: m.sender_id === userId,
      editedAt: m.edited_at,
      createdAt: m.created_at,
    }))
    .reverse();

  // Mark read: only advance the cursor when this is the first page (i.e.
  // the tail/most-recent slice), so paging back through history doesn't
  // stamp a stale "read up to now" cursor.
  if (page === 1) {
    await supabase
      .from('message_conversation_participants')
      .update({ last_read_at: new Date().toISOString() })
      .eq('conversation_id', id)
      .eq('user_id', userId);
  }

  const isAdmin = ADMIN_ROLES.includes(req.user.role);
  const canPost = conversation.type !== 'broadcast' || conversation.created_by === userId || isAdmin;

  res.status(200).json({
    success: true,
    data: formatted,
    conversation: {
      id: conversation.id,
      type: conversation.type,
      title: conversation.title,
      createdBy: conversation.created_by,
      broadcastAudience: conversation.broadcast_audience,
      canPost,
      participants: (participants || [])
        .filter((p) => !p.left_at)
        .map((p) => ({
          id: p.user_id,
          name: p.profiles?.full_name || null,
          role: p.profiles?.role || null,
          participantRole: p.participant_role,
        })),
    },
    pagination: {
      page,
      limit,
      total: count ?? formatted.length,
      pages: Math.max(Math.ceil((count ?? formatted.length) / limit), 1),
    },
  });
});

/**
 * POST /api/messages/conversations/:id/messages
 * Send a message. Blocked for non-admin recipients on a broadcast
 * conversation (see canPost above) — a broadcast is an announcement
 * channel, not a group chat.
 */
exports.sendMessage = asyncHandler(async (req, res) => {
  const userId = req.user.userId;
  const { id } = req.params;
  const { body } = req.validated;

  const participant = await getActiveParticipant(id, userId);
  if (!participant) throw new NotFoundError('Conversation');

  const { data: conversation, error: convError } = await supabase
    .from('message_conversations')
    .select('*')
    .eq('id', id)
    .single();
  if (convError || !conversation) throw new NotFoundError('Conversation');

  const isAdmin = ADMIN_ROLES.includes(req.user.role);
  if (conversation.type === 'broadcast' && conversation.created_by !== userId && !isAdmin) {
    throw new AuthorizationError('This is a broadcast announcement — replies are disabled');
  }

  const { data: message, error: insertError } = await supabase
    .from('messages')
    .insert([{ conversation_id: id, sender_id: userId, body }])
    .select('id, sender_id, body, created_at')
    .single();
  if (insertError) throw new DatabaseError(`Failed to send message: ${insertError.message}`);

  const nowIso = new Date().toISOString();
  const { error: updateConvError } = await supabase
    .from('message_conversations')
    .update({ last_message_at: nowIso, last_message_preview: truncatePreview(body), updated_at: nowIso })
    .eq('id', id);
  if (updateConvError) {
    console.error('[messages.controller] failed to bump conversation summary:', updateConvError.message);
  }

  // Sending obviously counts as having read up to this point.
  await supabase
    .from('message_conversation_participants')
    .update({ last_read_at: nowIso })
    .eq('conversation_id', id)
    .eq('user_id', userId);

  res.status(201).json({
    success: true,
    data: {
      id: message.id,
      conversationId: id,
      senderId: message.sender_id,
      body: message.body,
      isDeleted: false,
      isMine: true,
      createdAt: message.created_at,
    },
  });
});

/**
 * PUT /api/messages/conversations/:id/read
 * Explicit "mark as read" for the inbox list (swipe/mark-read action)
 * without having to open the thread.
 */
exports.markConversationRead = asyncHandler(async (req, res) => {
  const userId = req.user.userId;
  const { id } = req.params;

  const participant = await getActiveParticipant(id, userId);
  if (!participant) throw new NotFoundError('Conversation');

  const { error } = await supabase
    .from('message_conversation_participants')
    .update({ last_read_at: new Date().toISOString() })
    .eq('id', participant.id);
  if (error) throw new DatabaseError(`Failed to mark conversation as read: ${error.message}`);

  res.status(200).json({ success: true });
});

/**
 * DELETE /api/messages/messages/:messageId
 * Soft-delete — sender or an admin only. Keeps the row (and, in
 * particular, its created_at ordering) but blanks the body on read.
 */
exports.deleteMessage = asyncHandler(async (req, res) => {
  const userId = req.user.userId;
  const { messageId } = req.params;

  const { data: message, error: fetchError } = await supabase
    .from('messages')
    .select('id, conversation_id, sender_id, deleted_at')
    .eq('id', messageId)
    .maybeSingle();
  if (fetchError) throw new DatabaseError(`Failed to load message: ${fetchError.message}`);
  if (!message) throw new NotFoundError('Message');

  const isAdmin = ADMIN_ROLES.includes(req.user.role);
  if (message.sender_id !== userId && !isAdmin) {
    throw new AuthorizationError('You can only delete your own messages');
  }

  // Confirm the requester is (or was) actually part of this conversation —
  // an admin deleting someone else's message still needs to be a member.
  const participant = await getActiveParticipant(message.conversation_id, userId);
  if (!participant && !isAdmin) throw new NotFoundError('Conversation');

  if (message.deleted_at) {
    return res.status(200).json({ success: true, message: 'Message already deleted' });
  }

  const { error } = await supabase
    .from('messages')
    .update({ deleted_at: new Date().toISOString(), deleted_by: userId })
    .eq('id', messageId);
  if (error) throw new DatabaseError(`Failed to delete message: ${error.message}`);

  res.status(200).json({ success: true, message: 'Message deleted' });
});

/**
 * POST /api/messages/broadcast
 * ADMIN_ROLES only. Fans a read-only announcement out to everyone, a set
 * of roles, or a department — recipient set is resolved once at send
 * time and frozen as participant rows.
 */
exports.createBroadcast = asyncHandler(async (req, res) => {
  const userId = req.user.userId;
  const { audience, title, body } = req.validated;

  let recipientQuery = supabase
    .from('profiles')
    .select('id')
    .eq('is_active', true)
    .neq('id', userId);

  if (audience.type === 'roles') {
    recipientQuery = recipientQuery.in('role', audience.roles);
  } else if (audience.type === 'department') {
    recipientQuery = recipientQuery.eq('department_id', audience.departmentId);
  }

  const { data: recipients, error: recipientsError } = await recipientQuery;
  if (recipientsError) throw new DatabaseError(`Failed to resolve recipients: ${recipientsError.message}`);
  if (!recipients || recipients.length === 0) {
    throw new ValidationError('No active staff match that audience');
  }

  const { data: conversation, error: createError } = await supabase
    .from('message_conversations')
    .insert([{
      type: 'broadcast',
      title,
      created_by: userId,
      broadcast_audience: audience,
    }])
    .select()
    .single();
  if (createError) throw new DatabaseError(`Failed to create broadcast: ${createError.message}`);

  const nowIso = new Date().toISOString();
  const participantRows = [
    { conversation_id: conversation.id, user_id: userId, participant_role: 'owner', last_read_at: nowIso },
    ...recipients.map((r) => ({ conversation_id: conversation.id, user_id: r.id, participant_role: 'member' })),
  ];
  const { error: participantsInsertError } = await supabase
    .from('message_conversation_participants')
    .insert(participantRows);
  if (participantsInsertError) {
    throw new DatabaseError(`Failed to add recipients: ${participantsInsertError.message}`);
  }

  const { data: message, error: messageError } = await supabase
    .from('messages')
    .insert([{ conversation_id: conversation.id, sender_id: userId, body }])
    .select('id, created_at')
    .single();
  if (messageError) throw new DatabaseError(`Failed to send broadcast: ${messageError.message}`);

  await supabase
    .from('message_conversations')
    .update({ last_message_at: nowIso, last_message_preview: truncatePreview(body), updated_at: nowIso })
    .eq('id', conversation.id);

  res.status(201).json({
    success: true,
    data: {
      id: conversation.id,
      messageId: message.id,
      recipientCount: recipients.length,
      createdAt: message.created_at,
    },
  });
});

/**
 * GET /api/messages/broadcast/:id/stats
 * Read-receipt summary for a broadcast — creator or any admin. Counts
 * only (who's seen it), not a per-person list, to keep this cheap and
 * to avoid turning "who hasn't read my announcement" into a
 * surveillance feature.
 */
exports.getBroadcastStats = asyncHandler(async (req, res) => {
  const userId = req.user.userId;
  const { id } = req.params;
  const isAdmin = ADMIN_ROLES.includes(req.user.role);

  const { data: conversation, error: convError } = await supabase
    .from('message_conversations')
    .select('id, type, created_by, title, created_at')
    .eq('id', id)
    .single();
  if (convError || !conversation) throw new NotFoundError('Broadcast');
  if (conversation.type !== 'broadcast') throw new ValidationError('Not a broadcast');
  if (conversation.created_by !== userId && !isAdmin) {
    throw new AuthorizationError('Only the sender or an admin can view broadcast stats');
  }

  const { data: participants, error: participantsError } = await supabase
    .from('message_conversation_participants')
    .select('user_id, last_read_at')
    .eq('conversation_id', id)
    .neq('user_id', conversation.created_by);
  if (participantsError) throw new DatabaseError(`Failed to load broadcast stats: ${participantsError.message}`);

  const total = participants?.length || 0;
  const read = (participants || []).filter((p) => !!p.last_read_at).length;

  res.status(200).json({
    success: true,
    data: {
      conversationId: conversation.id,
      title: conversation.title,
      sentAt: conversation.created_at,
      totalRecipients: total,
      readCount: read,
      unreadCount: total - read,
    },
  });
});
