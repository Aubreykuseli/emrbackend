enum ReportType { userActivity, dataModifications, complianceSummary }

extension ReportTypeLabel on ReportType {
  String get key {
    switch (this) {
      case ReportType.userActivity:
        return 'reportsTypeUserActivity';
      case ReportType.dataModifications:
        return 'reportsTypeDataModifications';
      case ReportType.complianceSummary:
        return 'reportsTypeComplianceSummary';
    }
  }
}

class UserActivityReportRow {
  final String userId;
  final String? userName;
  final String action;
  final int count;

  UserActivityReportRow({
    required this.userId,
    this.userName,
    required this.action,
    required this.count,
  });

  /// Falls back to a shortened UUID only when the backend couldn't
  /// resolve a name (e.g. a deleted account) — never shows the raw,
  /// full UUID in the UI.
  String get displayName {
    if (userName != null && userName!.trim().isNotEmpty) return userName!;
    if (userId.length <= 8) return userId;
    return '${userId.substring(0, 8)}…';
  }

  factory UserActivityReportRow.fromJson(Map<String, dynamic> json) {
    return UserActivityReportRow(
      userId: json['user_id']?.toString() ?? '',
      userName: json['user_name']?.toString(),
      action: json['action']?.toString() ?? '',
      count: json['count'] is int
          ? json['count'] as int
          : int.tryParse(json['count']?.toString() ?? '') ?? 0,
    );
  }
}

class DataModificationReportRow {
  final String tableName;
  final String action;
  final int count;

  DataModificationReportRow({
    required this.tableName,
    required this.action,
    required this.count,
  });

  factory DataModificationReportRow.fromJson(Map<String, dynamic> json) {
    return DataModificationReportRow(
      tableName: json['table_name']?.toString() ?? '',
      action: json['action']?.toString() ?? '',
      count: json['count'] is int
          ? json['count'] as int
          : int.tryParse(json['count']?.toString() ?? '') ?? 0,
    );
  }
}

class ComplianceSummaryReport {
  final int auditEvents;
  final int loginAttempts;
  final int failedLogins;
  final double successRate;

  ComplianceSummaryReport({
    required this.auditEvents,
    required this.loginAttempts,
    required this.failedLogins,
    required this.successRate,
  });

  factory ComplianceSummaryReport.fromJson(Map<String, dynamic> json) {
    double parseSuccessRate(dynamic value) {
      if (value is num) return value.toDouble();
      if (value is String) {
        return double.tryParse(value) ?? 0.0;
      }
      return 0.0;
    }

    return ComplianceSummaryReport(
      auditEvents: json['audit_events'] is int
          ? json['audit_events'] as int
          : int.tryParse(json['audit_events']?.toString() ?? '') ?? 0,
      loginAttempts: json['login_attempts'] is int
          ? json['login_attempts'] as int
          : int.tryParse(json['login_attempts']?.toString() ?? '') ?? 0,
      failedLogins: json['failed_logins'] is int
          ? json['failed_logins'] as int
          : int.tryParse(json['failed_logins']?.toString() ?? '') ?? 0,
      successRate: parseSuccessRate(json['success_rate']),
    );
  }
}
