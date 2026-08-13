/// Data model for GET /api/dashboard/summary — the role-scoped home-screen
/// data computed live by dashboard.controller.js. Plain manual fromJson,
/// matching the convention used by audit_model.dart, patient_model.dart, etc.
library;

/// One summary/insight metric card. `key` matches an existing AppStrings
/// translation key (e.g. 'metricActiveUsers') so the label stays localized
/// and the UI keeps its existing icon/color mapping per key — only the
/// value and trend come from the backend.
class DashboardMetric {
  final String key;
  final String? value;
  final String? trend;
  final String? templateKey;
  final int? n;

  DashboardMetric({
    required this.key,
    this.value,
    this.trend,
    this.templateKey,
    this.n,
  });

  factory DashboardMetric.fromJson(Map<String, dynamic> json) {
    return DashboardMetric(
      key: json['key'] as String,
      value: json['value'] as String?,
      trend: json['trend'] as String?,
      templateKey: json['templateKey'] as String?,
      n: json['n'] as int?,
    );
  }
}

class DashboardDayCount {
  final int admissions;
  final int discharges;
  DashboardDayCount({required this.admissions, required this.discharges});

  factory DashboardDayCount.fromJson(Map<String, dynamic> json) {
    return DashboardDayCount(
      admissions: (json['admissions'] as num?)?.toInt() ?? 0,
      discharges: (json['discharges'] as num?)?.toInt() ?? 0,
    );
  }
}

class DashboardWorkloadMix {
  final int care;
  final int admin;
  final int ops;
  DashboardWorkloadMix({required this.care, required this.admin, required this.ops});

  factory DashboardWorkloadMix.fromJson(Map<String, dynamic> json) {
    return DashboardWorkloadMix(
      care: (json['care'] as num?)?.toInt() ?? 0,
      admin: (json['admin'] as num?)?.toInt() ?? 0,
      ops: (json['ops'] as num?)?.toInt() ?? 0,
    );
  }
}

class DashboardCharts {
  final List<double> dailyTrend;
  final List<DashboardDayCount> admissionsVsDischarges;
  final DashboardWorkloadMix workloadMix;

  DashboardCharts({
    required this.dailyTrend,
    required this.admissionsVsDischarges,
    required this.workloadMix,
  });

  factory DashboardCharts.fromJson(Map<String, dynamic> json) {
    return DashboardCharts(
      dailyTrend: ((json['dailyTrend'] as List<dynamic>?) ?? [])
          .map((v) => (v as num).toDouble())
          .toList(),
      admissionsVsDischarges: ((json['admissionsVsDischarges'] as List<dynamic>?) ?? [])
          .map((v) => DashboardDayCount.fromJson(v as Map<String, dynamic>))
          .toList(),
      workloadMix: DashboardWorkloadMix.fromJson(
        (json['workloadMix'] as Map<String, dynamic>?) ?? const {},
      ),
    );
  }
}

class DashboardActivityEntry {
  final String action;
  final String? tableName;
  final DateTime time;

  DashboardActivityEntry({required this.action, this.tableName, required this.time});

  factory DashboardActivityEntry.fromJson(Map<String, dynamic> json) {
    return DashboardActivityEntry(
      action: json['action'] as String? ?? '',
      tableName: json['tableName'] as String?,
      time: DateTime.tryParse(json['time'] as String? ?? '') ?? DateTime.now(),
    );
  }
}

class DashboardSystemStatus {
  final String uptime;
  final bool healthy;
  DashboardSystemStatus({required this.uptime, required this.healthy});

  factory DashboardSystemStatus.fromJson(Map<String, dynamic> json) {
    return DashboardSystemStatus(
      uptime: json['uptime'] as String? ?? '—',
      healthy: json['healthy'] as bool? ?? true,
    );
  }
}

class DashboardSummary {
  final List<DashboardMetric> summaryCards;
  final List<DashboardMetric> insightCards;
  final DashboardCharts charts;
  final List<DashboardActivityEntry> recentActivity;
  final DashboardSystemStatus systemStatus;

  DashboardSummary({
    required this.summaryCards,
    required this.insightCards,
    required this.charts,
    required this.recentActivity,
    required this.systemStatus,
  });

  factory DashboardSummary.fromJson(Map<String, dynamic> json) {
    return DashboardSummary(
      summaryCards: ((json['summaryCards'] as List<dynamic>?) ?? [])
          .map((v) => DashboardMetric.fromJson(v as Map<String, dynamic>))
          .toList(),
      insightCards: ((json['insightCards'] as List<dynamic>?) ?? [])
          .map((v) => DashboardMetric.fromJson(v as Map<String, dynamic>))
          .toList(),
      charts: DashboardCharts.fromJson(
        (json['charts'] as Map<String, dynamic>?) ?? const {},
      ),
      recentActivity: ((json['recentActivity'] as List<dynamic>?) ?? [])
          .map((v) => DashboardActivityEntry.fromJson(v as Map<String, dynamic>))
          .toList(),
      systemStatus: DashboardSystemStatus.fromJson(
        (json['systemStatus'] as Map<String, dynamic>?) ?? const {},
      ),
    );
  }
}
