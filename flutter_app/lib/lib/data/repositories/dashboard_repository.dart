import 'package:mustteach_emr/data/models/dashboard_model.dart';

abstract class DashboardRepository {
  /// GET /api/dashboard/summary — role-scoped home-screen stats, insight
  /// cards, 7-day charts, recent activity, and live system status.
  /// Open to any authenticated staff role; content is filtered server-side
  /// by the caller's role.
  Future<DashboardSummary> getSummary();
}
