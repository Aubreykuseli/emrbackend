import 'package:mustteach_emr/data/models/report_model.dart';

abstract class ReportsRepository {
  /// GET /api/audit/reports/system-overview — the full whole-system report:
  /// KPIs, one stat block per sidebar module, role/status/payer
  /// distributions, and 7-day trends. Live snapshot, not date-filtered.
  Future<SystemOverviewReport> fetchSystemOverview();
}
