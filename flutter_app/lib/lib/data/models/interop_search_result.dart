import 'interop_export_model.dart';

class InteropSearchResult {
  final List<InteropExportModel> items;
  final int currentPage;
  final int totalPages;
  final int total;
  final int limit;

  InteropSearchResult({
    required this.items,
    required this.currentPage,
    required this.totalPages,
    required this.total,
    required this.limit,
  });

  factory InteropSearchResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as List? ?? [];
    final items = data
        .map((e) => InteropExportModel.fromJson(e as Map<String, dynamic>))
        .toList();
    return InteropSearchResult(
      items: items,
      currentPage: json['currentPage'] ?? json['page'] ?? 1,
      totalPages: json['totalPages'] ?? json['total_pages'] ?? 1,
      total: json['total'] ?? items.length,
      limit: json['limit'] ?? json['perPage'] ?? items.length,
    );
  }
}
