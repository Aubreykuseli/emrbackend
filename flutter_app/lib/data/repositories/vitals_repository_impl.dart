// lib/data/repositories/vitals_repository_impl.dart
//
// Offline-first, same recipe as encounter_repository_impl.dart.

import 'dart:convert';
import 'package:uuid/uuid.dart';
import 'package:mustteach_emr/config/app_config.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/data/local/app_database.dart';
import 'package:mustteach_emr/data/models/vitals_model.dart';
import 'package:mustteach_emr/data/repositories/vitals_repository.dart';

const _uuid = Uuid();

class VitalsRepositoryImpl implements VitalsRepository {
  final ApiClient _apiClient;
  final AppDatabase _db;
  final String? Function() _currentUserId;

  VitalsRepositoryImpl({
    required ApiClient apiClient,
    required AppDatabase db,
    required String? Function() currentUserId,
  })  : _apiClient = apiClient,
        _db = db,
        _currentUserId = currentUserId;

  double? _bmiOf(double? weight, double? height) {
    if (weight == null || height == null || height == 0) return null;
    final h = height / 100;
    return double.parse((weight / (h * h)).toStringAsFixed(2));
  }

  @override
  Future<VitalsSearchResult> searchVitals({
    String? search,
    int page = 1,
    int limit = 20,
    String orderBy = 'recorded_at',
    String orderDir = 'desc',
    String? patientId,
    String? encounterId,
  }) async {
    var rows = await _db.watchVitals(patientId: patientId, encounterId: encounterId).first;

    if (search != null && search.trim().length >= 2) {
      final term = search.trim().toLowerCase();
      rows = rows.where((r) {
        final name = '${r.patientFirstName ?? ''} ${r.patientLastName ?? ''}'.toLowerCase();
        final hosp = (r.patientHospitalNo ?? '').toLowerCase();
        final notes = (r.notes ?? '').toLowerCase();
        return name.contains(term) || hosp.contains(term) || notes.contains(term);
      }).toList();
    }

    final ascending = orderDir == 'asc';
    int cmp(LocalVital a, LocalVital b) {
      int result;
      switch (orderBy) {
        case 'patient_name':
          final an = '${a.patientFirstName ?? ''} ${a.patientLastName ?? ''}';
          final bn = '${b.patientFirstName ?? ''} ${b.patientLastName ?? ''}';
          result = an.compareTo(bn);
          break;
        case 'early_warning_score':
          result = (a.earlyWarningScore ?? -1).compareTo(b.earlyWarningScore ?? -1);
          break;
        default:
          final ar = a.recordedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          final br = b.recordedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          result = ar.compareTo(br);
      }
      return ascending ? result : -result;
    }

    rows.sort(cmp);

    final start = ((page - 1) * limit).clamp(0, rows.length);
    final end = (start + limit).clamp(0, rows.length);
    return VitalsSearchResult(
      vitals: rows.sublist(start, end).map(_fromLocal).toList(),
      currentPage: page,
      totalPages: (rows.length / limit).ceil().clamp(1, 1 << 30),
      total: rows.length,
      limit: limit,
    );
  }

  @override
  Future<VitalsModel> getVitalById(String vitalId) async {
    final local = await _db.getVitalById(vitalId);
    if (local != null) return _fromLocal(local);

    final response = await _apiClient.get('${Endpoints.vitals}/$vitalId');
    final data = _unwrap(response.data);
    final model = VitalsModel.fromJson(data);
    await _cacheFromServer(data);
    return model;
  }

  @override
  Future<VitalsModel> recordVitals({
    required String patientId,
    String? encounterId,
    double? temperature,
    int? bpSystolic,
    int? bpDiastolic,
    int? pulseRate,
    int? respiratoryRate,
    double? oxygenSaturation,
    double? weight,
    double? height,
    int? painScore,
    double? bloodGlucose,
    int? gcsEye,
    int? gcsVerbal,
    int? gcsMotor,
    int? earlyWarningScore,
    String? position,
    String? notes,
    String? patientDisplayName,
    String? patientHospitalNo,
  }) async {
    final localId = _uuid.v4();
    final mutationId = _uuid.v4();
    final now = DateTime.now();
    final bmi = _bmiOf(weight, height);

    final payload = <String, dynamic>{
      'patientId': patientId,
      if (encounterId != null && encounterId.isNotEmpty) 'encounterId': encounterId,
      if (temperature != null) 'temperature': temperature,
      if (bpSystolic != null) 'bpSystolic': bpSystolic,
      if (bpDiastolic != null) 'bpDiastolic': bpDiastolic,
      if (pulseRate != null) 'pulseRate': pulseRate,
      if (respiratoryRate != null) 'respiratoryRate': respiratoryRate,
      if (oxygenSaturation != null) 'oxygenSaturation': oxygenSaturation,
      if (weight != null) 'weight': weight,
      if (height != null) 'height': height,
      if (painScore != null) 'painScore': painScore,
      if (bloodGlucose != null) 'bloodGlucose': bloodGlucose,
      if (gcsEye != null) 'gcsEye': gcsEye,
      if (gcsVerbal != null) 'gcsVerbal': gcsVerbal,
      if (gcsMotor != null) 'gcsMotor': gcsMotor,
      if (earlyWarningScore != null) 'earlyWarningScore': earlyWarningScore,
      if (position != null && position.isNotEmpty) 'position': position,
      if (notes != null && notes.isNotEmpty) 'notes': notes,
    };

    final nameParts = (patientDisplayName ?? '').trim().split(RegExp(r'\s+'));
    final patientFirstName = nameParts.isNotEmpty && nameParts.first.isNotEmpty ? nameParts.first : null;
    final patientLastName = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : null;

    await _db.transaction(() async {
      await _db.into(_db.localVitals).insert(LocalVitalsCompanion.insert(
            id: localId,
            localOnlyId: Value(localId),
            patientId: patientId,
            encounterId: Value(encounterId),
            temperature: Value(temperature),
            bpSystolic: Value(bpSystolic),
            bpDiastolic: Value(bpDiastolic),
            pulseRate: Value(pulseRate),
            respiratoryRate: Value(respiratoryRate),
            oxygenSaturation: Value(oxygenSaturation),
            weight: Value(weight),
            height: Value(height),
            bmi: Value(bmi),
            painScore: Value(painScore),
            bloodGlucose: Value(bloodGlucose),
            gcsEye: Value(gcsEye),
            gcsVerbal: Value(gcsVerbal),
            gcsMotor: Value(gcsMotor),
            earlyWarningScore: Value(earlyWarningScore),
            position: Value(position),
            notes: Value(notes),
            recordedAt: Value(now),
            updatedAt: Value(now),
            version: const Value(0),
            hasPendingChanges: const Value(true),
            patientFirstName: Value(patientFirstName),
            patientLastName: Value(patientLastName),
            patientHospitalNo: Value(patientHospitalNo),
          ));

      await _db.into(_db.pendingMutations).insert(PendingMutationsCompanion.insert(
            id: mutationId,
            entityType: 'vital',
            entityId: localId,
            operation: 'create',
            payloadJson: jsonEncode(payload),
            createdAt: now,
            createdBy: Value(_currentUserId()),
          ));
    });

    return VitalsModel(
      vitalId: localId,
      patientId: patientId,
      patientName: patientDisplayName,
      hospitalNo: patientHospitalNo,
      encounterId: encounterId,
      temperature: temperature,
      bpSystolic: bpSystolic,
      bpDiastolic: bpDiastolic,
      pulseRate: pulseRate,
      respiratoryRate: respiratoryRate,
      oxygenSaturation: oxygenSaturation,
      weight: weight,
      height: height,
      bmi: bmi,
      painScore: painScore,
      bloodGlucose: bloodGlucose,
      gcsEye: gcsEye,
      gcsVerbal: gcsVerbal,
      gcsMotor: gcsMotor,
      earlyWarningScore: earlyWarningScore,
      position: position,
      notes: notes,
      recordedAt: now,
      updatedAt: now,
      version: 0,
    );
  }

  @override
  Future<VitalsModel> updateVitals(
    String vitalId, {
    double? temperature,
    int? bpSystolic,
    int? bpDiastolic,
    int? pulseRate,
    int? respiratoryRate,
    double? oxygenSaturation,
    double? weight,
    double? height,
    int? painScore,
    double? bloodGlucose,
    String? notes,
  }) async {
    final current = await _db.getVitalById(vitalId);
    if (current == null) {
      throw StateError(
        'updateVitals called for a record not present in the local cache ($vitalId). '
        'Fetch via getVitalById first so a baseVersion is available to send.',
      );
    }

    final mutationId = _uuid.v4();
    final now = DateTime.now();
    final effectiveWeight = weight ?? current.weight;
    final effectiveHeight = height ?? current.height;
    final bmi = _bmiOf(effectiveWeight, effectiveHeight);

    final payload = <String, dynamic>{
      if (temperature != null) 'temperature': temperature,
      if (bpSystolic != null) 'bpSystolic': bpSystolic,
      if (bpDiastolic != null) 'bpDiastolic': bpDiastolic,
      if (pulseRate != null) 'pulseRate': pulseRate,
      if (respiratoryRate != null) 'respiratoryRate': respiratoryRate,
      if (oxygenSaturation != null) 'oxygenSaturation': oxygenSaturation,
      if (weight != null) 'weight': weight,
      if (height != null) 'height': height,
      if (painScore != null) 'painScore': painScore,
      if (bloodGlucose != null) 'bloodGlucose': bloodGlucose,
      if (notes != null) 'notes': notes,
    };

    await _db.transaction(() async {
      await (_db.update(_db.localVitals)..where((t) => t.id.equals(vitalId))).write(
        LocalVitalsCompanion(
          temperature: temperature != null ? Value(temperature) : const Value.absent(),
          bpSystolic: bpSystolic != null ? Value(bpSystolic) : const Value.absent(),
          bpDiastolic: bpDiastolic != null ? Value(bpDiastolic) : const Value.absent(),
          pulseRate: pulseRate != null ? Value(pulseRate) : const Value.absent(),
          respiratoryRate: respiratoryRate != null ? Value(respiratoryRate) : const Value.absent(),
          oxygenSaturation: oxygenSaturation != null ? Value(oxygenSaturation) : const Value.absent(),
          weight: weight != null ? Value(weight) : const Value.absent(),
          height: height != null ? Value(height) : const Value.absent(),
          bmi: Value(bmi),
          painScore: painScore != null ? Value(painScore) : const Value.absent(),
          bloodGlucose: bloodGlucose != null ? Value(bloodGlucose) : const Value.absent(),
          notes: notes != null ? Value(notes) : const Value.absent(),
          updatedAt: Value(now),
          hasPendingChanges: const Value(true),
        ),
      );

      await _db.into(_db.pendingMutations).insert(PendingMutationsCompanion.insert(
            id: mutationId,
            entityType: 'vital',
            entityId: vitalId,
            operation: 'update',
            payloadJson: jsonEncode(payload),
            baseVersion: Value(current.version),
            createdAt: now,
            createdBy: Value(_currentUserId()),
          ));
    });

    final refreshed = await _db.getVitalById(vitalId);
    return _fromLocal(refreshed!);
  }

  @override
  Future<VitalsSearchResult> getPatientVitals(String patientId, {int page = 1, int limit = 20}) async {
    final rows = await _db.watchVitals(patientId: patientId).first;
    final start = ((page - 1) * limit).clamp(0, rows.length);
    final end = (start + limit).clamp(0, rows.length);
    return VitalsSearchResult(
      vitals: rows.sublist(start, end).map(_fromLocal).toList(),
      currentPage: page,
      totalPages: (rows.length / limit).ceil().clamp(1, 1 << 30),
      total: rows.length,
      limit: limit,
    );
  }

  VitalsModel _fromLocal(LocalVital row) {
    final fullName = '${row.patientFirstName ?? ''} ${row.patientLastName ?? ''}'.trim();
    return VitalsModel(
      vitalId: row.id,
      patientId: row.patientId,
      patientName: fullName.isNotEmpty ? fullName : null,
      hospitalNo: row.patientHospitalNo,
      encounterId: row.encounterId,
      temperature: row.temperature,
      bpSystolic: row.bpSystolic,
      bpDiastolic: row.bpDiastolic,
      pulseRate: row.pulseRate,
      respiratoryRate: row.respiratoryRate,
      oxygenSaturation: row.oxygenSaturation,
      weight: row.weight,
      height: row.height,
      bmi: row.bmi,
      painScore: row.painScore,
      bloodGlucose: row.bloodGlucose,
      gcsEye: row.gcsEye,
      gcsVerbal: row.gcsVerbal,
      gcsMotor: row.gcsMotor,
      earlyWarningScore: row.earlyWarningScore,
      position: row.position,
      notes: row.notes,
      recordedByName: row.recordedByName,
      recordedAt: row.recordedAt ?? DateTime.now(),
      updatedAt: row.updatedAt,
      version: row.version,
    );
  }

  Future<void> _cacheFromServer(Map<String, dynamic> data) async {
    final id = (data['vitalId'] ?? data['id'])?.toString();
    if (id == null) return;
    await _db.upsertVitalFromServer(LocalVitalsCompanion.insert(
      id: id,
      patientId: data['patientId']?.toString() ?? data['patient_id']?.toString() ?? '',
      version: Value(data['version'] as int? ?? 1),
      hasPendingChanges: const Value(false),
    ));
  }

  Map<String, dynamic> _unwrap(dynamic responseData) {
    if (responseData is Map<String, dynamic> && responseData['data'] != null) {
      return responseData['data'] as Map<String, dynamic>;
    }
    return responseData as Map<String, dynamic>;
  }
}
