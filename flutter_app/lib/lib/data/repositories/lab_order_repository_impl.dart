// lib/data/repositories/lab_order_repository_impl.dart
//
// Orders are offline-first, same recipe as encounter_repository_impl.dart.
// Status transitions, results entry, and result verification are
// online-only — see migrations/2026080203_lab_orders_offline_sync.sql's
// scope note for why.

import 'dart:convert';
import 'package:uuid/uuid.dart';
import 'package:mustteach_emr/config/app_config.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/data/local/app_database.dart';
import 'package:mustteach_emr/data/models/lab_order_model.dart';
import 'package:mustteach_emr/data/repositories/lab_order_repository.dart';

const _uuid = Uuid();

class LabOrderRepositoryImpl implements LabOrderRepository {
  final ApiClient _apiClient;
  final AppDatabase _db;
  final String? Function() _currentUserId;

  LabOrderRepositoryImpl({
    required ApiClient apiClient,
    required AppDatabase db,
    required String? Function() currentUserId,
  })  : _apiClient = apiClient,
        _db = db,
        _currentUserId = currentUserId;

  @override
  Future<LabOrderSearchResult> searchLabOrders({
    String? search,
    int page = 1,
    int limit = 20,
    String orderBy = 'created_at',
    String orderDir = 'desc',
    String? patientId,
    String? status,
    String? priority,
  }) async {
    var rows = await _db.watchLabOrders(patientId: patientId, status: status).first;

    if (priority != null && priority.isNotEmpty) {
      rows = rows.where((r) => r.priority == priority).toList();
    }
    if (search != null && search.trim().length >= 2) {
      final term = search.trim().toLowerCase();
      rows = rows.where((r) {
        final name = '${r.patientFirstName ?? ''} ${r.patientLastName ?? ''}'.toLowerCase();
        final test = (r.testName ?? '').toLowerCase();
        final hosp = (r.patientHospitalNo ?? '').toLowerCase();
        return name.contains(term) || test.contains(term) || hosp.contains(term);
      }).toList();
    }

    final ascending = orderDir == 'asc';
    int cmp(LocalLabOrder a, LocalLabOrder b) {
      int result;
      switch (orderBy) {
        case 'priority':
          result = a.priority.compareTo(b.priority);
          break;
        case 'status':
          result = a.status.compareTo(b.status);
          break;
        case 'test_name':
          result = (a.testName ?? '').compareTo(b.testName ?? '');
          break;
        case 'patient_name':
          final an = '${a.patientFirstName ?? ''} ${a.patientLastName ?? ''}';
          final bn = '${b.patientFirstName ?? ''} ${b.patientLastName ?? ''}';
          result = an.compareTo(bn);
          break;
        default:
          final ac = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          final bc = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          result = ac.compareTo(bc);
      }
      return ascending ? result : -result;
    }

    rows.sort(cmp);

    final start = ((page - 1) * limit).clamp(0, rows.length);
    final end = (start + limit).clamp(0, rows.length);
    return LabOrderSearchResult(
      orders: rows.sublist(start, end).map(_fromLocal).toList(),
      currentPage: page,
      totalPages: (rows.length / limit).ceil().clamp(1, 1 << 30),
      total: rows.length,
      limit: limit,
    );
  }

  @override
  Future<LabResultSearchResult> searchLabResults({
    String? search,
    int page = 1,
    int limit = 20,
    String orderBy = 'created_at',
    String orderDir = 'desc',
    String? patientId,
    String? orderId,
    String? resultStatus,
    bool? isAbnormal,
    bool? isCritical,
  }) async {
    final response = await _apiClient.get(Endpoints.labResults, queryParameters: {
      if (search != null && search.trim().length >= 2) 'search': search.trim(),
      'page': page,
      'limit': limit,
      'orderBy': orderBy,
      'orderDir': orderDir,
      if (patientId != null && patientId.isNotEmpty) 'patientId': patientId,
      if (orderId != null && orderId.isNotEmpty) 'orderId': orderId,
      if (resultStatus != null && resultStatus.isNotEmpty) 'resultStatus': resultStatus,
      if (isAbnormal != null) 'isAbnormal': isAbnormal,
      if (isCritical != null) 'isCritical': isCritical,
    });
    final raw = response.data is Map ? Map<String, dynamic>.from(response.data as Map) : <String, dynamic>{};
    return LabResultSearchResult.fromJson(raw);
  }

  @override
  Future<LabOrderModel> getLabOrderById(String orderId) async {
    final local = await _db.getLabOrderById(orderId);
    if (local != null) return _fromLocal(local);

    final response = await _apiClient.get('${Endpoints.labOrders}/$orderId');
    final data = _unwrap(response.data);
    final model = LabOrderModel.fromJson(data);
    await _cacheFromServer(data);
    return model;
  }

  @override
  Future<LabOrderModel> createLabOrder({
    required String patientId,
    String? encounterId,
    String? panelId,
    required String testName,
    String? clinicalIndication,
    String priority = 'routine',
    String? sampleType,
    String? patientDisplayName,
    String? patientHospitalNo,
  }) async {
    final localId = _uuid.v4();
    final mutationId = _uuid.v4();
    final now = DateTime.now();

    final payload = <String, dynamic>{
      'patientId': patientId,
      if (encounterId != null && encounterId.isNotEmpty) 'encounterId': encounterId,
      if (panelId != null && panelId.isNotEmpty) 'panelId': panelId,
      'testName': testName,
      if (clinicalIndication != null && clinicalIndication.isNotEmpty) 'clinicalIndication': clinicalIndication,
      'priority': priority,
      if (sampleType != null && sampleType.isNotEmpty) 'sampleType': sampleType,
    };

    final nameParts = (patientDisplayName ?? '').trim().split(RegExp(r'\s+'));
    final patientFirstName = nameParts.isNotEmpty && nameParts.first.isNotEmpty ? nameParts.first : null;
    final patientLastName = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : null;

    await _db.transaction(() async {
      await _db.into(_db.localLabOrders).insert(LocalLabOrdersCompanion.insert(
            id: localId,
            localOnlyId: Value(localId),
            patientId: patientId,
            encounterId: Value(encounterId),
            panelId: Value(panelId),
            testName: Value(testName),
            clinicalIndication: Value(clinicalIndication),
            priority: Value(priority),
            sampleType: Value(sampleType),
            status: const Value('ordered'),
            createdAt: Value(now),
            updatedAt: Value(now),
            version: const Value(0),
            hasPendingChanges: const Value(true),
            patientFirstName: Value(patientFirstName),
            patientLastName: Value(patientLastName),
            patientHospitalNo: Value(patientHospitalNo),
          ));

      await _db.into(_db.pendingMutations).insert(PendingMutationsCompanion.insert(
            id: mutationId,
            entityType: 'lab_order',
            entityId: localId,
            operation: 'create',
            payloadJson: jsonEncode(payload),
            createdAt: now,
            createdBy: Value(_currentUserId()),
          ));
    });

    return LabOrderModel(
      orderId: localId,
      patientId: patientId,
      patientName: patientDisplayName,
      hospitalNo: patientHospitalNo,
      encounterId: encounterId,
      panelId: panelId,
      testName: testName,
      clinicalIndication: clinicalIndication,
      priority: priority,
      sampleType: sampleType,
      status: 'ordered',
      createdAt: now,
      updatedAt: now,
      version: 0,
    );
  }

  @override
  Future<LabOrderModel> updateLabOrderStatus(String orderId, String status) async {
    final response = await _apiClient.put('${Endpoints.labOrders}/$orderId', data: {'status': status});
    final data = _unwrap(response.data);
    await _cacheFromServer(data);
    final refreshed = await _db.getLabOrderById(orderId);
    return refreshed != null ? _fromLocal(refreshed) : LabOrderModel.fromJson(data);
  }

  @override
  Future<List<LabResultModel>> getOrderResults(String orderId) async {
    final response = await _apiClient.get('${Endpoints.labResults}/order/$orderId');
    final list = (response.data is Map && response.data['data'] != null)
        ? response.data['data'] as List<dynamic>
        : response.data as List<dynamic>;
    return list.map((e) => LabResultModel.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  @override
  Future<LabResultModel> createLabResult({
    required String orderId,
    required String patientId,
    required String testName,
    String? resultValue,
    double? resultNumeric,
    String? unit,
    String? referenceRange,
    String? interpretation,
    bool isAbnormal = false,
    bool isCritical = false,
  }) async {
    final response = await _apiClient.post(Endpoints.labResults, data: {
      'orderId': orderId,
      'patientId': patientId,
      'testName': testName,
      if (resultValue != null && resultValue.isNotEmpty) 'resultValue': resultValue,
      if (resultNumeric != null) 'resultNumeric': resultNumeric,
      if (unit != null && unit.isNotEmpty) 'unit': unit,
      if (referenceRange != null && referenceRange.isNotEmpty) 'referenceRange': referenceRange,
      if (interpretation != null && interpretation.isNotEmpty) 'interpretation': interpretation,
      'isAbnormal': isAbnormal,
      'isCritical': isCritical,
    });
    final data = _unwrap(response.data);
    return LabResultModel.fromJson(data);
  }

  @override
  Future<void> verifyLabResult(String resultId) async {
    await _apiClient.post('${Endpoints.labResults}/$resultId/verify');
  }

  LabOrderModel _fromLocal(LocalLabOrder row) {
    final fullName = '${row.patientFirstName ?? ''} ${row.patientLastName ?? ''}'.trim();
    return LabOrderModel(
      orderId: row.id,
      patientId: row.patientId,
      patientName: fullName.isNotEmpty ? fullName : null,
      hospitalNo: row.patientHospitalNo,
      encounterId: row.encounterId,
      panelId: row.panelId,
      testName: row.testName,
      clinicalIndication: row.clinicalIndication,
      priority: row.priority,
      sampleType: row.sampleType,
      status: row.status,
      specimenCollectedAt: row.specimenCollectedAt,
      specimenReceivedAt: row.specimenReceivedAt,
      orderedByName: row.orderedByName,
      createdAt: row.createdAt ?? DateTime.now(),
      updatedAt: row.updatedAt,
      version: row.version,
    );
  }

  Future<void> _cacheFromServer(Map<String, dynamic> data) async {
    final id = (data['orderId'] ?? data['id'])?.toString();
    if (id == null) return;
    await _db.upsertLabOrderFromServer(LocalLabOrdersCompanion.insert(
      id: id,
      patientId: data['patientId']?.toString() ?? data['patient_id']?.toString() ?? '',
      status: Value(data['status'] as String? ?? 'ordered'),
      version: Value(data['version'] as int? ?? 1),
      hasPendingChanges: const Value(false),
    ));
  }

  Map<String, dynamic> _unwrap(dynamic responseData) {
    if (responseData is Map<String, dynamic> && responseData['data'] != null) {
      return Map<String, dynamic>.from(responseData['data'] as Map);
    }
    return Map<String, dynamic>.from(responseData as Map);
  }
}
