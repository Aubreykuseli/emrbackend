import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/data/models/interop_export_model.dart';
import 'package:mustteach_emr/data/models/interop_search_result.dart';
import 'package:mustteach_emr/data/repositories/interop_repository.dart';

class InteropRepositoryImpl implements InteropRepository {
  final ApiClient _apiClient;

  InteropRepositoryImpl({required ApiClient apiClient})
    : _apiClient = apiClient;

  @override
  Future<InteropSearchResult> searchExports({
    String? search,
    int page = 1,
    int limit = 20,
    String orderBy = 'created_at',
    String orderDir = 'desc',
    String? type,
    String? status,
  }) async {
    final qp = <String, dynamic>{
      'page': page,
      'limit': limit,
      'orderBy': orderBy,
      'orderDir': orderDir,
      if (search != null && search.isNotEmpty) 'search': search,
      if (type != null && type.isNotEmpty) 'type': type,
      if (status != null && status.isNotEmpty) 'status': status,
    };
    final resp = await _apiClient.get('/interop/exports', queryParameters: qp);
    final data = resp.data;
    if (data is Map<String, dynamic>) {
      return InteropSearchResult.fromJson(data);
    }
    // Fallback: try list
    if (data is List) {
      final items = data
          .map((e) => InteropExportModel.fromJson(e as Map<String, dynamic>))
          .toList();
      return InteropSearchResult(
        items: items,
        currentPage: page,
        totalPages: 1,
        total: items.length,
        limit: limit,
      );
    }
    return InteropSearchResult(
      items: [],
      currentPage: page,
      totalPages: 1,
      total: 0,
      limit: limit,
    );
  }

  @override
  Future<InteropExportModel> getExport(String id) async {
    final resp = await _apiClient.get('/interop/exports/$id');
    final data = resp.data;
    if (data is Map<String, dynamic> && data['data'] is Map<String, dynamic>) {
      return InteropExportModel.fromJson(data['data'] as Map<String, dynamic>);
    }
    throw Exception('Unexpected response fetching export record');
  }

  @override
  Future<InteropExportModel> createExport({
    required String type,
    String status = 'completed',
    String? notes,
    String? query,
    String? patientId,
  }) async {
    final resp = await _apiClient.post(
      '/interop/exports',
      data: {
        'type': type,
        'status': status,
        if (notes != null && notes.isNotEmpty) 'notes': notes,
        if (query != null && query.isNotEmpty) 'query': query,
        if (patientId != null && patientId.isNotEmpty) 'patientId': patientId,
      },
    );
    final data = resp.data;
    if (data is Map<String, dynamic> && data['data'] is Map<String, dynamic>) {
      return InteropExportModel.fromJson(data['data'] as Map<String, dynamic>);
    }
    throw Exception('Unexpected response creating export record');
  }

  @override
  Future<InteropExportModel> updateExport(
    String id, {
    String? status,
    String? notes,
    String? query,
  }) async {
    final resp = await _apiClient.put(
      '/interop/exports/$id',
      data: {
        if (status != null) 'status': status,
        if (notes != null) 'notes': notes,
        if (query != null) 'query': query,
      },
    );
    final data = resp.data;
    if (data is Map<String, dynamic> && data['data'] is Map<String, dynamic>) {
      return InteropExportModel.fromJson(data['data'] as Map<String, dynamic>);
    }
    throw Exception('Unexpected response updating export record');
  }

  @override
  Future<void> deleteExport(String id) async {
    await _apiClient.delete('/interop/exports/$id');
  }

  @override
  Future<void> exportMohReport({String? query, String? fromDate, String? toDate}) async {
    // Backend requires fromDate/toDate (see mohReportSchema in
    // interop.controller.js) — default to the trailing 30 days when the
    // caller doesn't supply an explicit range so the "Export MoH" button
    // always works rather than 400ing.
    final now = DateTime.now().toUtc();
    final resolvedTo = toDate ?? now.toIso8601String();
    final resolvedFrom = fromDate ?? now.subtract(const Duration(days: 30)).toIso8601String();
    await _apiClient.post(
      '/interop/export/moh-report',
      data: {
        'fromDate': resolvedFrom,
        'toDate': resolvedTo,
        if (query != null && query.isNotEmpty) 'query': query,
      },
    );
  }

  @override
  Future<void> exportHl7({String? query, String? patientId}) async {
    await _apiClient.post(
      '/interop/hl7/export',
      data: {
        if (query != null) 'query': query,
        if (patientId != null) 'patientId': patientId,
      },
    );
  }

  @override
  Future<void> exportFhir({String? resource, String? id}) async {
    final path = resource != null
        ? '/interop/fhir/$resource'
        : '/interop/fhir/export';
    await _apiClient.post(path, data: {if (id != null) 'id': id});
  }
}
