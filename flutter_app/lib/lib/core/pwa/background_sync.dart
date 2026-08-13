// lib/core/pwa/background_sync.dart
//
// Phase 4 — web-only glue between the browser's storage/Background Sync
// APIs and the app's SyncService. Everything here is a no-op on
// mobile/desktop (guarded by kIsWeb) so this file is safe to import and
// call unconditionally from shared app-init code.
//
// Requires `package:web` + `dart:js_interop` (bundled with the Flutter
// SDK's web support — no new pubspec dependency needed for this file
// specifically, unlike the Drift/sync pieces in PHASE2_FLUTTER_SETUP_AND_STATUS.md).
//
// UNVERIFIED, same caveat as the rest of Phase 2/4: no pubspec.yaml in the
// uploaded project to build and check this against.

import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb;

// Conditional import so this compiles on non-web targets even though the
// web-only implementation below uses dart:js_interop / package:web.
import 'background_sync_web.dart' if (dart.library.io) 'background_sync_stub.dart' as impl;

class BackgroundSync {
  /// Call once, right after a successful login. Requests persistent
  /// storage so the browser doesn't evict IndexedDB/OPFS data under disk
  /// pressure — see spec's "Storage persistence" requirement. Silently
  /// does nothing on mobile/desktop.
  static Future<void> requestPersistentStorage() async {
    if (!kIsWeb) return;
    await impl.requestPersistentStorage();
  }

  /// Registers a one-shot Background Sync request. Call this whenever a
  /// mutation is queued while offline (from PatientRepositoryImpl etc.)
  /// — it's a hint to the browser "wake a tab when you're back online",
  /// not a guarantee, and is a no-op (throws caught internally) on
  /// browsers without Background Sync support (Safari/iOS — see
  /// custom_sw.js's doc comment). SyncService's own connectivity listener
  /// and periodic timer remain the source of truth either way; this is
  /// purely an optimization for the case where the app/tab isn't in the
  /// foreground when connectivity returns.
  static Future<void> registerSyncRequest() async {
    if (!kIsWeb) return;
    await impl.registerSyncRequest();
  }

  /// Listens for the 'mustteach-background-sync' postMessage sent by
  /// custom_sw.js's 'sync'/'periodicsync' handlers, and invokes [onWake]
  /// (wire this to `SyncService.runOnce()`). Returns a subscription the
  /// caller should cancel on dispose.
  static StreamSubscription<void>? listenForWake(void Function() onWake) {
    if (!kIsWeb) return null;
    return impl.listenForWake(onWake);
  }
}
