import 'package:mustteach_emr/config/app_config.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/data/models/report_model.dart';
import 'package:mustteach_emr/data/repositories/reports_repository.dart';

class ReportsRepositoryImpl implements ReportsRepository {
  final ApiClient _apiClient;

  ReportsRepositoryImpl({required ApiClient apiClient}) : _apiClient = apiClient;

  @override
  Future<SystemOverviewReport> fetchSystemOverview() async {
    final response = await _apiClient.get(Endpoints.auditSystemOverview);
    final result = response.data as Map<String, dynamic>;
    return SystemOverviewReport.fromJson(result['data'] as Map<String, dynamic>);
  }
}
