/// A single patient allergy record, as returned by
/// GET /api/patients/:id/allergies.
class AllergyModel {
  final String id;
  final String allergen;
  final String allergenType; // drug | food | environmental | other
  final String? reaction;
  final String? severity; // mild | moderate | severe | life_threatening
  final String status; // active | inactive
  final String? reportedByName;
  final DateTime? reportedAt;

  const AllergyModel({
    required this.id,
    required this.allergen,
    required this.allergenType,
    this.reaction,
    this.severity,
    this.status = 'active',
    this.reportedByName,
    this.reportedAt,
  });

  factory AllergyModel.fromJson(Map<String, dynamic> json) {
    return AllergyModel(
      id: json['id']?.toString() ?? '',
      allergen: json['allergen']?.toString() ?? '',
      allergenType: json['allergen_type']?.toString() ?? json['allergenType']?.toString() ?? 'other',
      reaction: json['reaction']?.toString(),
      severity: json['severity']?.toString(),
      status: json['status']?.toString() ?? 'active',
      reportedByName: (json['profiles'] is Map) ? (json['profiles']['full_name']?.toString()) : null,
      reportedAt: json['reported_at'] != null ? DateTime.tryParse(json['reported_at'].toString()) : null,
    );
  }

  /// True for the severities that warrant a hard-stop-style prescribing
  /// warning rather than just an informational banner.
  bool get isHighSeverity => severity == 'severe' || severity == 'life_threatening';
}

/// Result of POST /api/pharmacy/allergy-check — used to warn a prescriber
/// before a drug order is confirmed.
class AllergyCheckResult {
  final bool hasAllergy;
  final List<AllergyCheckWarning> allergyWarnings;
  final bool interactionsFound;
  final List<DrugInteractionWarning> interactionWarnings;
  final bool safeToPrescribe;
  final String? pregnancyCategory;
  final bool? breastfeedingSafe;

  const AllergyCheckResult({
    required this.hasAllergy,
    required this.allergyWarnings,
    required this.interactionsFound,
    required this.interactionWarnings,
    required this.safeToPrescribe,
    this.pregnancyCategory,
    this.breastfeedingSafe,
  });

  factory AllergyCheckResult.fromJson(Map<String, dynamic> json) {
    final allergyCheck = (json['allergy_check'] as Map?) ?? const {};
    final interactionCheck = (json['interaction_check'] as Map?) ?? const {};
    final safety = (json['safety_warnings'] as Map?) ?? const {};
    return AllergyCheckResult(
      hasAllergy: allergyCheck['has_allergy'] == true,
      allergyWarnings: ((allergyCheck['warnings'] as List?) ?? const [])
          .whereType<Map>()
          .map((w) => AllergyCheckWarning.fromJson(Map<String, dynamic>.from(w)))
          .where((w) => w.match)
          .toList(),
      interactionsFound: interactionCheck['interactions_found'] == true,
      interactionWarnings: ((interactionCheck['warnings'] as List?) ?? const [])
          .whereType<Map>()
          .map((w) => DrugInteractionWarning.fromJson(Map<String, dynamic>.from(w)))
          .toList(),
      safeToPrescribe: json['safe_to_prescribe'] == true,
      pregnancyCategory: safety['pregnancy_category']?.toString(),
      breastfeedingSafe: safety['breastfeeding_safe'] as bool?,
    );
  }
}

class AllergyCheckWarning {
  final String allergen;
  final String? severity;
  final String? reaction;
  final bool match;

  const AllergyCheckWarning({required this.allergen, this.severity, this.reaction, required this.match});

  factory AllergyCheckWarning.fromJson(Map<String, dynamic> json) => AllergyCheckWarning(
        allergen: json['allergen']?.toString() ?? '',
        severity: json['severity']?.toString(),
        reaction: json['reaction']?.toString(),
        match: json['match'] == true,
      );
}

class DrugInteractionWarning {
  final String withDrug;
  final String? severity;
  final String? description;
  final String? management;

  const DrugInteractionWarning({required this.withDrug, this.severity, this.description, this.management});

  factory DrugInteractionWarning.fromJson(Map<String, dynamic> json) => DrugInteractionWarning(
        withDrug: json['with_drug']?.toString() ?? '',
        severity: json['severity']?.toString(),
        description: json['description']?.toString(),
        management: json['management']?.toString(),
      );
}
