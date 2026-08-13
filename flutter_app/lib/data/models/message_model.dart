/// Models for the internal staff messaging feature.
/// Backed by /api/messages/* (see api/src/controllers/messages.controller.js).

class ConversationType {
  static const direct = 'direct';
  static const group = 'group';
  static const broadcast = 'broadcast';
}

/// A row in the current user's message inbox (GET /api/messages/conversations).
class ConversationSummary {
  final String id;
  final String type;
  final String title;
  final DateTime? lastMessageAt;
  final String? lastMessagePreview;
  final int unreadCount;
  final bool isMuted;
  final bool isOwner;
  final int participantCount;
  final List<ConversationParticipant> otherParticipants;

  ConversationSummary({
    required this.id,
    required this.type,
    required this.title,
    this.lastMessageAt,
    this.lastMessagePreview,
    required this.unreadCount,
    required this.isMuted,
    required this.isOwner,
    required this.participantCount,
    required this.otherParticipants,
  });

  factory ConversationSummary.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic v) => v == null ? null : DateTime.tryParse(v.toString());
    return ConversationSummary(
      id: (json['id'] ?? '').toString(),
      type: (json['type'] ?? ConversationType.direct).toString(),
      title: (json['title'] ?? '').toString(),
      lastMessageAt: parseDate(json['lastMessageAt']),
      lastMessagePreview: json['lastMessagePreview']?.toString(),
      unreadCount: (json['unreadCount'] as num?)?.toInt() ?? 0,
      isMuted: json['isMuted'] == true,
      isOwner: json['isOwner'] == true,
      participantCount: (json['participantCount'] as num?)?.toInt() ?? 0,
      otherParticipants: ((json['otherParticipants'] as List<dynamic>?) ?? [])
          .map((p) => ConversationParticipant.fromJson(p as Map<String, dynamic>))
          .toList(),
    );
  }
}

class ConversationParticipant {
  final String id;
  final String? name;
  final String? role;
  final String participantRole;

  ConversationParticipant({
    required this.id,
    this.name,
    this.role,
    this.participantRole = 'member',
  });

  factory ConversationParticipant.fromJson(Map<String, dynamic> json) {
    return ConversationParticipant(
      id: (json['id'] ?? '').toString(),
      name: json['name']?.toString(),
      role: json['role']?.toString(),
      participantRole: (json['participantRole'] ?? 'member').toString(),
    );
  }
}

/// Full conversation metadata returned alongside a page of messages.
class ConversationDetail {
  final String id;
  final String type;
  final String? title;
  final String? createdBy;
  final Map<String, dynamic>? broadcastAudience;
  final bool canPost;
  final List<ConversationParticipant> participants;

  ConversationDetail({
    required this.id,
    required this.type,
    this.title,
    this.createdBy,
    this.broadcastAudience,
    required this.canPost,
    required this.participants,
  });

  factory ConversationDetail.fromJson(Map<String, dynamic> json) {
    return ConversationDetail(
      id: (json['id'] ?? '').toString(),
      type: (json['type'] ?? ConversationType.direct).toString(),
      title: json['title']?.toString(),
      createdBy: json['createdBy']?.toString(),
      broadcastAudience: json['broadcastAudience'] as Map<String, dynamic>?,
      canPost: json['canPost'] != false,
      participants: ((json['participants'] as List<dynamic>?) ?? [])
          .map((p) => ConversationParticipant.fromJson(p as Map<String, dynamic>))
          .toList(),
    );
  }
}

class MessageModel {
  final String id;
  final String conversationId;
  final String? senderId;
  final String? senderName;
  final String? senderRole;
  final String? body;
  final bool isDeleted;
  final bool isMine;
  final DateTime? editedAt;
  final DateTime createdAt;

  MessageModel({
    required this.id,
    required this.conversationId,
    this.senderId,
    this.senderName,
    this.senderRole,
    this.body,
    required this.isDeleted,
    required this.isMine,
    this.editedAt,
    required this.createdAt,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic v) => v == null ? null : DateTime.tryParse(v.toString());
    return MessageModel(
      id: (json['id'] ?? '').toString(),
      conversationId: (json['conversationId'] ?? '').toString(),
      senderId: json['senderId']?.toString(),
      senderName: json['senderName']?.toString(),
      senderRole: json['senderRole']?.toString(),
      body: json['body']?.toString(),
      isDeleted: json['isDeleted'] == true,
      isMine: json['isMine'] == true,
      editedAt: parseDate(json['editedAt']),
      createdAt: parseDate(json['createdAt']) ?? DateTime.now(),
    );
  }
}

class MessagePage {
  final List<MessageModel> messages;
  final ConversationDetail conversation;
  final int currentPage;
  final int totalPages;

  MessagePage({
    required this.messages,
    required this.conversation,
    required this.currentPage,
    required this.totalPages,
  });
}

/// Row in the "new message" recipient picker (GET /api/messages/directory).
class DirectoryUser {
  final String id;
  final String fullName;
  final String email;
  final String role;
  final String? departmentId;

  DirectoryUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    this.departmentId,
  });

  factory DirectoryUser.fromJson(Map<String, dynamic> json) {
    return DirectoryUser(
      id: (json['id'] ?? '').toString(),
      fullName: (json['full_name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      role: (json['role'] ?? '').toString(),
      departmentId: json['department_id']?.toString(),
    );
  }
}

class BroadcastAudience {
  final String type; // 'all' | 'roles' | 'department'
  final List<String>? roles;
  final String? departmentId;

  const BroadcastAudience.all()
      : type = 'all',
        roles = null,
        departmentId = null;

  const BroadcastAudience.roles(this.roles)
      : type = 'roles',
        departmentId = null;

  const BroadcastAudience.department(this.departmentId)
      : type = 'department',
        roles = null;

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      if (roles != null) 'roles': roles,
      if (departmentId != null) 'departmentId': departmentId,
    };
  }
}
