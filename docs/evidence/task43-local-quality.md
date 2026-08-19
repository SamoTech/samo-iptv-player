# Task 43 Local Quality and Runtime Evidence

## Scope

Task 43 covers real playback runtime and Web persistence browser verification. The implementation now configures Drift Web assets explicitly, hydrates persisted providers at startup, routes Live TV stream resolution into a media_kit-backed player surface, and awaits typed playback-history persistence through the Task 42 sink.

## Official guidance used

The implementation follows the [Drift Web platform guide](https://drift.simonbinder.eu/platforms/web/) and [drift_flutter documentation](https://pub.dev/documentation/drift_flutter/latest/) for compatible `sqlite3.wasm` and `drift_worker.js` assets, correct WASM serving, and browser storage diagnostics. It follows the [media_kit package documentation](https://pub.dev/packages/media_kit) for `MediaKit.ensureInitialized()`, `Player`/`VideoController` use, playback event boundaries, and explicit disposal.

## Local implementation evidence

The official Drift 2.34.3 release assets are present in `web/sqlite3.wasm` and `web/drift_worker.js`. The application passes `DriftWebOptions` with relative URIs for those files and records the selected `WasmStorageImplementation` and missing browser features. Startup provider hydration recreates persisted adapters through the configured `ProviderFactory`, restores the first enabled provider, and keeps unsupported adapter failures typed. Live TV rows with a stream now resolve through `ProviderApplicationService` and open `PlayerScreen`, which owns `Player`, `VideoController`, `MediaKitPlaybackEngine`, and `PlaybackController` lifecycles.

## Commands

| Check | Result |
|---|---|
| `dart format` | PASS |
| `flutter analyze` | PASS; no issues |
| `flutter test` | PASS; 72 tests |
| `flutter build web --release` | PASS |
| `build/web/flutter_bootstrap.js` | PASS; non-empty |
| `build/web/sqlite3.wasm` | PASS; non-empty and copied from `web/` |
| `build/web/drift_worker.js` | PASS; non-empty and copied from `web/` |
| `scripts/validate_iptv_org_playlist.py --max-probes 5` | PASS; 38-entry public-category list, bounded five-endpoint probe |

## Browser runtime evidence

The local Web release was served with `Content-Type: application/wasm`, `Cross-Origin-Opener-Policy: same-origin`, and `Cross-Origin-Embedder-Policy: require-corp`. Drift reported `WasmStorageImplementation.opfsLocks` with the known missing feature `dedicatedWorkersInSharedWorkers`. A synthetic M3U provider was added, remained present after reload, and its catalogue restored after asynchronous startup hydration. A same-origin copy of the official media_kit sample MP4 rendered decoded frames in the player surface and advanced after a short wait, establishing positive controlled Web playback evidence.

The official iptv-org public-category URL was added through Smart Import without credentials. The app detected it as M3U, registered it, health-checked it, and rendered its current public-category catalogue. One HTTP-200 HLS endpoint from the list was routed into the player surface but remained buffering with no decoded frame in this browser checkpoint. Three representative endpoints returned HTTP 403, including entries marked geo-blocked. These are valid error/availability observations and are not treated as universal stream support.

Detailed browser observations are in [`task43-browser-findings.md`](task43-browser-findings.md); iptv-org source and bounded validation records are in [`task43-official-research.md`](task43-official-research.md), [`iptv-org-public-validation.json`](iptv-org-public-validation.json), and [`../SAMPLE_PLAYLISTS.md`](../SAMPLE_PLAYLISTS.md).

## Explicit boundaries

This evidence proves Web persistence asset loading, provider CRUD/reload hydration, and controlled media_kit Web playback in the local browser environment. It does not prove native Android, iOS, Windows, macOS, or Linux runtime playback, universal HLS/codec compatibility, or availability of every iptv-org destination. Those boundaries remain in the device/lifecycle and final audit work.
