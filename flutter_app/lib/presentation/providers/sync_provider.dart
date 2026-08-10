// lib/presentation/providers/sync_provider.dart
//
// Wires SyncService into the app. This is the piece that was missing
// before: SyncService, PatientSyncAdapter, QueueEntrySyncAdapter,
// AppointmentSyncAdapter and AdmissionSyncAdapter all existed in
// data/sync/sync_service.dart, but nothing ever constructed a SyncService
// or called .start() on it — so the local Drift database (which every
// screen reads from, see app_database.dart) never got populated from the
// server. Patients/queue/appointments/admissions all appeared empty even
// with a working internet connection because nothing was pulling data
// into the local cache.
//
// Lifecycle: `syncServiceProvider` builds (but does not start) the
// service. `main.dart`'s top-level auth listener calls `.start()` the
// moment the user becomes authenticated (covers login, MFA verify, and
// splash-screen session restore in one place) and `.stop()` on logout, so
// screens never need to think about sync directly.

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mustteach_emr/data/sync/sync_service.dart';
import 'package:mustteach_emr/presentation/providers/auth_provider.dart';
import 'package:mustteach_emr/presentation/providers/database_provider.dart';

/// Emits `true`/`false` (online/offline) whenever connectivity changes,
/// with an initial check so the very first `.listen()` callback in
/// SyncService.start() doesn't have to wait for a transition to fire.
final connectivityStreamProvider = StreamProvider<bool>((ref) async* {
  final connectivity = Connectivity();

  bool isOnline(List<ConnectivityResult> results) =>
      results.isNotEmpty && !results.contains(ConnectivityResult.none);

  yield isOnline(await connectivity.checkConnectivity());
  yield* connectivity.onConnectivityChanged.map(isOnline);
});

const String _lastSyncKeyPrefix = 'last_sync_time_';

Future<String?> _getLastSyncTime(String entityType) async {
  final prefs = await SharedPreferences.getInstance();
  final value = prefs.getString('$_lastSyncKeyPrefix$entityType');
  return (value == null || value.isEmpty) ? null : value;
}

Future<void> _setLastSyncTime(String entityType, String iso8601) async {
  final prefs = await SharedPreferences.getInstance();
  if (iso8601.isEmpty) {
    await prefs.remove('$_lastSyncKeyPrefix$entityType');
  } else {
    await prefs.setString('$_lastSyncKeyPrefix$entityType', iso8601);
  }
}

/// The single SyncService instance for the app's lifetime. Kept alive for
/// as long as the ProviderScope lives (not autoDispose) — logging out
/// should call `.stop()` on it (see main.dart), not tear it down, so
/// logging back in can resume with `.start()` without losing the
/// connectivity/timer wiring.
final syncServiceProvider = Provider<SyncService>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final apiClient = ref.watch(apiClientProvider);

  final service = SyncService(
    db: db,
    adapters: [
      PatientSyncAdapter(apiClient, db),
      QueueEntrySyncAdapter(apiClient, db),
      AppointmentSyncAdapter(apiClient, db),
      AdmissionSyncAdapter(apiClient, db),
    ],
    connectivityStream: ref.watch(connectivityStreamProvider.stream),
    getLastSyncTime: _getLastSyncTime,
    setLastSyncTime: _setLastSyncTime,
  );

  ref.onDispose(service.dispose);
  return service;
});

/// UI-facing status stream — e.g. for a small "Offline / Syncing / Synced
/// / Sync issue" chip in the app bar or drawer.
final syncStatusProvider = StreamProvider<SyncStatus>((ref) {
  final service = ref.watch(syncServiceProvider);
  return service.statusStream;
});
