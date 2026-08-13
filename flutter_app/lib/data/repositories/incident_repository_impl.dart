import 'package:mustteach_emr/config/app_config.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/data/models/incident_model.dart';
import 'package:mustteach_emr/data/repositories/incident_repository.dart';

class IncidentRepositoryImpl implements IncidentRepository {
  final ApiClient _apiClient;

  IncidentRepositoryImpl({required ApiClient apiClient}) : _apiClient = apiClient;

  @override
  Future<IncidentSearchResult> searchIncidents({
    String? search,
    int page = 1,
    int limit = 20,
    String orderBy = 'incident_date',
    String orderDir = 'desc',
    String? incidentType,
    String? severity,
    String? status,
  }) async {
    final response = await _apiClient.get(
      Endpoints.incidents,
      queryParameters: {
        if (search != null && search.isNotEmpty) 'search': search,
        'page': page,
        'limit': limit,
        'orderBy': orderBy,
        'orderDir': orderDir,
        if (incidentType != null && incidentType.isNotEmpty) 'incident_type': incidentType,
        if (severity != null && severity.isNotEmpty) 'severity': severity,
        if (status != null && status.isNotEmpty) 'status': status,
      },
    );
    return IncidentSearchResult.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<IncidentModel> getIncidentById(String incidentId) async {
    final response = await _apiClient.get('${Endpoints.incidents}/$incidentId');
    return IncidentModel.fromJson(_unwrap(response.data));
  }

  @override
  Future<IncidentModel> reportIncident({
    String? patientId,
    String? encounterId,
    String? incidentDate,
    required String incidentType,
    required String description,
    String? immediateAction,
    String severity = 'no_harm',
  }) async {
    final response = await _apiClient.post(
      Endpoints.incidents,
      data: {
        if (patientId != null && patientId.isNotEmpty) 'patientId': patientId,
        if (encounterId != null && encounterId.isNotEmpty) 'encounterId': encounterId,
        if (incidentDate != null && incidentDate.isNotEmpty) 'incidentDate': incidentDate,
        'incidentType': incidentType,
        'description': description,
        if (immediateAction != null && immediateAction.isNotEmpty) 'immediateAction': immediateAction,
        'severity': severity,
      },
    );
    return IncidentModel.fromJson(_unwrap(response.data));
  }

  @override
  Future<IncidentModel> reviewIncident(
    String incidentId, {
    String? status,
    String? reviewNotes,
    String? rootCause,
    String? correctiveAction,
  }) async {
    final response = await _apiClient.put(
      '${Endpoints.incidents}/$incidentId/review',
      data: {
        if (status != null) 'status': status,
        if (reviewNotes != null) 'reviewNotes': reviewNotes,
        if (rootCause != null) 'rootCause': rootCause,
        if (correctiveAction != null) 'correctiveAction': correctiveAction,
      },
    );
    return IncidentModel.fromJson(_unwrap(response.data));
  }

  @override
  Future<IncidentModel> closeIncident(
    String incidentId, {
    String? resolutionNotes,
    String? correctiveActions,
  }) async {
    final response = await _apiClient.put(
      '${Endpoints.incidents}/$incidentId/close',
      data: {
        if (resolutionNotes != null) 'resolutionNotes': resolutionNotes,
        if (correctiveActions != null) 'correctiveActions': correctiveActions,
      },
    );
    return IncidentModel.fromJson(_unwrap(response.data));
  }

  Map<String, dynamic> _unwrap(dynamic responseData) {
    if (responseData is Map<String, dynamic> && responseData['data'] != null) {
      return responseData['data'] as Map<String, dynamic>;
    }
    return responseData as Map<String, dynamic>;
  }
}
