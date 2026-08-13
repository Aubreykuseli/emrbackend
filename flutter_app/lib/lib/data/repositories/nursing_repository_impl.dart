import 'package:mustteach_emr/config/app_config.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/core/network/exceptions.dart';
import 'package:mustteach_emr/data/models/nursing_model.dart';
import 'package:mustteach_emr/data/repositories/nursing_repository.dart';

class NursingRepositoryImpl implements NursingRepository {
  final ApiClient _apiClient;

  NursingRepositoryImpl({required ApiClient apiClient}) : _apiClient = apiClient;

  Map<String, dynamic> _unwrap(dynamic responseData) {
    if (responseData is Map<String, dynamic> && responseData['data'] != null) {
      return Map<String, dynamic>.from(responseData['data'] as Map);
    }
    return Map<String, dynamic>.from(responseData as Map);
  }

  List<Map<String, dynamic>> _unwrapList(dynamic responseData) {
    if (responseData is Map<String, dynamic> && responseData['data'] is List) {
      return (responseData['data'] as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
    }
    return [];
  }

  @override
  Future<NursingRecordSearchResult> searchAll({
    String? search,
    int page = 1,
    int limit = 20,
    String orderDir = 'desc',
    String? recordType,
  }) async {
    final response = await _apiClient.get('/nursing/all', queryParameters: {
      if (search != null && search.trim().length >= 2) 'search': search.trim(),
      'page': page,
      'limit': limit,
      'orderDir': orderDir,
      if (recordType != null && recordType.isNotEmpty) 'recordType': recordType,
    });
    final raw = response.data is Map ? Map<String, dynamic>.from(response.data as Map) : <String, dynamic>{};
    return NursingRecordSearchResult.fromJson(raw);
  }

  @override
  Future<List<NursingAssessmentModel>> getAssessments(String patientId, {int limit = 10}) async {
    final response = await _apiClient.get(
      '${Endpoints.nursingAssessments}/$patientId',
      queryParameters: {'limit': limit},
    );
    return _unwrapList(response.data).map(NursingAssessmentModel.fromJson).toList();
  }

  @override
  Future<NursingAssessmentModel> createAssessment({
    required String patientId,
    required String assessmentType,
    String? consciousnessLevel,
    String? mobilityStatus,
    String? nutritionalStatus,
    String? skinIntegrity,
    int? painLevel,
    String? notes,
  }) async {
    final response = await _apiClient.post(Endpoints.nursingAssessments, data: {
      'patientId': patientId,
      'assessmentType': assessmentType,
      'data': {
        if (consciousnessLevel != null && consciousnessLevel.isNotEmpty) 'consciousnessLevel': consciousnessLevel,
        if (mobilityStatus != null && mobilityStatus.isNotEmpty) 'mobilityStatus': mobilityStatus,
        if (nutritionalStatus != null && nutritionalStatus.isNotEmpty) 'nutritionalStatus': nutritionalStatus,
        if (skinIntegrity != null && skinIntegrity.isNotEmpty) 'skinIntegrity': skinIntegrity,
        if (painLevel != null) 'painLevel': painLevel,
        if (notes != null && notes.isNotEmpty) 'notes': notes,
      },
    });
    return NursingAssessmentModel.fromJson(_unwrap(response.data));
  }

  @override
  Future<CarePlanModel?> getActiveCarePlan(String patientId) async {
    try {
      final response = await _apiClient.get('${Endpoints.nursingCarePlans}/$patientId');
      return CarePlanModel.fromJson(_unwrap(response.data));
    } catch (e) {
      // The backend returns 404 for "no active care plan yet" — an
      // expected, common state for a patient who hasn't had one started,
      // not a failure.
      if (e is NotFoundException) return null;
      rethrow;
    }
  }

  @override
  Future<CarePlanModel> createCarePlan({
    required String patientId,
    String? encounterId,
    String? diagnosis,
    required String interventions,
    required String expectedOutcomes,
    String status = 'active',
    String? reviewDate,
  }) async {
    final response = await _apiClient.post(Endpoints.nursingCarePlans, data: {
      'patientId': patientId,
      if (encounterId != null && encounterId.isNotEmpty) 'encounterId': encounterId,
      if (diagnosis != null && diagnosis.isNotEmpty) 'diagnosis': diagnosis,
      'interventions': interventions,
      'expectedOutcomes': expectedOutcomes,
      'status': status,
      if (reviewDate != null && reviewDate.isNotEmpty) 'reviewDate': reviewDate,
    });
    return CarePlanModel.fromJson(_unwrap(response.data));
  }

  @override
  Future<CarePlanModel> updateCarePlan(
    String carePlanId, {
    String? interventions,
    String? expectedOutcomes,
    String? status,
  }) async {
    final response = await _apiClient.put('${Endpoints.nursingCarePlans}/$carePlanId', data: {
      if (interventions != null && interventions.isNotEmpty) 'interventions': interventions,
      if (expectedOutcomes != null && expectedOutcomes.isNotEmpty) 'expectedOutcomes': expectedOutcomes,
      if (status != null && status.isNotEmpty) 'status': status,
    });
    return CarePlanModel.fromJson(_unwrap(response.data));
  }

  @override
  Future<List<WoundCareModel>> getWoundCareHistory(String patientId, {int limit = 10}) async {
    final response = await _apiClient.get(
      '${Endpoints.nursingWoundCare}/$patientId',
      queryParameters: {'limit': limit},
    );
    return _unwrapList(response.data).map(WoundCareModel.fromJson).toList();
  }

  @override
  Future<WoundCareModel> recordWoundCare({
    required String patientId,
    String? encounterId,
    required String woundLocation,
    required String woundType,
    double? length,
    double? width,
    double? depth,
    String? woundColor,
    String? drainage,
    int? painScore,
    required String treatmentProvided,
    String? nextReviewDate,
  }) async {
    final hasSize = length != null || width != null || depth != null;
    final response = await _apiClient.post(Endpoints.nursingWoundCare, data: {
      'patientId': patientId,
      if (encounterId != null && encounterId.isNotEmpty) 'encounterId': encounterId,
      'woundLocation': woundLocation,
      'woundType': woundType,
      if (hasSize)
        'woundSize': {
          if (length != null) 'length': length,
          if (width != null) 'width': width,
          if (depth != null) 'depth': depth,
        },
      if (woundColor != null && woundColor.isNotEmpty) 'woundColor': woundColor,
      if (drainage != null && drainage.isNotEmpty) 'drainage': drainage,
      if (painScore != null) 'painScore': painScore,
      'treatmentProvided': treatmentProvided,
      if (nextReviewDate != null && nextReviewDate.isNotEmpty) 'nextReviewDate': nextReviewDate,
    });
    return WoundCareModel.fromJson(_unwrap(response.data));
  }

  @override
  Future<List<MedicationAdministrationModel>> getMedicationAdministrationRecords(
    String patientId, {
    int limit = 20,
  }) async {
    final response = await _apiClient.get(
      '${Endpoints.nursingMar}/$patientId',
      queryParameters: {'limit': limit},
    );
    return _unwrapList(response.data).map(MedicationAdministrationModel.fromJson).toList();
  }

  @override
  Future<MedicationAdministrationModel> recordMedicationAdministration({
    required String patientId,
    String? prescriptionId,
    required String drugName,
    required String dose,
    required String route,
    required String timeAdministered,
    String? notes,
  }) async {
    final response = await _apiClient.post(Endpoints.nursingMar, data: {
      'patientId': patientId,
      if (prescriptionId != null && prescriptionId.isNotEmpty) 'prescriptionId': prescriptionId,
      'drugName': drugName,
      'dose': dose,
      'route': route,
      'timeAdministered': timeAdministered,
      if (notes != null && notes.isNotEmpty) 'notes': notes,
    });
    return MedicationAdministrationModel.fromJson(_unwrap(response.data));
  }

  @override
  Future<MedicationAdministrationModel> verifyMedicationAdministration(String marId) async {
    final response = await _apiClient.post('${Endpoints.nursingMar}/$marId/verify');
    return MedicationAdministrationModel.fromJson(_unwrap(response.data));
  }
}
