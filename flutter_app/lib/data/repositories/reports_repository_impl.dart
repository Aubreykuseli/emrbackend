import 'package:intl/intl.dart';
import 'package:mustteach_emr/config/app_config.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/data/models/report_model.dart';
import 'package:mustteach_emr/data/repositories/reports_repository.dart';

class ReportsRepositoryImpl implements ReportsRepository {
  final ApiClient _apiClient;

  ReportsRepositoryImpl({required ApiClient apiClient}) : _apiClient = apiClient;

  static final DateFormat _dateFormat = DateFormat('yyyy-MM-dd');

  @override
  Future<List<UserActivityReportRow>> fetchUserActivityReport({
    DateTime? fromDate,
    DateTime? toDate,
    String? userId,
  }) async {
    final response = await _apiClient.get(
      Endpoints.auditUserActivityReport,
      queryParameters: {
        if (fromDate != null) 'from_date': _dateFormat.format(fromDate),
        if (toDate != null) 'to_date': _dateFormat.format(toDate),
        if (userId != null && userId.isNotEmpty) 'user_id': userId,
      },
    );

    final data = response.data as Map<String, dynamic>?;
    final rows = (data?['data'] as List<dynamic>?) ?? <dynamic>[];
    return rows
        .map((item) => UserActivityReportRow.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<DataModificationReportRow>> fetchDataModificationReport({
    DateTime? fromDate,
    DateTime? toDate,
    String? tableName,
  }) async {
    final response = await _apiClient.get(
      Endpoints.auditDataModificationsReport,
      queryParameters: {
        if (fromDate != null) 'from_date': _dateFormat.format(fromDate),
        if (toDate != null) 'to_date': _dateFormat.format(toDate),
        if (tableName != null && tableName.isNotEmpty) 'table_name': tableName,
      },
    );

    final data = response.data as Map<String, dynamic>?;
    final rows = (data?['data'] as List<dynamic>?) ?? <dynamic>[];
    return rows
        .map((item) => DataModificationReportRow.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<ComplianceSummaryReport> fetchComplianceSummary({
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    final response = await _apiClient.get(
      Endpoints.auditComplianceSummary,
      queryParameters: {
        if (fromDate != null) 'from_date': _dateFormat.format(fromDate),
        if (toDate != null) 'to_date': _dateFormat.format(toDate),
      },
    );

    final data = response.data as Map<String, dynamic>?;
    return ComplianceSummaryReport.fromJson(data?['data'] as Map<String, dynamic>? ?? <String, dynamic>{});
  }
}
