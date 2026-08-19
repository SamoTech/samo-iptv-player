# Task 42 Local Quality Evidence

## Implemented in this increment

The existing catalogue application layer now carries provider-scoped categories, channels, movies, series, seasons, episodes, and EPG state. Live TV, Movies, and Series surfaces expose category dropdowns that reload the active provider through the adapter with a selected category or the all-categories state. Catalogue loads use the Task 41 provider-generation guard whenever an active provider exists, while preserving direct application fixture compatibility when no provider is active. The responsive shell now triggers real adapter-backed Live TV, category, Movies, and Series loads after an active provider is available.

Canonical Movie details and Series details dialogs are now reachable from catalogue rows. Series details loads seasons and episodes through the existing guarded catalogue controller and renders explicit provider-returned empty/error states. The EPG destination now consumes provider-backed EPG entries for the first loaded active-provider channel through the existing adapter boundary; no programme data is manufactured.

The playback contract now exposes an injectable `PlaybackHistorySink`; the controller awaits persistence on pause, seek, stop, and dispose, and `LibraryApplicationService` implements the sink using the provider/content type carried by resolved media. This is an application-boundary integration only; media_kit/native/browser playback runtime remains unverified.

A new `LibraryApplicationService` and Riverpod controllers now use the existing transactional `PersistenceStore` for provider-scoped favorites and history. Favorite identity is `(providerId, itemId, itemType)`, provider deletion cleanup is enforced in the in-memory persistence implementation, VOD/Series history can be resumed only when a valid non-live, non-completed duration/position exists, and live history never resumes. The shell now renders provider-scoped Favorites and History pages, and Live TV/Movies/Series rows expose favorite toggles. EPG state exposes timezone-safe current/next programme selection without manufacturing data.

## Local verification

| Check | Result |
|---|---|
| Dart formatting | PASS |
| `flutter analyze` | PASS; no issues |
| `flutter test` | PASS; 71 tests |
| `flutter build web --release` | PASS |
| `test -s build/web/flutter_bootstrap.js` | PASS |
| Repository automation validation | PASS; four workflows valid |
| Artifact script syntax | PASS |
| Governance JSON validation | PASS |
| `git diff --check` | PASS |

## Remaining Task 42 acceptance work

Task 42 is **not yet complete**. Remaining work includes richer category sorting/pagination, provider-backed EPG refresh/cache and multi-channel context, episode playback-boundary dispatch, complete persistence reload tests on the Drift adapter, explicit retry/error/unsupported-capability states for every catalogue surface, richer history/resume integration with playback events, and the final security/architecture/documentation/hosted gate. Playback runtime, Web persistence runtime, device, release, and final parity remain outside this milestone and must not be claimed.
