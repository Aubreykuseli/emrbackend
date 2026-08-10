/// Data models for the Audit module (GET /api/audit/logs and friends).
///
/// Kept as plain manual fromJson (no json_serializable/build_runner),
/// matching the convention used by patient_model.dart, admission_model.dart,
/// etc. — only auth/user_model.dart uses codegen in this project.
library;

/// A single row from the `audit_logs` table, as returned by
/// GET /api/audit/logs. Mirrors the columns selected in
/// audit.controller.js's queryAuditLogs: id, user_id, action, table_name,
/// record_id, old_data, new_data, ip_address, created_at, profiles(full_name, email).
class AuditLogModel {
  final String id;
  final String? userId;
  final String? userFullName;
  final String? userEmail;
  final String action;
  final String tableName;
  final String? recordId;
  final Map<String, dynamic>? oldData;
  final Map<String, dynamic>? newData;
  final String? ipAddress;
  final DateTime createdAt;

  AuditLogModel({
    required this.id,
    this.userId,
    this.userFullName,
    this.userEmail,
    required this.action,
    required this.tableName,
    this.recordId,
    this.oldData,
    this.newData,
    this.ipAddress,
    required this.createdAt,
  });

  factory AuditLogModel.fromJson(Map<String, dynamic> json) {
    // The backend joins profiles(full_name, email) as a nested object
    // under the `profiles` key (supabase-js embed syntax). It can be a
    // Map (single related row) or occasionally null when the acting
    // user's profile was deleted after the fact.
    final profile = json['profiles'];
    String? fullName;
    String? email;
    if (profile is Map<String, dynamic>) {
      fullName = profile['full_name'] as String?;
      email = profile['email'] as String?;
    } else if (profile is List && profile.isNotEmpty && profile.first is Map) {
      final first = profile.first as Map<String, dynamic>;
      fullName = first['full_name'] as String?;
      email = first['email'] as String?;
    }

    return AuditLogModel(
      id: json['id']?.toString() ?? '',
      userId: json['user_id']?.toString(),
      userFullName: fullName,
      userEmail: email,
      action: json['action']?.toString() ?? '',
      tableName: json['table_name']?.toString() ?? '',
      recordId: json['record_id']?.toString(),
      oldData: json['old_data'] is Map<String, dynamic>
          ? json['old_data'] as Map<String, dynamic>
          : null,
      newData: json['new_data'] is Map<String, dynamic>
          ? json['new_data'] as Map<String, dynamic>
          : null,
      ipAddress: json['ip_address']?.toString(),
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  /// Best-effort display name for the "User" column — falls back through
  /// full name → email → user id → "System" for logs with no actor.
  String get actorLabel {
    if (userFullName != null && userFullName!.trim().isNotEmpty) {
      return userFullName!;
    }
    if (userEmail != null && userEmail!.trim().isNotEmpty) return userEmail!;
    if (userId != null && userId!.trim().isNotEmpty) return userId!;
    return 'System';
  }
}

/// Paginated result wrapper, matching UserSearchResult / PatientSearchResult
/// conventions used elsewhere in the app.
class AuditLogSearchResult {
  final List<AuditLogModel> logs;
  final int currentPage;
  final int totalPages;
  final int total;
  final int limit;

  AuditLogSearchResult({
    required this.logs,
    required this.currentPage,
    required this.totalPages,
    required this.total,
    required this.limit,
  });
}
