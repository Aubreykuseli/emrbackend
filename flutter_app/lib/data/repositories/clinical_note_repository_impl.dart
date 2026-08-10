import 'package:mustteach_emr/config/app_config.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/data/models/clinical_note_model.dart';
import 'package:mustteach_emr/data/repositories/clinical_note_repository.dart';

class ClinicalNoteRepositoryImpl implements ClinicalNoteRepository {
  final ApiClient _apiClient;

  ClinicalNoteRepositoryImpl({required ApiClient apiClient}) : _apiClient = apiClient;

  List<ClinicalNoteModel> _parseList(dynamic data) {
    final list = (data as Map)['data'] as List? ?? [];
    return list.whereType<Map>().map((json) => ClinicalNoteModel.fromJson(Map<String, dynamic>.from(json))).toList();
  }

  ClinicalNoteModel _parseOne(dynamic data) {
    final json = (data as Map)['data'] as Map;
    return ClinicalNoteModel.fromJson(Map<String, dynamic>.from(json));
  }

  @override
  Future<List<ClinicalNoteModel>> getPatientNotes(
    String patientId, {
    String? status,
    bool pendingMyCosign = false,
    int page = 1,
    int limit = 50,
  }) async {
    final response = await _apiClient.get(
      '${Endpoints.clinicalNotes}/patient/$patientId',
      queryParameters: {
        'page': page,
        'limit': limit,
        if (status != null) 'status': status,
        if (pendingMyCosign) 'pendingMyCosign': 'true',
      },
    );
    return _parseList(response.data);
  }

  @override
  Future<List<ClinicalNoteModel>> getEncounterNotes(String encounterId, {int page = 1, int limit = 50}) async {
    final response = await _apiClient.get(
      '${Endpoints.clinicalNotes}/encounter/$encounterId',
      queryParameters: {'page': page, 'limit': limit},
    );
    return _parseList(response.data);
  }

  @override
  Future<ClinicalNoteModel> getNote(String noteId) async {
    final response = await _apiClient.get('${Endpoints.clinicalNotes}/$noteId');
    return _parseOne(response.data);
  }

  @override
  Future<List<ClinicalNoteModel>> getPendingCosignQueue() async {
    final response = await _apiClient.get('${Endpoints.clinicalNotes}/pending-cosign');
    return _parseList(response.data);
  }

  @override
  Future<ClinicalNoteSearchResult> searchNotes({
    String? search,
    int page = 1,
    int limit = 20,
    String orderBy = 'created_at',
    String orderDir = 'desc',
    String? status,
    String? noteType,
  }) async {
    final response = await _apiClient.get(Endpoints.clinicalNotes, queryParameters: {
      if (search != null && search.trim().length >= 2) 'search': search.trim(),
      'page': page,
      'limit': limit,
      'orderBy': orderBy,
      'orderDir': orderDir,
      if (status != null && status.isNotEmpty) 'status': status,
      if (noteType != null && noteType.isNotEmpty) 'noteType': noteType,
    });
    final raw = response.data is Map ? Map<String, dynamic>.from(response.data as Map) : <String, dynamic>{};
    return ClinicalNoteSearchResult.fromJson(raw);
  }

  @override
  Future<ClinicalNoteModel> createDraft({
    required String patientId,
    required String encounterId,
    required String noteType,
    String? content,
    String? assessment,
    String? plan,
    String? subjective,
    String? objective,
  }) async {
    final response = await _apiClient.post(
      Endpoints.clinicalNotes,
      data: {
        'patientId': patientId,
        'encounterId': encounterId,
        'noteType': noteType,
        if (content != null && content.isNotEmpty) 'content': content,
        if (assessment != null && assessment.isNotEmpty) 'assessment': assessment,
        if (plan != null && plan.isNotEmpty) 'plan': plan,
        if (subjective != null && subjective.isNotEmpty) 'subjective': subjective,
        if (objective != null && objective.isNotEmpty) 'objective': objective,
      },
    );
    return _parseOne(response.data);
  }

  @override
  Future<ClinicalNoteModel> updateDraft(
    String noteId, {
    String? content,
    String? assessment,
    String? plan,
    String? subjective,
    String? objective,
  }) async {
    final response = await _apiClient.put(
      '${Endpoints.clinicalNotes}/$noteId',
      data: {
        if (content != null) 'content': content,
        if (assessment != null) 'assessment': assessment,
        if (plan != null) 'plan': plan,
        if (subjective != null) 'subjective': subjective,
        if (objective != null) 'objective': objective,
      },
    );
    return _parseOne(response.data);
  }

  @override
  Future<ClinicalNoteModel> submit(String noteId) async {
    final response = await _apiClient.post('${Endpoints.clinicalNotes}/$noteId/submit');
    return _parseOne(response.data);
  }

  @override
  Future<ClinicalNoteModel> cosign(String noteId, {String? comment}) async {
    final response = await _apiClient.post(
      '${Endpoints.clinicalNotes}/$noteId/sign',
      data: {if (comment != null && comment.isNotEmpty) 'comment': comment},
    );
    return _parseOne(response.data);
  }

  @override
  Future<ClinicalNoteCommentModel> addComment(String noteId, String body) async {
    final response = await _apiClient.post('${Endpoints.clinicalNotes}/$noteId/comments', data: {'body': body});
    final json = (response.data as Map)['data'] as Map;
    return ClinicalNoteCommentModel.fromJson(Map<String, dynamic>.from(json));
  }
}
