// lib/core/pwa/background_sync_web.dart
//
// Web implementation using package:web + dart:js_interop (Flutter's
// modern web JS interop, replacing the deprecated dart:html/dart:js).
// Feature-detected throughout since Safari lacks navigator.serviceWorker's
// `.sync`/`.periodicSync` entirely — calling those getters on Safari
// either returns undefined or throws depending on the API, so every call
// here is wrapped defensively rather than assumed to succeed.
//
// UNVERIFIED — see background_sync.dart's top-level caveat. In
// particular, the exact `package:web` binding shape for
// ServiceWorkerRegistration.sync (Background Sync) varies by package:web
// version since it's a non-standard/Chromium-only extension not always
// present in the generated bindings; if `registration.sync` doesn't
// resolve at compile time in your `package:web` version, drop to the
// `dart:js_interop_unsafe` dynamic-property-access fallback shown
// commented out below.

import 'dart:async';
import 'dart:js_interop';
import 'package:web/web.dart' as web;

Future<void> requestPersistentStorage() async {
  try {
    final storage = web.window.navigator.storage;
    await storage.persist().toDart;
  } catch (_) {
    // navigator.storage.persist() unsupported or denied — non-fatal.
    // The app still works, just without the eviction-resistance
    // guarantee; this matches the spec's framing of persistence as a
    // request, not something to gate app usage on.
  }
}

Future<void> registerSyncRequest() async {
  try {
    final registration = await web.window.navigator.serviceWorker.ready.toDart;
    // `.sync` is Chromium-only and not part of the standard
    // ServiceWorkerRegistration interface package:web ships by default in
    // some versions — if this line doesn't compile against your
    // package:web version, that's Safari-style "doesn't exist" surfacing
    // at compile time instead of runtime, and the safe fix is to delete
    // this call entirely (SyncService's foreground timer/connectivity
    // listener already cover the same need without it).
    final dynamic reg = registration;
    await (reg.sync.register('mustteach-sync') as JSPromise).toDart;
  } catch (_) {
    // Safari/iOS PWA (no Background Sync), or any other reason this
    // failed — SyncService's connectivity listener + periodic timer are
    // the source of truth regardless; this is purely an optimization.
  }
}

StreamSubscription<void>? listenForWake(void Function() onWake) {
  final controller = StreamController<void>.broadcast();
  web.window.navigator.serviceWorker.addEventListener(
    'message',
    (web.Event event) {
      final messageEvent = event as web.MessageEvent;
      final data = messageEvent.data.dartify();
      if (data is Map && data['type'] == 'mustteach-background-sync') {
        controller.add(null);
        onWake();
      }
    }.toJS,
  );
  return controller.stream.listen((_) {});
}
