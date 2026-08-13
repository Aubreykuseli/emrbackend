// lib/presentation/providers/connectivity_provider.dart
//
// Simple online/offline stream for UI use (the sync status chip). Kept
// separate from SyncService's own internal connectivity listener — that
// one drives *when to sync*, this one drives *what the chip says* — so a
// widget can show "Offline" instantly without needing a SyncService
// instance in scope.

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final isOnlineProvider = StreamProvider<bool>((ref) async* {
  final connectivity = Connectivity();
  final initial = await connectivity.checkConnectivity();
  yield !initial.contains(ConnectivityResult.none);
  yield* connectivity.onConnectivityChanged.map(
    (results) => !results.contains(ConnectivityResult.none),
  );
});
