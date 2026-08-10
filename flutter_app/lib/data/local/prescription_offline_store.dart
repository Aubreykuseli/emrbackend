import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// ============================================================================
/// PrescriptionOfflineStore
/// ============================================================================
/// A deliberately lighter offline layer than the rest of this app's Drift +
/// EntitySyncAdapter machinery (see data/sync/sync_service.dart and the
/// LocalXxx tables in data/local/app_database.dart).
///
/// WHY THIS EXISTS INSTEAD OF A LocalPrescriptions DRIFT TABLE:
/// The "real" pattern used by lab orders, vitals, admissions, etc. needs a
/// generated Drift table (app_database.g.dart), which requires running
/// `dart run build_runner build` against the actual Flutter project. That
/// tool isn't runnable in the environment this was built in — there's no
/// Flutter/Dart SDK available, and the uploaded project doesn't even
/// include a pubspec.yaml. Hand-editing 21,000 lines of generated Drift
/// code without being able to compile or test it is a good way to quietly
/// break every other table in the app, not just this one, so that wasn't
/// attempted.
///
/// WHAT THIS DOES INSTEAD:
/// Uses SharedPreferences directly (already a real dependency — see
/// sync_service_provider.dart's own last-sync-time storage for the same
/// pattern) to keep two durable, JSON-encoded blobs:
///   1. A "last known good" cache of the most recent successful server
///      response, so the list screen still shows real data while offline.
///   2. An outbox of prescriptions created while offline, so they (a) show
///      up in the list immediately with a "pending sync" badge and (b) get
///      pushed to the server automatically once connectivity returns.
///
/// WHAT THIS DOESN'T DO (compared to the Drift-backed entities):
///   - Not reactive — the screen re-reads the cache on each search() call
///     rather than getting a live Stream from a local database.
///   - No conflict/version reconciliation — if the same prescription was
///     also edited elsewhere, last write wins on next successful sync.
///   - No offline edit/dispense/cancel — only *creating* a new prescription
///     works offline. Dispensing/cancelling always needs connectivity,
///     since a pharmacist physically handing over medication should be
///     acting on the real, current server state, not a stale local copy.
///
/// A future pass with an actual Flutter toolchain can replace this with a
/// real LocalPrescriptions table + PrescriptionSyncAdapter (the backend is
/// already ready for it — see GET /api/prescriptions/changes and the
/// 2026080204_prescriptions_offline_sync migration) without changing this
/// class's public shape much, so the rest of the app wouldn't need to change.
class PendingPrescription {
  final String localId;
  final Map<String, dynamic> payload;
  final DateTime queuedAt;
  final String? lastError;

  PendingPrescription({
    required this.localId,
    required this.payload,
    required this.queuedAt,
    this.lastError,
  });

  Map<String, dynamic> toJson() => {
        'localId': localId,
        'payload': payload,
        'queuedAt': queuedAt.toIso8601String(),
        'lastError': lastError,
      };

  factory PendingPrescription.fromJson(Map<String, dynamic> json) {
    return PendingPrescription(
      localId: json['localId'] as String,
      payload: Map<String, dynamic>.from(json['payload'] as Map),
      queuedAt: DateTime.tryParse(json['queuedAt']?.toString() ?? '') ?? DateTime.now(),
      lastError: json['lastError'] as String?,
    );
  }

  PendingPrescription copyWith({String? lastError}) => PendingPrescription(
        localId: localId,
        payload: payload,
        queuedAt: queuedAt,
        lastError: lastError ?? this.lastError,
      );
}

class PrescriptionOfflineStore {
  static const _cacheKey = 'prescriptions_offline_cache_v1';
  static const _outboxKey = 'prescriptions_offline_outbox_v1';

  Future<void> cacheList(List<Map<String, dynamic>> rows) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cacheKey, jsonEncode(rows));
  }

  Future<List<Map<String, dynamic>>> getCachedList() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_cacheKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<PendingPrescription>> getPending() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_outboxKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => PendingPrescription.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _savePending(List<PendingPrescription> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_outboxKey, jsonEncode(items.map((e) => e.toJson()).toList()));
  }

  /// Queues a create-prescription payload for later push. Returns the
  /// generated local id (used as a temporary prescriptionId in the UI
  /// until it's synced and gets a real server id).
  Future<String> enqueue(Map<String, dynamic> payload) async {
    final localId = 'local-${DateTime.now().microsecondsSinceEpoch}';
    final pending = await getPending();
    pending.add(PendingPrescription(localId: localId, payload: payload, queuedAt: DateTime.now()));
    await _savePending(pending);
    return localId;
  }

  Future<void> remove(String localId) async {
    final pending = await getPending();
    pending.removeWhere((e) => e.localId == localId);
    await _savePending(pending);
  }

  Future<void> markError(String localId, String error) async {
    final pending = await getPending();
    final updated = pending
        .map((e) => e.localId == localId ? e.copyWith(lastError: error) : e)
        .toList();
    await _savePending(updated);
  }
}
