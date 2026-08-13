import 'package:mustteach_emr/config/app_config.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/data/models/dashboard_model.dart';
import 'package:mustteach_emr/data/repositories/dashboard_repository.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  final ApiClient _apiClient;

  DashboardRepositoryImpl({required ApiClient apiClient}) : _apiClient = apiClient;

  @override
  Future<DashboardSummary> getSummary() async {
    final response = await _apiClient.get(Endpoints.dashboardSummary);
    final result = response.data as Map<String, dynamic>;
    return DashboardSummary.fromJson(result['data'] as Map<String, dynamic>);
  }
}
