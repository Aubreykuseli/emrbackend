// lib/presentation/providers/sync_service_provider.dart
//
// Wires SyncService up for real: constructs it with all four Phase-1
// entity adapters, a connectivity_plus-backed online/offline stream, and
// per-entity last-sync-time persistence via SharedPreferences directly
// (there's no existing localStorageProvider in this codebase to reuse —
// LocalStorage's own setLastSyncTime/getLastSyncTime aren't per-entity,
// so this uses the generic key/value pair instead, namespaced per entity).
//
// This is the piece that was missing before: SyncService existed as a
// class but nothing ever called `.start()` on it, so the app never
// actually synced or reported status — see SyncBootstrap in
// sync_status_chip.dart for where `.start()` gets called.

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mustteach_emr/data/sync/sync_service.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/providers/database_provider.dart';

String _lastSyncKey(String entityType) => 'sync_last_pull:$entityType';

final syncServiceProvider = Provider<SyncService>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  final db = ref.watch(appDatabaseProvider);

  final connectivityStream = Connectivity().onConnectivityChanged.map(
        (results) => !results.contains(ConnectivityResult.none),
      );

  final service = SyncService(
    db: db,
    adapters: [
      PatientSyncAdapter(apiClient, db),
      QueueEntrySyncAdapter(apiClient, db),
      AppointmentSyncAdapter(apiClient, db),
      AdmissionSyncAdapter(apiClient, db),
      EncounterSyncAdapter(apiClient, db),
      VitalsSyncAdapter(apiClient, db),
      LabOrderSyncAdapter(apiClient, db),
      EmergencySyncAdapter(apiClient, db),
      IcuAdmissionSyncAdapter(apiClient, db),
      IcuObservationSyncAdapter(apiClient, db),
      InfusionSyncAdapter(apiClient, db),
    ],
    connectivityStream: connectivityStream,
    getLastSyncTime: (entityType) async {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_lastSyncKey(entityType));
    },
    setLastSyncTime: (entityType, iso8601) async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_lastSyncKey(entityType), iso8601);
    },
  );

  // SyncBootstrap (see sync_status_chip.dart) starts this service
  // unconditionally at app launch, before the splash screen has resolved
  // whether anyone's even logged in — so that first runOnce() call just
  // 401s and does nothing useful. Nothing else was re-triggering a pull
  // once login actually completed, which is why patients/appointments/
  // admissions/queue could all stay empty well after a successful sign-in:
  // the next real chance to sync was an actual connectivity transition or
  // the 5-minute periodic timer. Watch for the logged-out -> logged-in
  // transition here and kick an immediate cold pull right when it happens.
  String? previousUserId = ref.read(authProvider).user?.id;
  ref.listen(authProvider, (previous, next) {
    final newUserId = next.user?.id;
    if (previousUserId == null && newUserId != null) {
      service.runOnce(isColdPull: true);
    }
    previousUserId = newUserId;
  });

  ref.onDispose(service.dispose);
  return service;
});

/// Live count of pending_mutations rows in 'pending' state, across every
/// entity type — drives the "Offline — N pending" chip state.
final pendingMutationCountProvider = StreamProvider<int>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return db.watchPendingCount();
});

/// Live count of pending_mutations rows in 'conflict' or 'failed' state —
/// drives the "Sync issue — N" chip state, which needs a human decision.
final syncIssueCountProvider = StreamProvider<int>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return db.watchConflictAndFailedCount();
});

/// Live sync phase (idle/syncing/coldPull) from SyncService itself —
/// drives the "Syncing…" chip state, which the DB-count streams above
/// can't express on their own (a sync with zero pending mutations left
/// still needs a moment to show "Syncing…" while the pull phase runs).
final syncPhaseProvider = StreamProvider<SyncPhase>((ref) {
  final service = ref.watch(syncServiceProvider);
  return service.statusStream.map((s) => s.phase);
});
