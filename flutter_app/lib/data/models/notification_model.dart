/// Model for a single row in the current user's notification inbox.
/// Backed by GET /api/notifications (see api/src/controllers/notifications.controller.js).
class NotificationSeverity {
  static const info = 'info';
  static const warning = 'warning';
  static const critical = 'critical';
}

class NotificationModel {
  final String id;
  final String type;
  final String severity;
  final String title;
  final String message;
  final String? link;
  final String? relatedId;
  final String? relatedType;
  final bool isRead;
  final DateTime? readAt;
  final DateTime createdAt;

  NotificationModel({
    required this.id,
    required this.type,
    required this.severity,
    required this.title,
    required this.message,
    this.link,
    this.relatedId,
    this.relatedType,
    required this.isRead,
    this.readAt,
    required this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic v) {
      if (v == null) return null;
      return DateTime.tryParse(v.toString());
    }

    return NotificationModel(
      id: (json['id'] ?? '').toString(),
      type: (json['type'] ?? '').toString(),
      severity: (json['severity'] ?? NotificationSeverity.info).toString(),
      title: (json['title'] ?? '').toString(),
      message: (json['message'] ?? '').toString(),
      link: json['link']?.toString(),
      relatedId: json['related_id']?.toString(),
      relatedType: json['related_type']?.toString(),
      isRead: json['is_read'] == true,
      readAt: parseDate(json['read_at']),
      createdAt: parseDate(json['created_at']) ?? DateTime.now(),
    );
  }

  NotificationModel copyWith({bool? isRead, DateTime? readAt}) {
    return NotificationModel(
      id: id,
      type: type,
      severity: severity,
      title: title,
      message: message,
      link: link,
      relatedId: relatedId,
      relatedType: relatedType,
      isRead: isRead ?? this.isRead,
      readAt: readAt ?? this.readAt,
      createdAt: createdAt,
    );
  }
}

class NotificationSearchResult {
  final List<NotificationModel> notifications;
  final int currentPage;
  final int totalPages;
  final int total;

  NotificationSearchResult({
    required this.notifications,
    required this.currentPage,
    required this.totalPages,
    required this.total,
  });
}
