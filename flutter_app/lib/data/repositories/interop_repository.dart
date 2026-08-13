import 'package:mustteach_emr/data/models/interop_export_model.dart';
import 'package:mustteach_emr/data/models/interop_search_result.dart';

abstract class InteropRepository {
  Future<InteropSearchResult> searchExports({
    String? search,
    int page = 1,
    int limit = 20,
    String orderBy = 'created_at',
    String orderDir = 'desc',
    String? type,
    String? status,
  });

  Future<InteropExportModel> getExport(String id);

  /// Manually creates an export log record (data_manager+/admins).
  Future<InteropExportModel> createExport({
    required String type,
    String status = 'completed',
    String? notes,
    String? query,
    String? patientId,
  });

  /// Edits status/notes/query on an existing record (data_manager+/admins).
  Future<InteropExportModel> updateExport(
    String id, {
    String? status,
    String? notes,
    String? query,
  });

  /// Deletes an export record (admins only).
  Future<void> deleteExport(String id);

  Future<void> exportMohReport({String? query, String? fromDate, String? toDate});
  Future<void> exportHl7({String? query, String? patientId});
  Future<void> exportFhir({String? resource, String? id});
}
