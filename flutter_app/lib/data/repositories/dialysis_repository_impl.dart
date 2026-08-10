import 'package:mustteach_emr/config/app_config.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/data/models/dialysis_model.dart';
import 'package:mustteach_emr/data/repositories/dialysis_repository.dart';

/// Online-only implementation (same pattern as UserRepositoryImpl) — the
/// dialysis program list doesn't need offline caching the way
/// admissions/appointments do, so this talks to the API directly rather
/// than going through the Drift-backed local database.
class DialysisRepositoryImpl implements DialysisRepository {
  final ApiClient _apiClient;

  DialysisRepositoryImpl({required ApiClient apiClient}) : _apiClient = apiClient;

  Map<String, dynamic> _unwrap(dynamic responseData) {
    if (responseData is Map<String, dynamic> &&
        responseData.containsKey('data') &&
        responseData['data'] != null) {
      return responseData['data'] as Map<String, dynamic>;
    }
    return responseData as Map<String, dynamic>;
  }

  @override
  Future<DialysisPatientSearchResult> searchDialysisPatients({
    String? search,
    int page = 1,
    int limit = 20,
    String orderBy = 'created_at',
    String orderDir = 'desc',
    String? ckdStage,
    String? accessType,
    bool? isActive,
  }) async {
    final response = await _apiClient.get(
      Endpoints.dialysisPatients,
      queryParameters: {
        if (search != null && search.isNotEmpty) 'search': search,
        'page': page,
        'limit': limit,
        'orderBy': orderBy,
        'orderDir': orderDir,
        if (ckdStage != null && ckdStage.isNotEmpty) 'ckdStage': ckdStage,
        if (accessType != null && accessType.isNotEmpty) 'accessType': accessType,
        if (isActive != null) 'isActive': isActive.toString(),
      },
    );

    return DialysisPatientSearchResult.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<DialysisPatientModel> getDialysisPatientById(String dialysisPatientId) async {
    final response = await _apiClient.get('${Endpoints.dialysisPatients}/$dialysisPatientId');
    return DialysisPatientModel.fromJson(_unwrap(response.data));
  }

  @override
  Future<DialysisPatientModel> registerDialysisPatient({
    required String patientId,
    String? ckdStage,
    String? dialysisStartDate,
    String? accessType,
    String? accessSite,
    double? targetWeightKg,
    String? dialysisFrequency,
  }) async {
    final response = await _apiClient.post(
      Endpoints.dialysisPatients,
      data: {
        'patientId': patientId,
        if (ckdStage != null && ckdStage.isNotEmpty) 'ckdStage': ckdStage,
        if (dialysisStartDate != null && dialysisStartDate.isNotEmpty)
          'dialysisStartDate': dialysisStartDate,
        if (accessType != null && accessType.isNotEmpty) 'accessType': accessType,
        if (accessSite != null && accessSite.isNotEmpty) 'accessSite': accessSite,
        if (targetWeightKg != null) 'targetWeightKg': targetWeightKg,
        if (dialysisFrequency != null && dialysisFrequency.isNotEmpty)
          'dialysisFrequency': dialysisFrequency,
      },
    );

    return DialysisPatientModel.fromJson(_unwrap(response.data));
  }

  @override
  Future<DialysisPatientModel> updateDialysisPatient(
    String dialysisPatientId, {
    String? ckdStage,
    String? dialysisStartDate,
    String? accessType,
    String? accessSite,
    double? targetWeightKg,
    String? dialysisFrequency,
  }) async {
    final response = await _apiClient.put(
      '${Endpoints.dialysisPatients}/$dialysisPatientId',
      data: {
        if (ckdStage != null && ckdStage.isNotEmpty) 'ckdStage': ckdStage,
        if (dialysisStartDate != null && dialysisStartDate.isNotEmpty)
          'dialysisStartDate': dialysisStartDate,
        if (accessType != null && accessType.isNotEmpty) 'accessType': accessType,
        if (accessSite != null && accessSite.isNotEmpty) 'accessSite': accessSite,
        if (targetWeightKg != null) 'targetWeightKg': targetWeightKg,
        if (dialysisFrequency != null && dialysisFrequency.isNotEmpty)
          'dialysisFrequency': dialysisFrequency,
      },
    );

    return DialysisPatientModel.fromJson(_unwrap(response.data));
  }

  @override
  Future<DialysisPatientModel> updateDialysisPatientStatus(
    String dialysisPatientId, {
    required bool isActive,
  }) async {
    final response = await _apiClient.put(
      '${Endpoints.dialysisPatients}/$dialysisPatientId/status',
      data: {'isActive': isActive},
    );

    return DialysisPatientModel.fromJson(_unwrap(response.data));
  }
}
