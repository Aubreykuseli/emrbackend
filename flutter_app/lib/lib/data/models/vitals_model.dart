class VitalsModel {
  final String vitalId;
  final String patientId;
  final String? patientName;
  final String? hospitalNo;
  final String? encounterId;
  final double? temperature;
  final int? bpSystolic;
  final int? bpDiastolic;
  final int? pulseRate;
  final int? respiratoryRate;
  final double? oxygenSaturation;
  final double? weight;
  final double? height;
  final double? bmi;
  final int? painScore;
  final double? bloodGlucose;
  final int? gcsEye;
  final int? gcsVerbal;
  final int? gcsMotor;
  final int? earlyWarningScore;
  final String? position;
  final String? notes;
  final String? recordedByName;
  final DateTime recordedAt;
  final DateTime? updatedAt;
  final int version;

  VitalsModel({
    required this.vitalId,
    required this.patientId,
    this.patientName,
    this.hospitalNo,
    this.encounterId,
    this.temperature,
    this.bpSystolic,
    this.bpDiastolic,
    this.pulseRate,
    this.respiratoryRate,
    this.oxygenSaturation,
    this.weight,
    this.height,
    this.bmi,
    this.painScore,
    this.bloodGlucose,
    this.gcsEye,
    this.gcsVerbal,
    this.gcsMotor,
    this.earlyWarningScore,
    this.position,
    this.notes,
    this.recordedByName,
    required this.recordedAt,
    this.updatedAt,
    this.version = 1,
  });

  static double? _toDouble(dynamic v) {
    if (v == null) return null;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString());
  }

  static int? _toInt(dynamic v) {
    if (v == null) return null;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString());
  }

  factory VitalsModel.fromJson(Map<String, dynamic> json) {
    // recorded-by can arrive three ways depending on which endpoint this
    // came from: listVitals's `recorder` join (clean), getVitals's
    // `recorded_by` join — which, because the backend aliases the join to
    // the SAME name as the raw recorded_by UUID column, PostgREST returns
    // as a {id, full_name} object rather than the UUID (a pre-existing
    // quirk in vitals.controller.js, not something to "fix" defensively
    // away from here — just handle whatever shape actually comes back) —
    // or getVitalsChanges' already-flattened `recorded_by_name`.
    String? recordedByName;
    if (json['recorder'] is Map) {
      recordedByName = json['recorder']?['full_name']?.toString();
    } else if (json['recorded_by'] is Map) {
      recordedByName = json['recorded_by']?['full_name']?.toString();
    } else {
      recordedByName = json['recordedByName']?.toString() ?? json['recorded_by_name']?.toString();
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

    return VitalsModel(
      vitalId: json['vitalId']?.toString() ?? json['id']?.toString() ?? '',
      patientId: json['patientId']?.toString() ?? json['patient_id']?.toString() ?? '',
      patientName: (patientName != null && patientName.isNotEmpty) ? patientName : null,
      hospitalNo: hospitalNo,
      encounterId: json['encounterId']?.toString() ?? json['encounter_id']?.toString(),
      temperature: _toDouble(json['temperature']),
      bpSystolic: _toInt(json['bpSystolic'] ?? json['bp_systolic']),
      bpDiastolic: _toInt(json['bpDiastolic'] ?? json['bp_diastolic']),
      pulseRate: _toInt(json['pulseRate'] ?? json['pulse_rate']),
      respiratoryRate: _toInt(json['respiratoryRate'] ?? json['respiratory_rate']),
      oxygenSaturation: _toDouble(json['oxygenSaturation'] ?? json['oxygen_saturation']),
      weight: _toDouble(json['weight']),
      height: _toDouble(json['height']),
      bmi: _toDouble(json['bmi']),
      painScore: _toInt(json['painScore'] ?? json['pain_score']),
      bloodGlucose: _toDouble(json['bloodGlucose'] ?? json['blood_glucose']),
      gcsEye: _toInt(json['gcsEye'] ?? json['gcs_eye']),
      gcsVerbal: _toInt(json['gcsVerbal'] ?? json['gcs_verbal']),
      gcsMotor: _toInt(json['gcsMotor'] ?? json['gcs_motor']),
      earlyWarningScore: _toInt(json['earlyWarningScore'] ?? json['early_warning_score']),
      position: json['position']?.toString(),
      notes: json['notes']?.toString(),
      recordedByName: (recordedByName != null && recordedByName.isNotEmpty) ? recordedByName : null,
      recordedAt: json['recordedAt'] != null
          ? DateTime.tryParse(json['recordedAt'].toString()) ?? DateTime.now()
          : json['recorded_at'] != null
              ? DateTime.tryParse(json['recorded_at'].toString()) ?? DateTime.now()
              : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'].toString())
          : json['updated_at'] != null
              ? DateTime.tryParse(json['updated_at'].toString())
              : null,
      version: _toInt(json['version']) ?? 1,
    );
  }
}

class VitalsSearchResult {
  final List<VitalsModel> vitals;
  final int currentPage;
  final int totalPages;
  final int total;
  final int limit;

  VitalsSearchResult({
    required this.vitals,
    required this.currentPage,
    required this.totalPages,
    required this.total,
    required this.limit,
  });

  factory VitalsSearchResult.fromJson(Map<String, dynamic> json) {
    final list = (json['data'] as List<dynamic>?) ?? [];
    final pagination = json['pagination'] as Map<String, dynamic>?;
    final page = pagination?['page'] as int? ?? 1;
    final limit = pagination?['limit'] as int? ?? 20;
    final total = pagination?['total'] as int? ?? 0;
    final pages = pagination?['pages'] as int? ?? 1;

    return VitalsSearchResult(
      vitals: list.map((e) => VitalsModel.fromJson(e as Map<String, dynamic>)).toList(),
      currentPage: page,
      totalPages: pages,
      total: total,
      limit: limit,
    );
  }
}
