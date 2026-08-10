// lib/core/pwa/background_sync_stub.dart
//
// Non-web implementation: mobile/desktop have no Background Sync API or
// storage-eviction concern (native SQLite file, not browser-evictable
// IndexedDB), so every call here is a documented no-op. Selected via the
// conditional import in background_sync.dart on any platform where
// dart.library.io is available (i.e. everywhere except web).

import 'dart:async';

Future<void> requestPersistentStorage() async {}

Future<void> registerSyncRequest() async {}

StreamSubscription<void>? listenForWake(void Function() onWake) => null;
