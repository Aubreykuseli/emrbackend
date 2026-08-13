import 'package:intl/intl.dart';
import 'package:mustteach_emr/config/app_config.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/data/models/audit_model.dart';
import 'package:mustteach_emr/data/repositories/audit_repository.dart';

class AuditRepositoryImpl implements AuditRepository {
  final ApiClient _apiClient;

  AuditRepositoryImpl({required ApiClient apiClient}) : _apiClient = apiClient;

  static final DateFormat _dateFmt = DateFormat('yyyy-MM-dd');

  @override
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
  }) async {
    final response = await _apiClient.get(
      Endpoints.auditLogs,
      queryParameters: {
        if (search != null && search.isNotEmpty) 'search': search,
        'page': page,
        'limit': limit,
        'orderBy': orderBy,
        'orderDir': orderDir,
        if (userId != null && userId.isNotEmpty) 'user_id': userId,
        if (action != null && action.isNotEmpty) 'action': action,
        if (tableName != null && tableName.isNotEmpty) 'table_name': tableName,
        if (recordId != null && recordId.isNotEmpty) 'record_id': recordId,
        if (fromDate != null) 'from_date': _dateFmt.format(fromDate),
        if (toDate != null) 'to_date': _dateFmt.format(toDate),
      },
    );

    final result = response.data as Map<String, dynamic>;
    final list = (result['data'] as List<dynamic>?) ?? [];
    final pagination = result['pagination'] as Map<String, dynamic>?;

    return AuditLogSearchResult(
      logs: list
          .map((item) => AuditLogModel.fromJson(item as Map<String, dynamic>))
          .toList(),
      currentPage: pagination?['page'] as int? ?? page,
      totalPages: pagination?['pages'] as int? ?? 1,
      total: pagination?['total'] as int? ?? list.length,
      limit: pagination?['limit'] as int? ?? limit,
    );
  }
}
