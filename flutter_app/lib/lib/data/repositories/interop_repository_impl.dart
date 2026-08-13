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
  Future<void> exportMohReport({String? query}) async {
    await _apiClient.post(
      '/interop/export/moh-report',
      data: {if (query != null) 'query': query},
    );
  }

  @override
  Future<void> exportHl7({String? query}) async {
    await _apiClient.post(
      '/interop/hl7/export',
      data: {if (query != null) 'query': query},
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
