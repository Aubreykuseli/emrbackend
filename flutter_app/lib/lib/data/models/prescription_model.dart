class PrescriptionModel {
  final String prescriptionId;
  final String patientId;
  final String? patientName;
  final String? hospitalNo;
  final String? encounterId;
  final String? drugId;
  final String drugName;
  final String? formulation;
  final String? strength;
  final String dose;
  final String route;
  final String frequency;
  final String? duration;
  final int? quantity;
  final String? indication;
  final String? specialInstructions;
  final int refillsAllowed;
  final String status;
  final String? prescribedByName;
  final DateTime? validUntil;
  final DateTime createdAt;

  PrescriptionModel({
    required this.prescriptionId,
    required this.patientId,
    this.patientName,
    this.hospitalNo,
    this.encounterId,
    this.drugId,
    required this.drugName,
    this.formulation,
    this.strength,
    required this.dose,
    required this.route,
    required this.frequency,
    this.duration,
    this.quantity,
    this.indication,
    this.specialInstructions,
    this.refillsAllowed = 0,
    required this.status,
    this.prescribedByName,
    this.validUntil,
    required this.createdAt,
  });

  factory PrescriptionModel.fromJson(Map<String, dynamic> json) {
    // Same dual-shape handling as LabOrderModel.fromJson: listPrescriptions'
    // `prescriber` join vs getPrescription's `prescribed_by` join (which
    // aliases to the same name as the raw prescribed_by UUID column).
    String? prescribedByName;
    if (json['prescriber'] is Map) {
      prescribedByName = json['prescriber']?['full_name']?.toString();
    } else if (json['prescribed_by'] is Map) {
      prescribedByName = json['prescribed_by']?['full_name']?.toString();
    } else {
      prescribedByName = json['prescribedByName']?.toString() ?? json['prescribed_by_name']?.toString();
    }

    final patients = json['patients'];
    String? patientName = json['patientName']?.toString();
    String? hospitalNo = json['hospitalNo']?.toString() ?? json['hospital_no']?.toString();
    if (patientName == null && patients is Map) {
      patientName = '${patients['first_name'] ?? ''} ${patients['last_name'] ?? ''}'.trim();
      hospitalNo ??= patients['hospital_no']?.toString();
    }

    return PrescriptionModel(
      prescriptionId: json['prescriptionId']?.toString() ?? json['id']?.toString() ?? '',
      patientId: json['patientId']?.toString() ?? json['patient_id']?.toString() ?? '',
      patientName: (patientName != null && patientName.isNotEmpty) ? patientName : null,
      hospitalNo: hospitalNo,
      encounterId: json['encounterId']?.toString() ?? json['encounter_id']?.toString(),
      drugId: json['drugId']?.toString() ?? json['drug_id']?.toString(),
      drugName: json['drugName']?.toString() ?? json['drug_name']?.toString() ?? '',
      formulation: json['formulation']?.toString(),
      strength: json['strength']?.toString(),
      dose: json['dose']?.toString() ?? '',
      route: json['route']?.toString() ?? '',
      frequency: json['frequency']?.toString() ?? '',
      duration: json['duration']?.toString(),
      quantity: json['quantity'] is int
          ? json['quantity'] as int
          : int.tryParse('${json['quantity'] ?? ''}'),
      indication: json['indication']?.toString(),
      specialInstructions: json['specialInstructions']?.toString() ?? json['special_instructions']?.toString(),
      refillsAllowed: json['refillsAllowed'] is int
          ? json['refillsAllowed'] as int
          : int.tryParse('${json['refills_allowed'] ?? 0}') ?? 0,
      status: json['status']?.toString() ?? 'active',
      prescribedByName: (prescribedByName != null && prescribedByName.isNotEmpty) ? prescribedByName : null,
      validUntil: DateTime.tryParse((json['validUntil'] ?? json['valid_until'])?.toString() ?? ''),
      createdAt: DateTime.tryParse((json['createdAt'] ?? json['created_at'])?.toString() ?? '') ?? DateTime.now(),
    );
  }

  // 'pending_sync' is a client-only pseudo-status (never sent to or
  // returned by the backend, whose real statuses are active/dispensed/
  // partially_dispensed/cancelled) — see PrescriptionOfflineStore. Used
  // to build an optimistic row for the list while a create is still
  // queued offline, from the same payload shape createPrescription()
  // sends the API.
  factory PrescriptionModel.fromPendingPayload(
    String localId,
    Map<String, dynamic> payload, {
    String? patientName,
    required DateTime queuedAt,
  }) {
    return PrescriptionModel(
      prescriptionId: localId,
      patientId: payload['patientId']?.toString() ?? '',
      patientName: patientName,
      drugName: payload['drugName']?.toString() ?? '',
      formulation: payload['formulation']?.toString(),
      strength: payload['strength']?.toString(),
      dose: payload['dose']?.toString() ?? '',
      route: payload['route']?.toString() ?? '',
      frequency: payload['frequency']?.toString() ?? '',
      duration: payload['duration']?.toString(),
      quantity: payload['quantity'] as int?,
      indication: payload['indication']?.toString(),
      specialInstructions: payload['specialInstructions']?.toString(),
      refillsAllowed: payload['refillsAllowed'] as int? ?? 0,
      status: 'pending_sync',
      createdAt: queuedAt,
    );
  }
}

class PrescriptionSearchResult {
  final List<PrescriptionModel> prescriptions;
  final int currentPage;
  final int totalPages;
  final int total;
  final int limit;

  PrescriptionSearchResult({
    required this.prescriptions,
    required this.currentPage,
    required this.totalPages,
    required this.total,
    required this.limit,
  });

  // Handles both response shapes this API returns: listPrescriptions'
  // { page, limit, total, pages } (mirrors listLabOrders) and
  // getPatientPrescriptions'/getEncounterPrescriptions' pre-existing
  // { currentPage, limit, total, totalPages } shape.
  factory PrescriptionSearchResult.fromJson(Map<String, dynamic> json) {
    final list = (json['data'] as List<dynamic>?) ?? [];
    final pagination = json['pagination'] as Map<String, dynamic>?;
    final page = pagination?['page'] as int? ?? pagination?['currentPage'] as int? ?? 1;
    final limit = pagination?['limit'] as int? ?? 20;
    final total = pagination?['total'] as int? ?? 0;
    final pages = pagination?['pages'] as int? ?? pagination?['totalPages'] as int? ?? 1;

    return PrescriptionSearchResult(
      prescriptions: list.map((e) => PrescriptionModel.fromJson(e as Map<String, dynamic>)).toList(),
      currentPage: page,
      totalPages: pages,
      total: total,
      limit: limit,
    );
  }
}

class DispenseResult {
  final String dispenseId;
  final String prescriptionId;
  final int quantityDispensed;
  final String status;

  DispenseResult({
    required this.dispenseId,
    required this.prescriptionId,
    required this.quantityDispensed,
    required this.status,
  });

  factory DispenseResult.fromJson(Map<String, dynamic> json) {
    return DispenseResult(
      dispenseId: json['dispenseId']?.toString() ?? '',
      prescriptionId: json['prescriptionId']?.toString() ?? '',
      quantityDispensed: json['quantityDispensed'] is int
          ? json['quantityDispensed'] as int
          : int.tryParse('${json['quantityDispensed'] ?? 0}') ?? 0,
      status: json['status']?.toString() ?? '',
    );
  }
}
