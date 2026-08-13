// web/custom_sw.js
//
// Phase 4 — PWA Background Sync integration.
//
// Flutter's web build auto-generates `flutter_service_worker.js` on every
// `flutter build web` (asset/shell precaching — this alone is what makes
// "the app loads with zero connectivity" true; see spec's PWA section).
// That file is regenerated every build and must never be hand-edited.
//
// This file wraps it via importScripts() so we get Flutter's precaching
// for free, plus our own 'sync' event listener for the Background Sync
// API (Chrome/Edge only — see Safari note below).
//
// INTEGRATION CAVEAT (read before wiring this up): how you tell Flutter
// web to register *this* file instead of `flutter_service_worker.js`
// directly depends on your Flutter SDK version's web bootstrap mechanism
// (`flutter_bootstrap.js` in recent SDKs vs. the older manual
// `serviceWorkerVersion` template substitution in `index.html`). I don't
// have your pubspec.yaml so I don't know which Flutter version you're on,
// and guessing wrong here would silently break asset caching entirely
// rather than degrade gracefully — so this file is written and ready, but
// the registration wiring in index.html is left as a documented TODO
// rather than a guess. See the comment block at the bottom of index.html
// (added below) for the two known approaches.

importScripts('flutter_service_worker.js');

// Chrome/Edge fire this when connectivity returns and a page previously
// called `registration.sync.register('mustteach-sync')` while offline
// (see lib/core/pwa/background_sync.dart). Safari/iOS PWA never fires
// this — there is no polyfill for Background Sync, which is exactly why
// SyncService also runs a foreground periodic timer as a fallback (see
// sync_service.dart's `start()`). This is a deliberate two-path design,
// not a gap: Chrome/Edge get true background sync, Safari gets
// foreground-only sync, and the app behaves correctly either way.
self.addEventListener('sync', (event) => {
  if (event.tag !== 'mustteach-sync') return;

  event.waitUntil(
    (async () => {
      // The service worker itself has no access to the Dart app's Drift
      // database or ApiClient/auth token — those live in the page's
      // JS/Dart context, not the worker's. So a background sync tag
      // doesn't drain the outbox from inside the worker; instead it wakes
      // any open tab/window and asks the already-running SyncService to
      // do it. This is a known, deliberate limitation: if the app isn't
      // open in any tab when connectivity returns, the sync happens the
      // next time it's opened (via the normal connectivity-transition
      // listener), not silently in the background. Getting a service
      // worker to independently replay authenticated API calls is a
      // materially bigger undertaking (token refresh, IndexedDB access
      // from the worker context) that the spec's Phase 4 scope doesn't
      // call for — flagging this explicitly rather than quietly building
      // a partial version of it.
      const clientsList = await self.clients.matchAll({ type: 'window' });
      for (const client of clientsList) {
        client.postMessage({ type: 'mustteach-background-sync' });
      }
    })()
  );
});

// Periodic Background Sync (Chrome/Edge, and only for installed PWAs with
// high site-engagement — the browser decides the actual interval, a
// requested minimumInterval is a floor, not a guarantee). Same
// wake-the-page approach as above; registered from background_sync.dart.
self.addEventListener('periodicsync', (event) => {
  if (event.tag !== 'mustteach-periodic-sync') return;
  event.waitUntil(
    (async () => {
      const clientsList = await self.clients.matchAll({ type: 'window' });
      for (const client of clientsList) {
        client.postMessage({ type: 'mustteach-background-sync' });
      }
    })()
  );
});
