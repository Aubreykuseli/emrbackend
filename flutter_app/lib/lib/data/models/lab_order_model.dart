class LabOrderModel {
  final String orderId;
  final String patientId;
  final String? patientName;
  final String? hospitalNo;
  final String? encounterId;
  final String? panelId;
  final String? testName;
  final String? clinicalIndication;
  final String priority;
  final String? sampleType;
  final String status;
  final DateTime? specimenCollectedAt;
  final DateTime? specimenReceivedAt;
  final String? orderedByName;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final int version;

  LabOrderModel({
    required this.orderId,
    required this.patientId,
    this.patientName,
    this.hospitalNo,
    this.encounterId,
    this.panelId,
    this.testName,
    this.clinicalIndication,
    required this.priority,
    this.sampleType,
    required this.status,
    this.specimenCollectedAt,
    this.specimenReceivedAt,
    this.orderedByName,
    required this.createdAt,
    this.updatedAt,
    this.version = 1,
  });

  factory LabOrderModel.fromJson(Map<String, dynamic> json) {
    // orderer/ordered_by can arrive as: listLabOrders/getLabOrderChanges'
    // `orderer` join (this repo's own new endpoints, clean), OR
    // getLabOrder's `ordered_by` join — which, like vitals' recorded_by,
    // aliases to the SAME name as the raw ordered_by UUID column, so
    // PostgREST returns a {id, full_name} object there instead of the
    // UUID (a pre-existing quirk in lab.controller.js, not something to
    // silently "fix" here — just handle whatever shape actually arrives).
    String? orderedByName;
    if (json['orderer'] is Map) {
      orderedByName = json['orderer']?['full_name']?.toString();
    } else if (json['ordered_by'] is Map) {
      orderedByName = json['ordered_by']?['full_name']?.toString();
    } else {
      orderedByName = json['orderedByName']?.toString() ?? json['ordered_by_name']?.toString();
    }

    final patients = json['patients'];
    String? patientName = json['patientName']?.toString();
    String? hospitalNo = json['hospitalNo']?.toString() ?? json['hospital_no']?.toString();
    if (patientName == null && patients is Map) {
      patientName = '${patients['first_name'] ?? ''} ${patients['last_name'] ?? ''}'.trim();
      hospitalNo ??= patients['hospital_no']?.toString();
    }
    patientName ??= (json['patient_first_name'] != null || json['patient_last_name'] != null)
        ? '${json['patient_first_name'] ?? ''} ${json['patient_last_name'] ?? ''}'.trim()
        : null;
    hospitalNo ??= json['patient_hospital_no']?.toString();

    return LabOrderModel(
      orderId: json['orderId']?.toString() ?? json['id']?.toString() ?? '',
      patientId: json['patientId']?.toString() ?? json['patient_id']?.toString() ?? '',
      patientName: (patientName != null && patientName.isNotEmpty) ? patientName : null,
      hospitalNo: hospitalNo,
      encounterId: json['encounterId']?.toString() ?? json['encounter_id']?.toString(),
      panelId: json['panelId']?.toString() ?? json['panel_id']?.toString(),
      testName: json['testName']?.toString() ?? json['test_name']?.toString(),
      clinicalIndication: json['clinicalIndication']?.toString() ?? json['clinical_indication']?.toString(),
      priority: json['priority']?.toString() ?? 'routine',
      sampleType: json['sampleType']?.toString() ?? json['sample_type']?.toString(),
      status: json['status']?.toString() ?? 'ordered',
      specimenCollectedAt: DateTime.tryParse(
          (json['specimenCollectedAt'] ?? json['specimen_collected_at'])?.toString() ?? ''),
      specimenReceivedAt: DateTime.tryParse(
          (json['specimenReceivedAt'] ?? json['specimen_received_at'])?.toString() ?? ''),
      orderedByName: (orderedByName != null && orderedByName.isNotEmpty) ? orderedByName : null,
      createdAt: DateTime.tryParse((json['createdAt'] ?? json['created_at'])?.toString() ?? '') ?? DateTime.now(),
      updatedAt: json['updatedAt'] != null || json['updated_at'] != null
          ? DateTime.tryParse((json['updatedAt'] ?? json['updated_at']).toString())
          : null,
      version: json['version'] is int ? json['version'] as int : int.tryParse('${json['version'] ?? 1}') ?? 1,
    );
  }
}

class LabOrderSearchResult {
  final List<LabOrderModel> orders;
  final int currentPage;
  final int totalPages;
  final int total;
  final int limit;

  LabOrderSearchResult({
    required this.orders,
    required this.currentPage,
    required this.totalPages,
    required this.total,
    required this.limit,
  });

  factory LabOrderSearchResult.fromJson(Map<String, dynamic> json) {
    final list = (json['data'] as List<dynamic>?) ?? [];
    final pagination = json['pagination'] as Map<String, dynamic>?;
    final page = pagination?['page'] as int? ?? 1;
    final limit = pagination?['limit'] as int? ?? 20;
    final total = pagination?['total'] as int? ?? 0;
    final pages = pagination?['pages'] as int? ?? 1;

    return LabOrderSearchResult(
      orders: list.map((e) => LabOrderModel.fromJson(e as Map<String, dynamic>)).toList(),
      currentPage: page,
      totalPages: pages,
      total: total,
      limit: limit,
    );
  }
}

class LabResultModel {
  final String resultId;
  final String orderId;
  final String patientId;
  final String? patientName;
  final String? hospitalNo;
  final String testName;
  final String? resultValue;
  final double? resultNumeric;
  final String? unit;
  final String? referenceRange;
  final String? interpretation;
  final bool isAbnormal;
  final bool isCritical;
  final String resultStatus;
  final String? resultedByName;
  final DateTime? createdAt;

  LabResultModel({
    required this.resultId,
    required this.orderId,
    required this.patientId,
    this.patientName,
    this.hospitalNo,
    required this.testName,
    this.resultValue,
    this.resultNumeric,
    this.unit,
    this.referenceRange,
    this.interpretation,
    this.isAbnormal = false,
    this.isCritical = false,
    required this.resultStatus,
    this.resultedByName,
    this.createdAt,
  });

  factory LabResultModel.fromJson(Map<String, dynamic> json) {
    // resulter/resulted_by can arrive as: listLabResults' `resulter` join
    // (this repo's own new endpoint, clean), OR getLabResult's
    // `resulted_by` join — which, like orderer/ordered_by on LabOrderModel,
    // aliases to the SAME name as the raw resulted_by UUID column. Handle
    // whatever shape actually arrives, same reasoning as LabOrderModel above.
    String? resultedByName;
    if (json['resulter'] is Map) {
      resultedByName = json['resulter']?['full_name']?.toString();
    } else if (json['resulted_by'] is Map) {
      resultedByName = json['resulted_by']?['full_name']?.toString();
    } else {
      resultedByName = json['resultedByName']?.toString() ?? json['resulted_by_name']?.toString();
    }

    final patients = json['patients'];
    String? patientName = json['patientName']?.toString();
    String? hospitalNo = json['hospitalNo']?.toString() ?? json['hospital_no']?.toString();
    if (patientName == null && patients is Map) {
      patientName = '${patients['first_name'] ?? ''} ${patients['last_name'] ?? ''}'.trim();
      hospitalNo ??= patients['hospital_no']?.toString();
    }

    return LabResultModel(
      resultId: json['resultId']?.toString() ?? json['id']?.toString() ?? '',
      orderId: json['orderId']?.toString() ?? json['order_id']?.toString() ?? '',
      patientId: json['patientId']?.toString() ?? json['patient_id']?.toString() ?? '',
      patientName: (patientName != null && patientName.isNotEmpty) ? patientName : null,
      hospitalNo: hospitalNo,
      testName: json['testName']?.toString() ?? json['test_name']?.toString() ?? '',
      resultValue: json['resultValue']?.toString() ?? json['result_value']?.toString(),
      resultNumeric: (json['resultNumeric'] ?? json['result_numeric']) is num
          ? ((json['resultNumeric'] ?? json['result_numeric']) as num).toDouble()
          : null,
      unit: json['unit']?.toString(),
      referenceRange: json['referenceRange']?.toString() ?? json['reference_range']?.toString(),
      interpretation: json['interpretation']?.toString(),
      isAbnormal: json['isAbnormal'] as bool? ?? json['is_abnormal'] as bool? ?? false,
      isCritical: json['isCritical'] as bool? ?? json['is_critical'] as bool? ?? false,
      resultStatus: json['status']?.toString() ?? json['result_status']?.toString() ?? 'preliminary',
      resultedByName: (resultedByName != null && resultedByName.isNotEmpty) ? resultedByName : null,
      createdAt: DateTime.tryParse((json['createdAt'] ?? json['created_at'])?.toString() ?? ''),
    );
  }
}

class LabResultSearchResult {
  final List<LabResultModel> results;
  final int currentPage;
  final int totalPages;
  final int total;
  final int limit;

  LabResultSearchResult({
    required this.results,
    required this.currentPage,
    required this.totalPages,
    required this.total,
    required this.limit,
  });

  factory LabResultSearchResult.fromJson(Map<String, dynamic> json) {
    final list = (json['data'] as List<dynamic>?) ?? [];
    final pagination = json['pagination'] as Map<String, dynamic>?;
    final page = pagination?['page'] as int? ?? 1;
    final limit = pagination?['limit'] as int? ?? 20;
    final total = pagination?['total'] as int? ?? 0;
    final pages = pagination?['pages'] as int? ?? 1;

    return LabResultSearchResult(
      results: list.map((e) => LabResultModel.fromJson(e as Map<String, dynamic>)).toList(),
      currentPage: page,
      totalPages: pages,
      total: total,
      limit: limit,
    );
  }
}
