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

  Future<void> exportMohReport({String? query});
  Future<void> exportHl7({String? query});
  Future<void> exportFhir({String? resource, String? id});
}
