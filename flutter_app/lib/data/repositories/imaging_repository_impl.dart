import 'package:mustteach_emr/config/app_config.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/data/models/imaging_model.dart';
import 'package:mustteach_emr/data/repositories/imaging_repository.dart';

class ImagingRepositoryImpl implements ImagingRepository {
  final ApiClient _apiClient;

  ImagingRepositoryImpl({required ApiClient apiClient}) : _apiClient = apiClient;

  Map<String, dynamic> _unwrap(dynamic responseData) {
    if (responseData is Map<String, dynamic> && responseData['data'] != null) {
      return Map<String, dynamic>.from(responseData['data'] as Map);
    }
    return Map<String, dynamic>.from(responseData as Map);
  }

  @override
  Future<List<ImagingRequestModel>> getPatientRequests(String patientId, {int page = 1, int limit = 20}) async {
    final response = await _apiClient.get(
      '${Endpoints.imagingRequests}/patient/$patientId',
      queryParameters: {'page': page, 'limit': limit},
    );
    final raw = response.data;
    final list = (raw is Map && raw['data'] is List) ? raw['data'] as List : [];
    return list.map((e) => ImagingRequestModel.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  @override
  Future<ImagingRequestSearchResult> searchRequests({
    String? search,
    int page = 1,
    int limit = 20,
    String orderBy = 'requested_at',
    String orderDir = 'desc',
    String? status,
    String? priority,
    String? modality,
  }) async {
    final response = await _apiClient.get(Endpoints.imagingRequests, queryParameters: {
      if (search != null && search.trim().length >= 2) 'search': search.trim(),
      'page': page,
      'limit': limit,
      'orderBy': orderBy,
      'orderDir': orderDir,
      if (status != null && status.isNotEmpty) 'status': status,
      if (priority != null && priority.isNotEmpty) 'priority': priority,
      if (modality != null && modality.isNotEmpty) 'modality': modality,
    });
    final raw = response.data is Map ? Map<String, dynamic>.from(response.data as Map) : <String, dynamic>{};
    return ImagingRequestSearchResult.fromJson(raw);
  }

  @override
  Future<ImagingRequestModel> getRequest(String requestId) async {
    final response = await _apiClient.get('${Endpoints.imagingRequests}/$requestId');
    return ImagingRequestModel.fromJson(_unwrap(response.data));
  }

  @override
  Future<ImagingRequestModel> createRequest({
    required String patientId,
    String? encounterId,
    required String modalityType,
    required String bodyPart,
    String? clinicalIndication,
    String priority = 'routine',
    bool? isPregnant,
    bool contrastRequired = false,
    bool contrastAllergy = false,
    bool acknowledgeRisk = false,
    String? riskAcknowledgmentReason,
  }) async {
    final response = await _apiClient.post(Endpoints.imagingRequests, data: {
      'patientId': patientId,
      if (encounterId != null && encounterId.isNotEmpty) 'encounterId': encounterId,
      'modalityType': modalityType,
      'bodyPart': bodyPart,
      if (clinicalIndication != null && clinicalIndication.isNotEmpty) 'clinicalIndication': clinicalIndication,
      'priority': priority,
      if (isPregnant != null) 'isPregnant': isPregnant,
      'contrastRequired': contrastRequired,
      'contrastAllergy': contrastAllergy,
      'acknowledgeRisk': acknowledgeRisk,
      if (riskAcknowledgmentReason != null && riskAcknowledgmentReason.isNotEmpty)
        'riskAcknowledgmentReason': riskAcknowledgmentReason,
    });
    return ImagingRequestModel.fromJson(_unwrap(response.data));
  }

  @override
  Future<ImagingRequestModel> updateRequest(
    String requestId, {
    String? priority,
    String? clinicalIndication,
    bool? contrastRequired,
    bool? contrastAllergy,
    bool acknowledgeRisk = false,
    String? riskAcknowledgmentReason,
  }) async {
    final response = await _apiClient.put('${Endpoints.imagingRequests}/$requestId', data: {
      if (priority != null && priority.isNotEmpty) 'priority': priority,
      if (clinicalIndication != null && clinicalIndication.isNotEmpty) 'clinicalIndication': clinicalIndication,
      if (contrastRequired != null) 'contrastRequired': contrastRequired,
      if (contrastAllergy != null) 'contrastAllergy': contrastAllergy,
      'acknowledgeRisk': acknowledgeRisk,
      if (riskAcknowledgmentReason != null && riskAcknowledgmentReason.isNotEmpty)
        'riskAcknowledgmentReason': riskAcknowledgmentReason,
    });
    return ImagingRequestModel.fromJson(_unwrap(response.data));
  }

  @override
  Future<ImagingResultModel?> getResultForRequest(String requestId) async {
    final response = await _apiClient.get('${Endpoints.imagingResults}/request/$requestId');
    final raw = response.data;
    if (raw is Map && raw['data'] == null) return null;
    return ImagingResultModel.fromJson(_unwrap(response.data));
  }

  @override
  Future<ImagingResultModel> createResult({
    required String requestId,
    required String patientId,
    String? findings,
    String? impressions,
    String? recommendations,
    bool isAbnormal = false,
    bool isCritical = false,
  }) async {
    final response = await _apiClient.post(Endpoints.imagingResults, data: {
      'requestId': requestId,
      'patientId': patientId,
      if (findings != null && findings.isNotEmpty) 'findings': findings,
      if (impressions != null && impressions.isNotEmpty) 'impressions': impressions,
      if (recommendations != null && recommendations.isNotEmpty) 'recommendations': recommendations,
      'isAbnormal': isAbnormal,
      'isCritical': isCritical,
    });
    return ImagingResultModel.fromJson(_unwrap(response.data));
  }

  @override
  Future<ImagingResultModel> signResult(String resultId) async {
    final response = await _apiClient.post('${Endpoints.imagingResults}/$resultId/sign');
    return ImagingResultModel.fromJson(_unwrap(response.data));
  }
}
