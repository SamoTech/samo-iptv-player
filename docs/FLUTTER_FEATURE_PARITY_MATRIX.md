# Flutter Feature Parity Matrix

This matrix is the initial contract extracted from the executable Python application, its tests, and its documented evidence. `Planned` means the Flutter implementation has not yet been verified. `Deferred` is an intentional evidence-boundary decision, not an omitted requirement. The matrix must be updated after every implementation phase and must not be marked complete before the parity gate.

| Feature | Existing implementation | Existing evidence | Flutter implementation | Platform | Test | Status |
|---|---|---|---|---|---|---|
| Provider registration | Application registration use cases, registry, provider dialogs, SQLite metadata, OS keyring | Registration/lifecycle tests and README capability table | Riverpod provider application controller plus `ProviderConnectionManager` cover register/remove/switch/activate/deactivate/update/refresh/validate/health/capabilities, serialized operations, cancellation, and stale-generation rejection; provider-manager UI and runtime evidence remain open | All | Unit, widget, integration | PARTIAL |
| M3U/M3U8 provider | M3U adapter/source loader and extended parser; bounded M3U8 metadata parsing | M3U parser/adapter tests; README provider matrix | M3U parser/source mapper plus normalized `tvg-url`, country/language, radio, catch-up, and UTF-8 BOM handling, structured HLS master/media parser, and per-entry `ResolvedStream` protocol classification; universal HLS playback remains unverified | All | Parser fixtures, integration | PARTIAL |
| Xtream Codes | Authentication, account/server metadata, live/VOD/Series/episode/EPG, artwork metadata, playback resolution | Xtream API/request/translator/adapter tests and synthetic fixtures | Typed synthetic-transport adapter with account/server metadata, `get_vod_info`, `get_simple_data_table`, and Riverpod catalogue state for canonical live/VOD/Series/EPG/search; authorized runtime, persistence, favorites/history, and playback dispatch remain | All | Synthetic transport, mapping, integration | In progress |
| MAG/Stalker | Bounded handshake/session/protocol profiles, live catalogue, EPG, search, stream resolution | MAG protocol, session, stream, integration, and laboratory tests | Evidence-bounded adapter and deterministic lab with live/auth/EPG/resolution; production portal compatibility remains unverified | All | Protocol fixtures, failure paths | In progress |
| Ministra compatibility | Research/laboratory documentation only | `MINISTRA_COMPATIBILITY_ASSESSMENT.md` and related notes | Separate adapter only after authorized contract evidence | All | Authorized fixtures required | Deferred |
| Trusted provider plugins | Explicit local Python plugin loader with identity/API/namespace validation | Plugin loader and SDK tests | Evaluate a signed/trusted local Dart plugin boundary; no remote marketplace | Desktop initially | Contract/security tests | Planned |
| Provider validation/health | Provider health use case and typed failures | Health/registration/application tests | Typed validation, health, re-authentication, refresh, and stale-result rejection with sanitized diagnostics in the Riverpod provider application boundary; provider-manager UI actions and local widget/edge coverage are implemented; hosted/runtime evidence remains | All | Unit, widget, integration | PARTIAL |
| Credentials/sessions/tokens/MAC | OS keyring credentials, volatile adapter sessions, sensitive MAC/token handling | Keyring, provider, security logging tests | Credential/session ports plus flutter_secure_storage 11.0.0 adapter, provider-scoped keys, deletion/clear, and injected canaries; native/Web runtime canaries remain | All | Secure-storage canaries | In progress |
| User-Agent/Referer/headers | M3U and provider transport metadata at infrastructure boundary | M3U adapter/transport tests | Typed transport metadata without exposing secrets to UI/logs | All | Parser/adapter/security tests | Planned |
| Cookies | Existing boundary is limited and does not promise arbitrary cookie propagation | README/provider limitation notes | Support only where adapter contract and secure storage prove safe | All | Security/adapter tests | Deferred pending evidence |
| Live TV/channels | Canonical channel/category models and Qt channel browser | Domain/application/presentation tests | Provider-backed categories/channels load through the adapter and guarded Riverpod catalogue state; responsive Live TV list, provider-scoped favorite toggles, and resolve-to-media_kit player dispatch are integrated; native surface/lifecycle and universal HLS evidence remain | All | Unit, widget, integration | PARTIAL |
| Categories/groups | Provider category discovery and local filtering | Category/provider tests and UI evidence | Provider-scoped category discovery, dropdown filtering, and category-specific adapter reloads are integrated for Live TV, Movies, and Series; richer sorting/pagination remain | All | Unit, widget | PARTIAL |
| Movies/VOD | Xtream Movie records/details, local search/category/sort, playback target | VOD/Series application, translator, presentation tests | Provider-backed Movies loading, category filtering, canonical search state, movie details metadata/stream dialog, provider-scoped favorites, and typed history-sink boundaries are integrated; artwork, runtime resolve-to-playback dispatch, and full reload evidence remain | All | Mapping, widget, integration | PARTIAL |
| Series/seasons/episodes | Xtream Series → Season → Episode discovery and playback | Series/application/translator/presentation tests | Provider adapter contract and guarded Riverpod state support series, seasons, and episodes; responsive Series list, favorites, series details, and season/episode loading are integrated; runtime playback dispatch and full reload evidence remain | All | Mapping, widget, integration | PARTIAL |
| EPG | Xtream/MAG EPG plus bounded local XMLTV mapping/refresh | XMLTV parser/service/repository and provider tests | Provider-independent `EpgService` now supports Xtream-style injected loaders, XMLTV, M3U `tvg-url`, refresh, invalidation, cache, channel mapping, UTC-safe current/next selection, and stale refresh rejection; multi-channel context UI and provider runtime remain | All | Parser, repository, widget | PARTIAL |
| Catch-up/timeshift contracts | Provider-specific archive/timeshift behavior | No authorized provider contract | Typed capability/request contracts are implemented with explicit supported, not-supported, and not-verified outcomes; archive URL resolution and playback remain unverified | All | Unit, provider, integration | PARTIAL |
| Favorites | SQLite repository, provider-scoped IDs, presentation actions | Favorite repository/application tests | Transactional library service/controllers, provider-scoped identity, provider-deletion cleanup, responsive Favorites screen, and Live/VOD/Series favorite toggles are integrated; full Drift reload/device/Web evidence remains | All | Repository, widget, integration | PARTIAL |
| History/resume | SQLite history with progress/completion for supported non-live content | History/player/application tests | Transactional provider-scoped history service, live non-resume rule, valid VOD/Series resume predicate, responsive History screen, typed playback-history sink, and item-type propagation through M3U/Xtream/MAG resolution are integrated; full reload/runtime evidence remains | All | Repository, playback integration | PARTIAL |
| Search/filter/sort | Local search and filters over loaded canonical snapshots | Application and presentation tests | Provider-scoped catalogue search/filter/category/pagination/lazy-load helpers with bounded rendering; sorting, artwork, widget, and performance work remain | All | Unit, widget, performance | PARTIAL |
| Artwork/metadata | Optional bounded artwork loader with TTL/LRU/byte limits and metadata translation | Artwork/translator/presentation tests | Platform cache port and safe metadata/artwork loading | All | Loader, widget, performance | Planned |
| Smart Import | Paste → Detect → Review → Validate → Add dialog workflow | Smart Import application/presentation tests and audit documentation | Multi-stage adaptive workflow with real bounded M3U/Xtream transports and evidence-bounded MAG boundary; provider manager and edge-case coverage are hosted-verified at Task 41 | All | Unit, widget, integration | VERIFIED |
| Playback control | `PlayerPort`/libVLC play, pause, resume, stop, fullscreen, seek/volume/tracks in current hardening | Player/application/presentation tests; libVLC evidence | Provider-resolved `PlaybackController` plus single lifecycle-owning `PlaybackSession`, serialized generation-safe channel switching, awaited history sink on pause/seek/stop/dispose, mute restoration, backend-neutral track selection, native media_kit candidate, and Web HLS runtime instrumentation; controlled Web MP4 and controlled Web HLS decoded-frame evidence are verified, while native target runtime and production/provider HLS remain open | Android, iOS, Windows, macOS, Linux, Web | State, platform, integration | PARTIAL |
| Protocol-aware stream resolution | Provider URLs were handed to the legacy playback boundary without a canonical media-protocol selection model | Original Python audit and new protocol matrix | `ResolvedStream`, `StreamProtocolDetector`, `PlaybackCapabilityResolver`, `PlaybackBackendResolver`/`PlaybackBackendSelector`, plus M3U/Xtream/MAG integration; Web HLS selects `webHls`, Web progressive MP4 selects `webNative`, direct Web MPEG-TS selects no backend, and Web special transports return explicit unsupported outcomes; no raw credentials are stored | All | Domain, detector, resolver, provider integration | PARTIAL |
| Stream health and safe playback diagnostics | Legacy player state and bounded HLS diagnostics | Playback contract and HLS diagnostic tests | Required health stages, classified errors, platform/backend/protocol metadata, retryability, timestamps, commit/app-version fields, safe serialization, and controller/session transitions are implemented; controlled Web HLS decoded-frame acceptance is verified, while production/provider and native target evidence remains open | All | State, security, integration | PARTIAL |
| Buffering/errors/recovery | Typed player state and bounded live EOF/recovery policy | Player state/recovery tests and runtime audit | `PlaybackBufferState`, categorized bounded `PlaybackRecoveryPolicy`, explicit retry refusal for codec/unsupported/auth/provider failures, and generation-safe recovery session operations | All | State, controlled media | PARTIAL |
| Native video surface | Qt native VLC video surface | Presentation/VLC tests | Native Flutter platform surface where backend supports it | Native platforms | Platform smoke | Planned |
| Subtitles | Guarded local SRT, ASS, SSA, VTT attachment | Local subtitle/application tests | Backend-neutral subtitle track contract and media_kit selection mapping; format/runtime acceptance remains pending | Native first | Parser/platform tests | PARTIAL |
| Local MPEG-TS recording | libVLC duplicate-output recording | Recording/application tests | Recording capability only where backend and platform permit | Native | Controlled media tests | Planned |
| File system/storage | Python path/config helpers and platform-specific packaging assumptions | Configuration/packaging tests | Platform storage abstraction for data/cache/db/logs/exports/recordings/settings | All | Unit/integration | Planned |
| Secure logging | Central pre-logger redaction and canary tests | Security logging tests and CodeQL remediation audit | Central `SafeLogger` redaction and canary tests; CodeQL/secret scanning workflow remains | All | Security canary, CodeQL | In progress |
| Desktop shell | PySide6 shell, theme, provider context, keyboard shortcuts, resizable UI | Presentation tests and Windows acceptance docs | Responsive Material 3 shell with wide NavigationRail and provider/settings state; desktop keyboard, window, fullscreen, and platform conventions remain | Windows, macOS, Linux | Widget/platform | In progress |
| Mobile UI | No current mobile implementation | Migration requirement only | Narrow NavigationBar shell and touch-sized destinations; lifecycle, safe areas, orientation, and Android/iOS evidence remain | Android, iOS | Widget/integration | In progress |
| TV UI | No current TV implementation | Feasibility requirement only | D-pad/focus-first navigation only if platform evidence supports it | Android TV | Focus/widget | Deferred pending feasibility |
| Web UI/playback | No current Web implementation | Migration requirement and browser constraint | Responsive Web shell, explicit Drift WASM/worker assets, startup hydration, browser CRUD/reload, protocol-aware capability boundaries, controlled Web MP4 playback, and controlled Web HLS decoded-frame playback through hls.js/MSE are verified; direct Web MPEG-TS, production/provider HLS, codec breadth, and native targets remain evidence-bounded, while RTSP/RTMP/RTP/UDP/SRT are explicitly unsupported | Web | Web build, browser runtime, asset tests | PARTIAL |
| Accessibility | Existing Qt semantics are not a Flutter parity target | Migration requirement | Semantics, contrast, focus, keyboard, scalable text, accessible forms | All | Widget/accessibility | Planned |
| Persistence migrations | SQLite schema migrations for provider/history/library changes | SQLite lifecycle/repository tests | Versioned migration and transactional contract plus Drift 2.34.3 real SQLite adapter with migration/reload/index/rollback tests; official Web WASM/worker assets, OPFS selection diagnostics, provider CRUD/reload hydration, and controlled browser persistence are verified; native device and browser fallback matrix remain | All | Migration/integration | PARTIAL |
| CI/CD | Python CI, CodeQL, Windows packaging/acceptance workflows | Existing `.github/workflows` inventory | Flutter CI/build/release/security workflows use Node.js 24-compatible action majors; eb86386 passed Flutter CI, Security, Build Matrix, Linux, all platform jobs, and artifact validation; cancelled 8f0b790 and failed 059acb6 remain preserved as historical evidence | GitHub Actions | Workflow validation, hosted runs | Verified |
| External reference research | No legacy feature to port; research requirement | Public Kiddac EStalker/XStreamity and IPTVnator files, code paths, issues, licenses, dependencies, security and playback boundaries inventoried without cloning; report and README attribution added; no code reused | Repository/documentation | Source inspection and attribution audit | Verified |
| Versioning/release | Python version resolution and Windows release artifacts | Version/release tests and README evidence | Deterministic semantic version/build metadata and release manifests | GitHub Actions | Script/workflow tests | Planned |
| Artifacts/distribution | Windows x64 portable EXE and SHA256 manifest | Published release and exact-release acceptance evidence | APK/AAB, iOS archive/IPA when signed, desktop packages, Web bundle, checksums | Platform-specific | Artifact validation | Planned |

## Criticality classification

| Classification | Features |
|---|---|
| **Critical** | Project bootstrap, domain contracts, provider registry, M3U, Xtream live path, secure credentials, persistence, playback abstraction, responsive shell, unit/widget tests, CI analysis/tests, security gates, reproducible build validation |
| **Important** | MAG/Stalker live path, XMLTV/EPG, VOD/Series, favorites/history/resume, subtitles, recording, native surfaces, platform build matrix, release manifests, desktop/mobile lifecycle, Web adaptation |
| **Optional** | Trusted plugin extensibility, artwork optimization, TV-specific UX, installer variants, ARM64 packages, artifact attestations, store publication automation |
| **Deferred** | Ministra production compatibility, unauthorized/unknown provider support, catch-up/archive without verified contract, remote plugin marketplace, universal browser codec support, distribution claims without credentials |

## Gate rule

A row may move to `Verified` only when its Flutter implementation, tests, security boundary, and platform evidence exist. Compilation alone is insufficient. The final matrix must include exact commands, workflow runs, artifact names, and explicit external prerequisites.

## References

[1]: https://github.com/SamoTech/samotech-iptv-player "Existing implementation and evidence repository"
[2]: https://docs.flutter.dev/platform-integration "Flutter platform integration documentation"

## Wave 3 capability additions

| Requirement | Flutter implementation | Current evidence status |
|---|---|---|
| Server/account/expiration dashboard | Typed Xtream models, application snapshot state, and data-driven dashboard card | Synthetic provider contract verified; authorized remote runtime pending |
| Provider capability separation | Existing `ProviderCapabilities` extended with server/account/expiration/connection/archive/radio/timeshift getters | Deterministic model tests pass |
| Media capability registry | `MediaCapabilityRegistry` classifies platform/provider/protocol/container/codec/backend/security tuples | Controlled Web HLS tuple verified; native/provider tuples not verified; Web direct MPEG-TS unsupported |
| Codec metadata | `VideoCodecInfo` and `AudioCodecInfo` carry profile/level/bit depth/pixel format/decoder and audio metadata | Schema and deterministic tests pass; target decoder support remains evidence-gated |
| Provider dashboard UI | `ProviderDashboardCard` renders typed state and `NOT_AVAILABLE` for missing fields | Analyzer/full test suite pass; browser/provider runtime persistence pending |


## Wave 4 real-media runtime addendum

Wave 4 produced bounded native Linux video evidence through the existing media_kit/libmpv backend and rendered media_kit_video surface. The exact fixture rows are recorded in [`docs/evidence/wave4-native-runtime.md`](evidence/wave4-native-runtime.md) and [`docs/evidence/wave4-media-engine-capability-matrix.md`](evidence/wave4-media-engine-capability-matrix.md).

| Capability | Linux fixture status | Other target status | Product claim boundary |
|---|---|---|---|
| H.264 video in MP4 | RUNTIME_VERIFIED: 33 decoded frames, 320×180 | NOT_VERIFIED | Bounded to synthetic local Linux fixture |
| H.264 video in direct MPEG-TS | RUNTIME_VERIFIED: 39 decoded frames, 320×180 | NOT_VERIFIED; Web remains UNSUPPORTED | Direct TS remains distinct from HLS; no proxy/transcode |
| H.264 video in local HTTP HLS | RUNTIME_VERIFIED: 44 decoded frames, 320×180 | Web separately VERIFIED only for the existing 19-frame hls.js fixture; other native targets NOT_VERIFIED | No universal HLS claim |
| AAC output initialization | BLOCKED_EXTERNAL: no usable audio output device | NOT_VERIFIED | No audio success claim |
| Subtitle rendering | NOT_VERIFIED | NOT_VERIFIED | Requires subtitle fixture and observed rendered output |
| Hardware acceleration | NOT_VERIFIED | NOT_VERIFIED | Requires target GPU/runtime evidence |
| Provider-authenticated Live/VOD/Series playback | BLOCKED_EXTERNAL | BLOCKED_EXTERNAL | No authorized provider runtime evidence |
| Performance, signing, release | BLOCKED_EXTERNAL | BLOCKED_EXTERNAL | Build/artifact status is kept separate from runtime/device/release status |

## Wave 5 runtime addendum

Wave 5 verifies a bounded Linux synthetic Xtream → native media path without strengthening historical platform claims.

| Capability | Wave 5 evidence | Status | Boundary |
|---|---|---|---|
| Xtream authentication/server/account/expiration | Local synthetic Xtream server through production adapter; account username, status, limits, timezone, and expiration recorded | `RUNTIME_VERIFIED` | Synthetic/local only; no authorized real provider credentials |
| Live/VOD/Series/seasons/episodes/EPG catalogue chain | One item observed for each requested synthetic catalogue path and one EPG programme | `RUNTIME_VERIFIED` | Control-plane/catalogue evidence; real UI target path remains unverified |
| Stream resolution | Resolved live stream classified as MPEG-TS, live, provider/content identities recorded, redacted loopback origin | `RUNTIME_VERIFIED` | Synthetic origin only |
| Linux native MPEG-TS video | media_kit/libmpv opened and played local H.264/AAC MPEG-TS; 320×180 video and 40 decoded-frame observations | `RUNTIME_VERIFIED` | Linux synthetic fixture only |
| Audio initialization | Audio parameters exposed and `audioInitialized: true` | `PARTIAL` | No usable audio device; physical playback remains `BLOCKED_EXTERNAL` |
| Controls/buffering/disposal | Pause, seek, resume, stop, buffering events, and disposal observed | `RUNTIME_VERIFIED` | Complete runtime recovery and rapid channel-zap acceptance remain unverified |
| Android/iOS/macOS/Windows target runtime | No target runtime evidence | `BLOCKED_EXTERNAL` | Missing SDK/device/runner prerequisites; no cross-platform inference |
| Real full-chain acceptance | Not established | `BLOCKED_EXTERNAL` | Specification requires a real target, real stream/provider acceptance, audio, recovery, and disposal |

Supporting records: [`docs/evidence/wave5-runtime-closure.md`](evidence/wave5-runtime-closure.md), [`docs/evidence/runtime/wave5-synthetic-xtream-native.json`](evidence/runtime/wave5-synthetic-xtream-native.json), and [`docs/evidence/wave5-runtime-matrix.md`](evidence/wave5-runtime-matrix.md).


## Wave 6 real-target addendum

Wave 6 preserves the Wave 5 synthetic Linux runtime as a regression baseline and does not promote it to real-target parity.

| Feature | Wave 6 evidence | Status | Boundary |
|---|---|---|---|
| Xtream server/account/expiration | Production typed mapping remains in place; five deterministic expiration tests now cover all four states, UTC normalization, timezone label, and missing timestamps | `PARTIAL` | Real provider and target-runtime data unavailable |
| Live TV UI acceptance | No real provider/target UI path | `BLOCKED_EXTERNAL` | Requires legitimate target and authorized/sanctioned stream |
| VOD UI acceptance | No real provider/target UI path | `BLOCKED_EXTERNAL` | Requires legitimate target and authorized/sanctioned stream |
| Series UI acceptance | No real provider/target UI path | `BLOCKED_EXTERNAL` | Requires legitimate target and authorized/sanctioned stream |
| Native HLS | Existing Web HLS is separate evidence; no native target run | `BLOCKED_EXTERNAL` | Web HLS is not Android/native HLS evidence |
| Direct MPEG-TS | Wave 5 synthetic Linux path remains 40-frame baseline | `RUNTIME_VERIFIED` — regression only | Wave 6 real-target/provider reproduction pending |
| Actual audio output | No observable physical/virtual output | `BLOCKED_EXTERNAL` | Audio metadata/init event is insufficient |
| Recovery/zap/subtitles/performance | No real target evidence | `BLOCKED_EXTERNAL` or `NOT_VERIFIED` | Requires target runtime and authorized/sanctioned fixtures |


## Wave 7 first-real-acceptance addendum

Wave 7 preserves all Wave 1–6 architecture and regression evidence while blocking unsupported real-target claims.

| Feature | Wave 7 result | Status | Boundary |
|---|---|---|---|
| Android actual application UI | No Android SDK/device/emulator/hosted test | `BLOCKED_EXTERNAL` | Build Matrix is not runtime evidence |
| Authorized provider/server/account | No authorized source supplied | `NOT_PROVIDED` / `BLOCKED_EXTERNAL` | No random provider or credential use |
| Live TV UI | Not executed on real target | `BLOCKED_EXTERNAL` | Real stream/video/audio/control/recovery/disposal required |
| VOD UI | Not executed on real target | `BLOCKED_EXTERNAL` | Real stream/video/audio/history/disposal required |
| Series UI | Not executed on real target | `BLOCKED_EXTERNAL` | Real stream/video/audio/history/next-episode/disposal required |
| Native HLS | Not observed on target | `BLOCKED_EXTERNAL` | Web HLS is not native evidence |
| Direct MPEG-TS | Existing Linux synthetic baseline only | `RUNTIME_VERIFIED` — regression baseline | Real target/provider reproduction pending |
| Observable audio | No device or approved sink | `BLOCKED_EXTERNAL` | `audioInitialized` alone is insufficient |
| Recovery | Existing buffering-only observation | `NOT_VERIFIED` | Controlled `RECOVERING` transition pending |
| Subtitles | No rendered target output | `NOT_VERIFIED` | Safe local/authorized fixtures pending |
| Channel zap/persistence/performance | No target session | `BLOCKED_EXTERNAL` | Requires real target and profile mode where applicable |


## Wave 8 runtime-enablement addendum

Wave 8 actively restored the Flutter/Android/Linux build toolchain and verified a local media_kit virtual-audio route. These are enablement results, not first-real-IPTV acceptance.

| Feature/acceptance row | Wave 8 result | Evidence |
|---|---|---|
| Flutter/Android SDK and release APK | `BUILD_VERIFIED` | `docs/evidence/wave8-android-runtime.md`; APK built with API 37/Build-Tools 37.0.0. |
| Android AVD definition | Created; runtime `BLOCKED_EXTERNAL` | No `/dev/kvm`; no ADB device after bounded software-emulation attempt. |
| Real application UI provider flow | `BLOCKED_EXTERNAL` | No booted target and no authorized provider. |
| Real Xtream server/account/expiration/catalogue/EPG | `BLOCKED_EXTERNAL` | `docs/evidence/wave8-provider-acceptance.md`. |
| Native HLS and real MPEG-TS | `BLOCKED_EXTERNAL` in Wave 8; historical synthetic baseline preserved | No target/provider session; Web HLS is not native proof. |
| media_kit audio to approved virtual sink | `PARTIAL` | `docs/evidence/wave8-audio.md`; non-zero PCM observed. |
| Physical/observable real-target audio | `BLOCKED_EXTERNAL` | `/dev/snd` and physical sink absent. |
| Runtime recovery | `NOT_VERIFIED / BLOCKED_EXTERNAL` | `docs/evidence/wave8-recovery.md`. |
| Subtitle rendering | `NOT_VERIFIED / BLOCKED_EXTERNAL` | `docs/evidence/wave8-subtitles.md`. |
| Persistence and profile-mode performance | `BLOCKED_EXTERNAL` | No real UI/provider target. |
| Security/no-fake-acceptance boundary | Preserved; final local scan pending | No proxy, relay, credential forwarding, or speculative backend/codec added. |
