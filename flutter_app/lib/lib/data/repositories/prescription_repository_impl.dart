import 'package:mustteach_emr/config/app_config.dart';
import 'package:mustteach_emr/core/network/api_client.dart';
import 'package:mustteach_emr/core/network/exceptions.dart';
import 'package:mustteach_emr/data/local/prescription_offline_store.dart';
import 'package:mustteach_emr/data/models/prescription_model.dart';
import 'package:mustteach_emr/data/repositories/prescription_repository.dart';

class PrescriptionRepositoryImpl implements PrescriptionRepository {
  final ApiClient _apiClient;
  final PrescriptionOfflineStore _offlineStore;

  PrescriptionRepositoryImpl({
    required ApiClient apiClient,
    PrescriptionOfflineStore? offlineStore,
  })  : _apiClient = apiClient,
        _offlineStore = offlineStore ?? PrescriptionOfflineStore();

  bool _isConnectivityFailure(Object e) => e is ConnectivityException || e is TimeoutException;

  Map<String, dynamic> _unwrap(dynamic responseData) {
    if (responseData is Map<String, dynamic> && responseData['data'] != null) {
      return Map<String, dynamic>.from(responseData['data'] as Map);
    }
    return Map<String, dynamic>.from(responseData as Map);
  }

  @override
  Future<PrescriptionSearchResult> searchPrescriptions({
    String? search,
    int page = 1,
    int limit = 20,
    String orderBy = 'created_at',
    String orderDir = 'desc',
    String? patientId,
    String? status,
  }) async {
    try {
      final response = await _apiClient.get(Endpoints.prescriptions, queryParameters: {
        if (search != null && search.trim().length >= 2) 'search': search.trim(),
        'page': page,
        'limit': limit,
        'orderBy': orderBy,
        'orderDir': orderDir,
        if (patientId != null && patientId.isNotEmpty) 'patientId': patientId,
        if (status != null && status.isNotEmpty) 'status': status,
      });
      final raw = response.data is Map ? Map<String, dynamic>.from(response.data as Map) : <String, dynamic>{};
      final result = PrescriptionSearchResult.fromJson(raw);

      // Opportunistic cache write — this is what getCachedList() serves
      // from next time the API call fails outright (see catch below).
      // Deliberately not awaited: caching shouldn't block the UI from
      // getting its result, and a failure here just means a slightly
      // staler offline fallback later, not a broken request now.
      final rows = (raw['data'] as List<dynamic>? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      // ignore: discarded_futures
      _offlineStore.cacheList(rows);

      return _mergeInPending(result, page: page, limit: limit, status: status, search: search);
    } catch (e) {
      if (!_isConnectivityFailure(e)) rethrow;
      // FIX / ADDED (offline support build-out): genuinely offline —
      // serve the last known-good cache instead of a blank/error screen.
      return _offlineOnlySearch(page: page, limit: limit, status: status, search: search);
    }
  }

  /// Merges any not-yet-synced local prescriptions into an otherwise
  /// server-sourced result, so a pharmacist/clinician can see their own
  /// queued items immediately even while online (e.g. right after
  /// creating one that queued because a request briefly failed).
  Future<PrescriptionSearchResult> _mergeInPending(
    PrescriptionSearchResult serverResult, {
    required int page,
    required int limit,
    String? status,
    String? search,
  }) async {
    if (page != 1) return serverResult; // pending items only ever shown on page 1
    final pendingRows = await _pendingAsModels();
    final filtered = _filterPending(pendingRows, status: status, search: search);
    if (filtered.isEmpty) return serverResult;
    return PrescriptionSearchResult(
      prescriptions: [...filtered, ...serverResult.prescriptions],
      currentPage: serverResult.currentPage,
      totalPages: serverResult.totalPages,
      total: serverResult.total + filtered.length,
      limit: serverResult.limit,
    );
  }

  Future<PrescriptionSearchResult> _offlineOnlySearch({
    required int page,
    required int limit,
    String? status,
    String? search,
  }) async {
    final cachedRows = await _offlineStore.getCachedList();
    var cached = cachedRows.map((r) => PrescriptionModel.fromJson(r)).toList();
    cached = _filterPending(cached, status: status, search: search);

    final pending = page == 1
        ? _filterPending(await _pendingAsModels(), status: status, search: search)
        : <PrescriptionModel>[];

    final combined = [...pending, ...cached];
    final start = (page - 1) * limit;
    final rawEnd = start + limit;
    final end = rawEnd > combined.length ? combined.length : rawEnd;
    final pageItems = start >= combined.length ? <PrescriptionModel>[] : combined.sublist(start, end);
    final computedTotalPages = (combined.length / limit).ceil();

    return PrescriptionSearchResult(
      prescriptions: pageItems,
      currentPage: page,
      totalPages: computedTotalPages < 1 ? 1 : computedTotalPages,
      total: combined.length,
      limit: limit,
    );
  }

  List<PrescriptionModel> _filterPending(
    List<PrescriptionModel> items, {
    String? status,
    String? search,
  }) {
    var out = items;
    if (status != null && status.isNotEmpty) {
      out = out.where((p) => p.status == status).toList();
    }
    if (search != null && search.trim().length >= 2) {
      final q = search.trim().toLowerCase();
      out = out
          .where((p) =>
              p.drugName.toLowerCase().contains(q) ||
              (p.patientName?.toLowerCase().contains(q) ?? false))
          .toList();
    }
    return out;
  }

  Future<List<PrescriptionModel>> _pendingAsModels() async {
    final pending = await _offlineStore.getPending();
    return pending
        .map((p) => PrescriptionModel.fromPendingPayload(
              p.localId,
              p.payload,
              patientName: p.payload['patientDisplayName']?.toString(),
              queuedAt: p.queuedAt,
            ))
        .toList();
  }

  @override
  Future<PrescriptionModel> getPrescription(String prescriptionId) async {
    final response = await _apiClient.get('${Endpoints.prescriptions}/$prescriptionId');
    final data = _unwrap(response.data);
    return PrescriptionModel.fromJson(data);
  }

  @override
  Future<PrescriptionSearchResult> getPatientPrescriptions(
    String patientId, {
    int page = 1,
    int limit = 20,
  }) async {
    final response = await _apiClient.get(
      '${Endpoints.prescriptions}/patient/$patientId',
      queryParameters: {'page': page, 'limit': limit},
    );
    final raw = response.data is Map ? Map<String, dynamic>.from(response.data as Map) : <String, dynamic>{};
    return PrescriptionSearchResult.fromJson(raw);
  }

  @override
  Future<PrescriptionModel> createPrescription({
    required String patientId,
    String? encounterId,
    String? drugId,
    required String drugName,
    String? formulation,
    String? strength,
    required String dose,
    required String route,
    required String frequency,
    String? duration,
    String? indication,
    String? specialInstructions,
    int? quantity,
    int? refillsAllowed,
    String? patientDisplayName,
  }) async {
    final payload = {
      'patientId': patientId,
      if (encounterId != null && encounterId.isNotEmpty) 'encounterId': encounterId,
      if (drugId != null && drugId.isNotEmpty) 'drugId': drugId,
      'drugName': drugName,
      if (formulation != null && formulation.isNotEmpty) 'formulation': formulation,
      if (strength != null && strength.isNotEmpty) 'strength': strength,
      'dose': dose,
      'route': route,
      'frequency': frequency,
      if (duration != null && duration.isNotEmpty) 'duration': duration,
      if (indication != null && indication.isNotEmpty) 'indication': indication,
      if (specialInstructions != null && specialInstructions.isNotEmpty)
        'specialInstructions': specialInstructions,
      if (quantity != null) 'quantity': quantity,
      if (refillsAllowed != null) 'refillsAllowed': refillsAllowed,
    };

    try {
      final response = await _apiClient.post(Endpoints.prescriptions, data: payload);
      // createPrescription's response `data` is a flat summary object
      // (prescriptionId/patientId/drugName/dose/frequency/status/createdAt),
      // not the full row — PrescriptionModel.fromJson tolerates the missing
      // fields (route/formulation/etc. just come back null), and the
      // caller always refreshes the list after creating anyway.
      final data = _unwrap(response.data);
      return PrescriptionModel.fromJson(data);
    } catch (e) {
      if (!_isConnectivityFailure(e)) rethrow;
      // FIX / ADDED (offline support build-out): genuinely offline —
      // queue it instead of failing the whole action. patientDisplayName
      // rides along in the queued payload purely for the optimistic row
      // (see PrescriptionModel.fromPendingPayload); it's stripped out
      // before the payload is ever actually POSTed in flushPending().
      final queuedAt = DateTime.now();
      final queuedPayload = {
        ...payload,
        if (patientDisplayName != null) 'patientDisplayName': patientDisplayName,
      };
      final localId = await _offlineStore.enqueue(queuedPayload);
      return PrescriptionModel.fromPendingPayload(
        localId,
        queuedPayload,
        patientName: patientDisplayName,
        queuedAt: queuedAt,
      );
    }
  }

  @override
  Future<int> pendingSyncCount() async {
    final pending = await _offlineStore.getPending();
    return pending.length;
  }

  @override
  Future<void> flushPending() async {
    final pending = await _offlineStore.getPending();
    for (final item in pending) {
      final payload = Map<String, dynamic>.from(item.payload)..remove('patientDisplayName');
      try {
        await _apiClient.post(Endpoints.prescriptions, data: payload);
        await _offlineStore.remove(item.localId);
      } catch (e) {
        if (_isConnectivityFailure(e)) {
          // Still offline — leave it queued, try again on the next flush.
          return;
        }
        // The server actively rejected it (e.g. validation) — leave it
        // queued but record why, so the UI can surface it rather than
        // retrying forever silently.
        await _offlineStore.markError(item.localId, e.toString());
      }
    }
  }

  @override
  Future<PrescriptionModel> updatePrescription(
    String prescriptionId, {
    String? dose,
    String? frequency,
    String? duration,
    String? specialInstructions,
  }) async {
    final response = await _apiClient.put('${Endpoints.prescriptions}/$prescriptionId', data: {
      if (dose != null && dose.isNotEmpty) 'dose': dose,
      if (frequency != null && frequency.isNotEmpty) 'frequency': frequency,
      if (duration != null && duration.isNotEmpty) 'duration': duration,
      if (specialInstructions != null && specialInstructions.isNotEmpty)
        'specialInstructions': specialInstructions,
    });
    final data = _unwrap(response.data);
    return PrescriptionModel.fromJson(data);
  }

  @override
  Future<DispenseResult> dispensePrescription(
    String prescriptionId, {
    required int quantityDispensed,
    String? batchNo,
    String? expiryDate,
    bool? counsellingGiven,
  }) async {
    final response = await _apiClient.post('${Endpoints.prescriptions}/$prescriptionId/dispense', data: {
      'quantityDispensed': quantityDispensed,
      if (batchNo != null && batchNo.isNotEmpty) 'batchNo': batchNo,
      if (expiryDate != null && expiryDate.isNotEmpty) 'expiryDate': expiryDate,
      if (counsellingGiven != null) 'counsellingGiven': counsellingGiven,
    });
    final data = _unwrap(response.data);
    return DispenseResult.fromJson(data);
  }

  @override
  Future<void> cancelPrescription(String prescriptionId, {String? reason}) async {
    await _apiClient.post('${Endpoints.prescriptions}/$prescriptionId/cancel', data: {
      if (reason != null && reason.isNotEmpty) 'reason': reason,
    });
  }
}
