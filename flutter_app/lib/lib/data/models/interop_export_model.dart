class InteropExportModel {
  final String id;
  final String type;
  final String status;
  final String? notes;
  final DateTime createdAt;

  InteropExportModel({
    required this.id,
    required this.type,
    required this.status,
    this.notes,
    required this.createdAt,
  });

  factory InteropExportModel.fromJson(Map<String, dynamic> json) {
    return InteropExportModel(
      id: json['id']?.toString() ?? '',
      type: json['type'] ?? json['export_type'] ?? 'unknown',
      status: json['status'] ?? 'unknown',
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['created_at'] ?? json['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }
}
