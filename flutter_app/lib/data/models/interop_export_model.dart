class InteropExportModel {
  final String id;
  final String type;
  final String status;
  final String? notes;
  final String? query;
  final String? patientId;
  final String? requestedBy;
  final String? requestedByName;
  final Map<String, dynamic>? payload;
  final DateTime createdAt;
  final DateTime? updatedAt;

  InteropExportModel({
    required this.id,
    required this.type,
    required this.status,
    this.notes,
    this.query,
    this.patientId,
    this.requestedBy,
    this.requestedByName,
    this.payload,
    required this.createdAt,
    this.updatedAt,
  });

  factory InteropExportModel.fromJson(Map<String, dynamic> json) {
    return InteropExportModel(
      id: json['id']?.toString() ?? '',
      type: json['type'] ?? json['export_type'] ?? 'unknown',
      status: json['status'] ?? 'unknown',
      notes: json['notes'] as String?,
      query: json['query'] as String?,
      patientId: json['patient_id']?.toString() ?? json['patientId']?.toString(),
      requestedBy: json['requested_by']?.toString() ?? json['requestedBy']?.toString(),
      requestedByName: json['requested_by_name'] as String? ?? json['requestedByName'] as String?,
      payload: json['payload'] is Map<String, dynamic> ? json['payload'] as Map<String, dynamic> : null,
      createdAt: DateTime.parse(json['created_at'] ?? json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: (json['updated_at'] ?? json['updatedAt']) != null
          ? DateTime.tryParse((json['updated_at'] ?? json['updatedAt']).toString())
          : null,
    );
  }
}
