# Flutter Migration Audit

## Scope and evidence boundary

This audit records the baseline before implementation in the new `SamoTech/samo-iptv-player` repository. The new repository was cloned on **2026-08-19** and had no commits, tracked files, tags, or existing workflows. The behavioral source of truth is the existing [`SamoTech/samotech-iptv-player`](https://github.com/SamoTech/samotech-iptv-player) repository, which was inspected from its source tree, tests, documentation, manifests, workflows, history, tags, and release references. The audit does not treat documentation claims as proof when executable code or tests establish a narrower boundary.

## Current architecture

The existing application is a Python 3.12+ desktop application using PySide6/Qt for presentation, `qasync` for asynchronous desktop runtime integration, `python-vlc`/libVLC for playback, `aiohttp` for networking, SQLite for non-secret persistence, and OS keyring storage for credentials. Its documented dependency direction is:

```text
Provider/source
  → provider adapter and protocol DTOs
  → infrastructure translation and validation
  → canonical domain records and value objects
  → application use cases and typed ports
  → resolved playback
  → PlayerPort / libVLC
  → PySide6/Qt presentation
```

The source package is organized into `core`, `domain`, `application`, `infrastructure`, and `presentation`, with a separate `providers` package for legacy MAG implementation and `plugins` for explicitly trusted local provider plugins. This is a useful behavioral and boundary reference for the Flutter rewrite, but the UI and runtime composition cannot be translated line-for-line because the target must support mobile, desktop, Web, and potentially TV-oriented interaction.

## Runtime architecture

The production composition root constructs provider context, registry, factory, non-secret SQLite repositories, credential/keyring access, catalogue and resolution services, presentation use cases, a persisted theme, and one shared libVLC player. The desktop entry point starts the qasync event loop and closes the shared HTTP resource on exit. The Qt shell owns presentation state, while provider URL construction, credential access, stream resolution, and playback ownership remain outside the UI.

Current evidence identifies libVLC through `python-vlc` as the sole supported player and recording backend. It supports the existing desktop operations such as play, pause, resume, stop, native video output attachment, duplicate-output local MPEG-TS recording, bounded live recovery, and guarded local subtitle attachment. The Flutter implementation must therefore introduce a platform-neutral playback contract rather than assuming that a desktop libVLC surface can be reused on Web or mobile.

## Domain model

The existing canonical model includes provider records and capabilities; channels, categories, streams, movies, series, seasons, episodes, EPG entries, favorites, history, settings, provider sessions, account/server metadata, playback targets, resolved playback, subtitles, and stream classification/value objects. Provider-specific JSON is translated at infrastructure boundaries. Provider-scoped identities are important for favorites, history, stale-result protection, and playback dispatch.

The current implementation also distinguishes content source, playlist/manifest format, stream transport, and player backend. This distinction must remain explicit in Dart. For example, M3U is a source/format boundary, HLS is a manifest/media format, HTTP(S) is a transport, and libVLC is a playback backend; none of these labels alone proves universal playback support.

## Application layer

Application use cases orchestrate registration, health checks, capability discovery, category and content loading, search, Smart Import, EPG loading, favorites/history operations, stream resolution, playback controls, recording, and local subtitle handling. The use cases depend on abstract provider, storage, credential, player, theme, and artwork ports. They return presentation-safe DTOs and typed errors instead of raw provider payloads or exceptions.

The important migration boundary is that Flutter widgets must not issue HTTP requests, access databases directly, construct provider URLs, or infer provider capability from a generic enum. The same use-case and port discipline should be retained while making lifecycle, cancellation, and platform differences explicit.

## Provider layer and protocol implementations

The inspected repository contains tested provider paths for extended M3U, Xtream Codes, MAG/Stalker, and a bounded XMLTV flow, plus a trusted local Python plugin SDK. The current support is evidence-bounded:

| Provider/source | Existing executable boundary | Current limitation |
|---|---|---|
| Extended M3U | Local/file/HTTP(S) source loading, extended metadata parsing, canonical live channels, supported HTTP(S) stream resolution, transport metadata | Cookie/arbitrary-header propagation and broader VOD/series UI are outside the current contract |
| M3U8/HLS | Bounded manifest metadata parsing; adaptive decoding delegated to libVLC | No Python adaptive playback engine |
| Xtream Codes | Credential validation, account metadata, live categories/channels, VOD and Series mapping, Movie details, Episode discovery, short EPG, artwork metadata, playback resolution | Populated authorized real-provider acceptance and broader quirks remain unverified |
| MAG/Stalker | MAC identity, bounded handshake candidates, session lifecycle, live catalogue, EPG, local search, stream resolution, deterministic protocol laboratory | No verified production token-bearing handshake for the supplied portal; VOD/Series/catch-up are not claimed |
| Ministra | Public protocol research and local middleware laboratory | No dedicated production adapter or verified portal contract |
| Trusted local plugins | Explicit local loading, API/namespace validation, transactional registration | No remote marketplace, auto-discovery, signing, or remote installation |
| XMLTV | Safe bounded parsing for explicit local/file mappings and manual refresh | Remote/tokenized source scheduling, caching, catch-up linkage, and archive playback are deferred |

The Flutter provider abstraction must expose capabilities discoverably, keep protocol DTOs inside infrastructure, isolate provider sessions and credentials, and preserve the distinction between deterministic laboratory support and production compatibility.

## Playback architecture

The current application resolves an authorized stream through a provider-specific adapter and passes a canonical `ResolvedPlayback` to `PlayerPort`. The Qt layer does not build Xtream or MAG URLs. The Flutter target requires `PlaybackController → PlaybackEngine → platform implementation`, with explicit load, play, pause, resume, stop, seek where supported, volume, fullscreen, buffering, state, error, metadata, subtitle, lifecycle, and cleanup contracts.

Platform-specific playback is a feasibility item, not a solved baseline. Android and iOS can use native media stacks through a Flutter abstraction; Windows, macOS, and Linux need a validated native backend strategy; Web requires HTML5/browser-compatible playback and must document CORS, codec, HLS, and provider restrictions. No platform will be marked supported merely because a package compiles.

## Persistence architecture

The existing application stores non-secret provider metadata, favorites, history, settings, and XMLTV bindings in SQLite and keeps credentials in the OS keyring. It applies compatibility migrations for provider-scoped identities and history progress. It intentionally avoids storing passwords, tokens, cookies, signed URLs, resolved playback URLs, or sensitive error text in SQLite.

The Flutter persistence layer must choose a mature cross-platform database with schema versioning, migrations, indexes, transactions, safe deletion, and testability. It must provide a platform storage abstraction for application data, cache, database, logs, exported playlists, recordings, and settings. Paths must be platform-derived rather than hard-coded.

## Credential and security model

Sensitive values include passwords, tokens, MAC identities, cookies, authorization headers, signed URLs, resolved playback URLs, and tokenized playlist sources. The existing model sanitizes before logging, uses OS keyring storage, and includes canary regression tests plus CodeQL/security workflows. Flutter must preserve this model with Keychain on Apple platforms, Keystore-backed storage on Android, Credential Manager/DPAPI-compatible storage on Windows where appropriate, and Secret Service/keyring with a documented fallback on Linux.

The migration must add URL validation and SSRF-aware boundaries for any server-side component, safe file/path handling, secure deep-link processing, dependency review, secret scanning, least-privilege workflow permissions, and automated tests proving that sensitive values do not reach logs or user-facing failures.

## UI capabilities

The existing Qt shell provides provider management, Smart Import, Live TV browsing, categories, Movie and Series catalogue surfaces, EPG, Favorites/History foundations, theme settings, global local search, playback controls, fullscreen, keyboard shortcuts, and native video output. The Flutter UI must preserve meaningful behavior while redesigning the interaction model for phone, tablet, desktop, Web, and TV-oriented navigation.

The required Smart Import contract is explicitly multi-stage: **Paste → Detect → Review → Validate → Add**. It must not be reduced to a plain text field. Responsive navigation should use bottom navigation on phones, a rail on tablets, a rail/sidebar on desktop, and focus/D-pad-first interaction on TV where feasible. Accessibility requires semantics, keyboard navigation, contrast, scalable text, visible focus, and accessible controls.

## Existing test coverage

The original repository contains a broad Python test corpus covering domain entities and value objects, application use cases, provider registration and lifecycle, M3U/Xtream/MAG/XMLTV parsing and translation, SQLite repositories, keyring, artwork, safe logging, player composition/state, Qt presentation, startup, packaging, and release logic. It also contains deterministic provider fixtures and a local MAG protocol laboratory. The original README documents an offscreen test strategy that excludes known-fatal Qt presentation collection tests from the Ubuntu broad corpus while retaining blocking security checks.

The Flutter project must not claim parity by porting test names. It needs a test pyramid with Dart unit tests, widget tests, integration tests, controlled media fixtures, and selective golden tests. Synthetic IPTV fixtures are mandatory; unauthorized real services and real credentials are prohibited.

## Existing CI/CD and release process

The original repository has CI, CodeQL, Windows portable build, forensic, candidate-acceptance, and exact-release-acceptance workflows. It documents a published Windows x64 portable release and SHA256 manifest, but it does not provide the required cross-platform Flutter build/release matrix. The migration must create Flutter CI, build, security, dependency-update, and release workflows, using native hosted runners for platform-specific builds. It must distinguish buildable, testable, packageable, signable, releasable, and store-publishable states.

The new release pipeline must derive version/build metadata deterministically, support tag and manual triggers, validate artifacts, generate `SHA256SUMS.txt` and preferably `RELEASE_MANIFEST.json`, create GitHub Releases, and report missing signing/distribution credentials explicitly rather than fabricating release success.

## Current limitations and migration risks

The primary risks are playback backend selection across six deployment targets, provider protocol compatibility—especially MAG/Stalker and Ministra—secure storage differences, media-engine licensing, database/plugin native dependencies, and the absence of local Flutter tooling. Additional risks include feature drift in VOD/Series/EPG/library workflows, mobile lifecycle behavior, Web browser restrictions, TV focus behavior, release signing, and the temptation to overstate support based on compilation alone.

The most important source-boundary risks are credential leakage, provider-specific JSON escaping into UI, unsafe arbitrary URLs, stale async completions after provider switching, and deleting the Python implementation before the parity gate. The original source must remain available as historical and behavioral evidence until Flutter critical workflows, tests, security checks, builds, release automation, and documentation pass the defined gate.

## Proposed Flutter architecture baseline

The target architecture is a feature-first Clean Architecture Dart project with immutable domain models, application use cases and typed ports, infrastructure adapters, platform abstractions, and presentation features. The intended dependency direction is `presentation → application → domain`, with infrastructure and platform implementations depending inward on contracts. Provider and playback-specific code remains behind capability-aware abstractions.

The first state-management decision is recorded separately in [`FLUTTER_ARCHITECTURE_DECISION.md`](FLUTTER_ARCHITECTURE_DECISION.md). The decision is intentionally provisional until a real Flutter scaffold is available and verified against the selected package set.

## Release and signing requirements

GitHub-hosted runners can build the official Flutter deployment targets with the appropriate operating-system runner, but signing and store publication require external credentials. Android signing needs a keystore and passwords. Apple signing and distribution need certificates, provisioning, team/app-store credentials, and private keys. Windows/macOS signing and notarization need platform-specific certificates and credentials. The repository must detect absent secrets and produce machine-readable prerequisite status.

## Baseline conclusion

Tasks 1–5 of the specification's exact execution order are complete as audit/documentation work. Task 6 is now implemented and verified at the scaffold/Web boundary: Flutter 3.47.0 and Dart 3.13.0 are installed under `/home/ubuntu/flutter`, all six target directories were generated, `flutter analyze` passed, the test suite passed 8 tests, and `flutter build web --release` produced a non-empty `build/web` bundle. Native Android, Apple, Windows, and Linux target builds remain unverified because the current sandbox lacks their required SDKs/runners. The next implementation boundary is the concrete provider/domain application layer; no full feature parity or universal platform support claim is made.

## References

[1]: https://github.com/SamoTech/samotech-iptv-player "Existing SamoTech IPTV Player repository"
[2]: https://docs.flutter.dev/reference/supported-platforms "Flutter supported deployment platforms"
[3]: https://docs.flutter.dev/deployment "Flutter deployment documentation"
