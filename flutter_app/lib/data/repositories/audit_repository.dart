import 'package:mustteach_emr/data/models/audit_model.dart';

abstract class AuditRepository {
  /// GET /api/audit/logs — search/filter/sort audit trail entries.
  /// Roles: super_admin, system_admin, medical_director,
  /// governance_officer, data_manager (see role_constants.dart's
  /// RolePermissions.canAccessAudit, mirrored from the backend's
  /// authorize() list on this route).
  Future<AuditLogSearchResult> searchAuditLogs({
    String? search,
    int page = 1,
    int limit = 50,
    String orderBy = 'created_at',
    String orderDir = 'desc',
    String? userId,
    String? action,
    String? tableName,
    String? recordId,
    DateTime? fromDate,
    DateTime? toDate,
  });
}
