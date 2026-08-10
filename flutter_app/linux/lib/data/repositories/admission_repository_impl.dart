import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/config/app_config.dart';
import 'package:mustteach_emr/data/models/admission_model.dart';
import 'package:mustteach_emr/data/repositories/admission_repository.dart';

class AdmissionRepositoryImpl implements AdmissionRepository {
  final ApiClient _apiClient;

  AdmissionRepositoryImpl({required ApiClient apiClient}) : _apiClient = apiClient;

  @override
  Future<AdmissionModel> createAdmission({
    required String patientId,
    String? encounterId,
    required String wardId,
    String? bedId,
    String? admissionType,
    String? admissionDiagnosis,
    String? expectedDischargeDate,
  }) async {
    final response = await _apiClient.post(
      Endpoints.admissions,
      data: {
        'patientId': patientId,
        if (encounterId != null && encounterId.isNotEmpty) 'encounterId': encounterId,
        'wardId': wardId,
        if (bedId != null && bedId.isNotEmpty) 'bedId': bedId,
        if (admissionType != null && admissionType.isNotEmpty) 'admissionType': admissionType,
        if (admissionDiagnosis != null && admissionDiagnosis.isNotEmpty) 'admissionDiagnosis': admissionDiagnosis,
        if (expectedDischargeDate != null && expectedDischargeDate.isNotEmpty) 'expectedDischargeDate': expectedDischargeDate,
      },
    );
    final data = _unwrap(response.data);
    return AdmissionModel.fromJson(data);
  }

  @override
  Future<void> dischargePatient(String admissionId, {String? dischargeDestination, String? dischargeCondition, String? notes}) async {
    await _apiClient.post('${Endpoints.admissions}/$admissionId/discharge', data: {
      if (dischargeDestination != null && dischargeDestination.isNotEmpty) 'dischargeDestination': dischargeDestination,
      if (dischargeCondition != null && dischargeCondition.isNotEmpty) 'dischargeCondition': dischargeCondition,
      if (notes != null && notes.isNotEmpty) 'notes': notes,
    });
  }

  @override
  Future<AdmissionModel> getAdmissionById(String admissionId) async {
    final response = await _apiClient.get('${Endpoints.admissions}/$admissionId');
    final data = _unwrap(response.data);
    return AdmissionModel.fromJson(data);
  }

  @override
  Future<AdmissionSearchResult> searchAdmissions({
    String? search,
    int page = 1,
    int limit = 20,
    String orderBy = 'created_at',
    String orderDir = 'desc',
  }) async {
    final response = await _apiClient.get(
      Endpoints.admissions,
      queryParameters: {
        if (search != null && search.isNotEmpty) 'search': search,
        'page': page,
        'limit': limit,
        'orderBy': orderBy,
        'orderDir': orderDir,
      },
    );
    final raw = response.data;
    final result = raw is Map<String, dynamic> ? raw : <String, dynamic>{};
    return AdmissionSearchResult.fromJson(result);
  }

  @override
  Future<AdmissionModel> updateAdmission(String admissionId, {String? admissionDiagnosis, String? expectedDischargeDate}) async {
    final payload = <String, dynamic>{};
    if (admissionDiagnosis != null) payload['admissionDiagnosis'] = admissionDiagnosis;
    if (expectedDischargeDate != null) payload['expectedDischargeDate'] = expectedDischargeDate;

    final response = await _apiClient.put('${Endpoints.admissions}/$admissionId', data: payload);
    final data = _unwrap(response.data);
    return AdmissionModel.fromJson(data);
  }

  @override
  Future<void> transferPatient(String admissionId, {required String toWardId, String? toBedId, String? reason}) async {
    await _apiClient.post('${Endpoints.admissions}/$admissionId/transfer', data: {
      'toWardId': toWardId,
      if (toBedId != null && toBedId.isNotEmpty) 'toBedId': toBedId,
      if (reason != null && reason.isNotEmpty) 'reason': reason,
    });
  }

  @override
  Future<List<Map<String, dynamic>>> getWardBeds(String wardId) async {
    final response = await _apiClient.get('${Endpoints.admissions}/wards/$wardId/beds');
    final raw = response.data;
    final list = raw is Map<String, dynamic> ? (raw['data'] as List<dynamic>?) ?? [] : (raw is List ? raw : []);
    return list.map((e) => e as Map<String, dynamic>).toList();
  }

  @override
  Future<Map<String, dynamic>> getWardOccupancy(String wardId) async {
    final response = await _apiClient.get('${Endpoints.admissions}/wards/$wardId/occupancy');
    final raw = response.data;
    if (raw is Map<String, dynamic> && raw.containsKey('data')) {
      return raw['data'] as Map<String, dynamic>;
    }
    return raw is Map<String, dynamic> ? raw : <String, dynamic>{};
  }

  @override
  Future<AdmissionSearchResult> getPatientAdmissions(String patientId, {int page = 1, int limit = 20}) async {
    final response = await _apiClient.get('${Endpoints.admissions}/patient/$patientId', queryParameters: {'page': page, 'limit': limit});
    final raw = response.data;
    final result = raw is Map<String, dynamic> ? raw : <String, dynamic>{};
    return AdmissionSearchResult.fromJson(result);
  }

  Map<String, dynamic> _unwrap(dynamic responseData) {
    if (responseData is Map<String, dynamic> && responseData.containsKey('data') && responseData['data'] != null) {
      final d = responseData['data'];
      if (d is Map<String, dynamic>) return d;
    }
    if (responseData is Map<String, dynamic>) return responseData;
    return <String, dynamic>{};
  }
}
