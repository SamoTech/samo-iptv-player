# Phase Core + Real Playback Rerun Audit — 2026-08-19

## Scope

This audit compares the repository at HEAD `3dc423c5e8663578f7c63d9c184ee7e87fd8b3eb` (`3dc423c`) with the attached authoritative specification `pasted_content.txt`, which defines the Phase A–Z IPTV core and CORE-01–CORE-23 execution order.

The audit uses current source, tests, evidence, Todo/status metadata, the current READY Vercel deployment, and a fresh local quality/platform rerun. It does not promote compilation, JSON parsing, HTTP 200, catalog loading, buffering, package documentation, or URL construction to decoded playback.

> **Overall verdict: IN PROGRESS.**
>
> The repository has a substantial IPTV core and genuine bounded Web HLS decoded-frame playback, but it does not yet satisfy the attached specification’s final objective of a complete provider-to-media client across native platforms and all required playback lifecycle capabilities.

## Current gate results

| Gate | Result | Evidence |
|---|---|---|
| Dart format | PASS; 69 files, 0 changed | Fresh rerun on HEAD `3dc423c` |
| Flutter analyzer | PASS; no issues | Fresh rerun |
| Flutter tests | PASS; 95 tests | Fresh rerun |
| Web release build | PASS | Fresh rerun |
| JSON validation | PASS for migration status, AI-team status, evidence manifest | Fresh rerun |
| Workflow/static checks | PASS locally; current GitHub runs completed successfully | HEAD `3dc423c`; Flutter CI `32285544003`, Security `32285543995`, Build Matrix `32285543952`, Vercel Web validation/health `32285831389` |
| Git diff check | PASS; working tree clean before this audit file | Fresh rerun |
| Vercel | READY for HEAD `3dc423c` | Current deployment `samo-iptv-player-b5fzqrfs7-samotechs-projects.vercel.app`; canonical alias remains active |
| Native environment | BLOCKED_EXTERNAL | Flutter doctor: Android SDK missing; Chrome executable not discoverable by Flutter; Linux missing `clang++`, CMake, Ninja, GTK 3 development libraries; only Linux device enumerated |

## Phase-by-phase status

| Phase | Status | Findings |
|---|---|---|
| A — Provider connection core | **PARTIAL** | Provider registration, validation, authentication, session creation, refresh, health, deactivate, remove, and switch behavior exist across `ProviderApplicationService`, registry, and adapters. A single explicit `ProviderConnectionManager` with the full state machine `DISCONNECTED → CONNECTING → AUTHENTICATING → AUTHENTICATED → LOADING → READY → DEGRADED → RECONNECTING → AUTH_FAILED/NETWORK_ERROR/EXPIRED` is not present as a dedicated component. Credential-safe diagnostics are present. |
| B — HTTP transport core | **PARTIAL** | GET, timeout, status mapping, size limits, and safe User-Agent/Referer metadata boundaries exist. The current HTTP transport does not provide the complete required POST surface, redirect policy abstraction, exponential backoff/retry policy, cancellation, request IDs, or comprehensive sanitized request diagnostics. No unsafe proxy/relay/SSRF endpoint was added. |
| C — Xtream core | **PARTIAL** | Authentication/player API, account/server metadata, live categories/streams, VOD streams, series/categories/seasons/episodes, and short EPG are implemented over synthetic transport tests. `get_vod_info`, `get_simple_data_table`, XMLTV endpoint support, provider-side search behavior, retry/backoff, and full production-shaped runtime verification remain incomplete. |
| D — Xtream normalization | **PARTIAL** | Canonical live/movie/series/season/episode/EPG models and stream metadata exist. Some translator catalogue objects use `https://unresolved.invalid/...` placeholders before the later resolution step; the attached specification allows placeholders only in deterministic fixtures, so this needs a final-model audit before full completion. Catch-up metadata, richer cast/director/genre/duration/backdrop normalization, and complete stream headers/protocol fields are not closed. |
| E — Real stream resolution | **DONE WITH LIMITATION** | `ResolvedStream` contains URI, protocol/container, stream type, provider/content identity, transport metadata, optional codec/track/auth/capability fields, and security classification. Credential-bearing URI redaction and provider/media separation are tested. Runtime playback proof is a separate gate. |
| F — Xtream stream URL resolution | **DONE WITH LIMITATION** | `.ts`, `.m3u8`, `.mp4`, and provider-declared extensions are resolved from the adapter’s actual constructed URL and then classified. URL construction is not playback verification; no authorized Xtream media runtime is available. |
| G — M3U core | **PARTIAL** | Remote M3U loading, URL validation, EXTINF metadata, groups, TVG fields, safe User-Agent/Referer metadata, per-entry parsing, and per-entry classification are implemented/tested. Local playlist/file flow, charset breadth, radio/catch-up/catchup-source normalization, and complete metadata parity are not fully closed. |
| H — M3U HLS discovery | **DONE WITH LIMITATION** | `.m3u8` and HLS MIME/manifest evidence classify actual entries as HLS; M3U itself is not treated as HLS. Production/provider discovery remains dependent on provider transport and runtime evidence. |
| I — MAG/Stalker | **DONE WITH LIMITATION** | Bounded deterministic laboratory adapter and data model exist. Production transport intentionally rejects unauthorized portal operations; the Vercel UI now makes this unavailable state explicit. No production MAG playback claim is made. |
| J — Catalogue engine | **PARTIAL** | Provider-scoped Live/VOD/Series/EPG state, categories, search/filter, guarded loading, and application-state-driven UI exist. Full cache/refresh/invalidate/paginate/lazy-load behavior and complete provider-independent catalogue closure are not verified. |
| K — Persistence | **PARTIAL** | Drift provider/favorite/history/settings persistence, migrations/transactions, secure credential boundary, Web SQLite WASM/worker assets, and local browser hydration evidence exist. Fresh deployed supported-provider create→reload→hydrate→delete/switch verification is not closed; cache metadata and full provider-state persistence are incomplete. No passwords are stored in Drift. |
| L — EPG | **PARTIAL** | XMLTV and Xtream/MAG-shaped EPG models/parsers, current/next selection, and EPG application state exist. Full M3U `tvg-url`, provider-specific refresh/cache lifecycle, timeline/channel mapping, and multi-source runtime integration remain incomplete. |
| M — Catch-up/timeshift | **NOT DONE / OPEN** | The domain contains capability markers, but no complete adapter-specific catch-up/timeshift URL construction and `ResolvedStream` metadata path is evidenced for Xtream/M3U/MAG. |
| N — Playback session | **PARTIAL** | Backend-neutral `PlaybackSession` composition, `PlaybackController`, lifecycle, position/duration, buffering, diagnostics, retry hook, subtitle boundary, and disposal exist. The session object itself is a thin engine/surface/runtime-source seam rather than the complete owner of state, tracks, audio, subtitles, retry, and lifecycle required by the attachment. |
| O — Media pipeline | **VERIFIED BOUNDED FOR WEB HLS ONLY** | Controlled Web HLS proves provider resolution → backend → manifest → variant → segments → demux → decoder → 19 decoded frames at 320×180 through `WebHlsPlaybackEngine`. Audio output, native demux/decode, direct MPEG-TS decode, recovery, and broad provider paths are not verified. |
| P — Codec intelligence | **PARTIAL** | Codec/container enums and metadata models exist for H.264/H.265/VP8/VP9/AV1, AAC/MP3/Opus/AC-3/E-AC-3, HLS/MPEG-TS/fMP4/MP4/MKV/FLV/WebM. Actual backend-reported codec detection and detected-vs-supported-vs-verified matrix evidence are incomplete. |
| Q — Video tracks | **NOT DONE / OPEN** | Capability fields and subtitle metadata exist, but actual multi-video/audio/subtitle track discovery and user selection are not implemented/verified. `multipleAudioTracks` is conservatively false and Web subtitle wiring is explicitly deferred. |
| R — Subtitles | **PARTIAL / OPEN** | Subtitle URI/format abstractions and safe URL boundaries exist; verified embedded/external WebVTT/SRT/track handling is not complete. |
| S — Buffering | **PARTIAL** | Buffering/playing/stalled-like state transitions and runtime events exist. Startup buffer, rebuffer count, rebuffer duration, and truthful progress metrics are not measured. |
| T — Retry/recovery | **PARTIAL** | Typed retryability and a controller `recover()` path exist, with disposal/cancellation of runtime subscriptions. Exponential backoff, retry class policy, bounded transient retries, and cancellation semantics are not complete across provider and playback transport. |
| U — Channel zap | **PARTIAL / OPEN** | Player disposal and backend-neutral session replacement are present, but a dedicated fast channel-switch/zap coordinator with resource-leak verification is not evidenced. |
| V — Live TV UX | **PARTIAL** | Channel name/list, provider catalogue, favorites, diagnostics, controls, and player surface exist. Current/next programme, audio/subtitle/quality selection, fullscreen/mute/volume/retry integration, and complete runtime UX are not closed on all targets. |
| W — VOD/Series | **PARTIAL** | Movies, series, seasons, episodes, details, favorites, history/resume foundations exist. Complete runtime playback, next-episode flow, artwork/detail breadth, and provider/runtime integration remain open. |
| X — Playback history | **PARTIAL → implemented foundation** | Provider/content/type/position/duration/timestamp/completion persistence and resume predicate exist, with live non-resume rules. Full deployed reload and runtime update evidence remains incomplete. |
| Y — Web playback | **DONE WITH LIMITATION** | HLS → `WebHlsPlaybackEngine`; progressive MP4 → `webNative`; direct MPEG-TS → no backend; special transports → explicit unsupported. Controlled HLS is verified only for the local fixture; production/provider HLS and direct MPEG-TS remain unverified. |
| Z — Native playback | **BLOCKED_EXTERNAL** | media_kit remains the first candidate, but Android/iOS/macOS/Windows/Linux target runtime and decoded-frame evidence are unavailable. |

## CORE-01 through CORE-23

| Core item | Status | Audit result |
|---|---|---|
| CORE-01 ProviderConnectionManager | **PARTIAL** | Lifecycle operations are distributed across provider application/registry/adapters; no dedicated complete manager/state machine is evidenced. |
| CORE-02 HTTP transport/retry/error | **PARTIAL** | Basic GET/timeout/status/size/error mapping exists; POST, redirect policy, exponential retry/backoff, cancellation, request IDs, and full sanitized diagnostics remain. |
| CORE-03 Xtream complete API | **PARTIAL** | Main auth/catalogue/EPG paths exist; VOD info, simple data table/XMLTV, search strategy, catch-up/timeshift, retry, and runtime playback remain. |
| CORE-04 M3U normalization | **PARTIAL** | Core parser/metadata/per-entry classification is present; local/charset/radio/catch-up breadth remains. |
| CORE-05 Bounded MAG completion | **DONE WITH LIMITATION** | Lab/bounded architecture exists; production authorized portal compatibility is intentionally unverified. |
| CORE-06 Canonical catalog engine | **PARTIAL** | Provider-scoped state and UI exist; cache/invalidate/refresh/pagination/lazy-load completion is open. |
| CORE-07 Persistence/hydration | **PARTIAL** | Drift and Web assets/reload evidence exist locally; fresh supported-provider deployed create/reload/delete/switch matrix is not fully verified. |
| CORE-08 Real ResolvedStream generation | **DONE WITH LIMITATION** | Canonical model and provider adapters generate resolved stream metadata; actual playback remains a separate gate. |
| CORE-09 PlaybackSession | **PARTIAL** | Backend-neutral seam exists; full session ownership of state/tracks/audio/subtitles/retry/lifecycle is not complete. |
| CORE-10 Codec/container/track model | **PARTIAL** | Models/enums exist; backend-observed detection and track discovery/selection are open. |
| CORE-11 Playback diagnostics/event instrumentation | **PARTIAL** | HLS/Web events and controller diagnostics exist; complete audio/native/provider event closure is open. |
| CORE-12 HLS runtime regression | **DONE WITH LIMITATION** | Controlled Web HLS regression is verified; production/provider/native HLS is not. |
| CORE-13 MPEG-TS native runtime | **BLOCKED_EXTERNAL** | Direct TS fixture and Web integration reached no decoded frame; native target runner/toolchain unavailable. |
| CORE-14 Provider→media runtime integration | **PARTIAL** | Controlled M3U→Web HLS is proven; Xtream/MAG full provider-to-media chains are not. |
| CORE-15 VOD/Series playback | **PARTIAL** | Catalogue/detail/history foundations exist; runtime playback closure is absent. |
| CORE-16 EPG + catch-up/timeshift | **PARTIAL** | EPG foundation exists; catch-up/timeshift adapter/runtime closure is absent. |
| CORE-17 Channel zap/recovery | **PARTIAL** | Recovery/disposal hooks exist; dedicated fast zap and recovery measurement are open. |
| CORE-18 Subtitle/audio/quality controls | **NOT DONE / OPEN** | Basic volume/fullscreen/subtitle boundaries exist; actual track/audio/subtitle/quality discovery and selection are not verified. |
| CORE-19 Performance | **BLOCKED_EXTERNAL** | Real decoded-frame performance dataset is not present. |
| CORE-20 Native platform runtime | **BLOCKED_EXTERNAL** | Required target runners/toolchains/devices unavailable. |
| CORE-21 Parity reconciliation | **PARTIAL** | Feature parity is documented conservatively; many original features remain Partial/In progress/Planned/Deferred. |
| CORE-22 Final regression | **PARTIAL** | Local and current hosted checks pass, but complete provider/native/runtime regression is not closed. |
| CORE-23 Final audit | **NOT DONE** | `docs/FINAL_AUDIT_REPORT.md` is stale relative to the later Web HLS evidence and must be rewritten only as the final milestone. |

## Security and external-code compliance

The required security prohibitions are satisfied for the audited scope. No generic IPTV proxy, open CORS relay, credential-forwarding service, arbitrary fetch endpoint, SSRF endpoint, or token logger was added. Credential-bearing URLs and diagnostics are redacted, and the production MAG transport remains blocked without authorized evidence. The Web backend’s vendored hls.js 1.7.0 is documented with Apache-2.0 licensing and checksum evidence. IPTVnator, Kiddac XStreamity, and Kiddac EStalker are treated as read-only architectural references; no external repository was cloned or code copied.

## Remaining dependency-ordered work

1. Close CORE-01/02 with a central provider connection state machine and complete safe transport retry/cancellation/request-ID behavior.
2. Complete Xtream endpoint breadth and normalization without unresolved placeholder URLs in final application models.
3. Complete M3U metadata/local/catch-up breadth and adapter-specific catch-up/timeshift resolution.
4. Close Web supported-provider persistence create/reload/delete/switch verification.
5. Complete PlaybackSession ownership, track/audio/subtitle/codec intelligence, buffering metrics, retry policy, and channel-zap/recovery.
6. Run controlled direct MPEG-TS through an available native runner; do not promote transport evidence to decode evidence.
7. Run Android, iOS, macOS, Windows, and Linux runtime/device tests separately.
8. Complete VOD/Series runtime playback, EPG refresh/cache, catch-up/timeshift, subtitles/audio/quality controls, and history/resume runtime tests.
9. Measure Web and native performance only after valid decoded-frame runtime exists.
10. Reconcile feature parity and write `docs/FINAL_AUDIT_REPORT.md` as the final CORE-23 milestone.

## Final result

> **The application core is materially implemented but not complete under pasted_content.txt.**
>
> What is genuinely proven is the protocol-aware architecture, local quality/hosted gates, safe provider boundaries, and controlled Web HLS decoded-frame playback. What is not proven is the complete real IPTV client pipeline across provider protocols, native runtimes, direct MPEG-TS, tracks/subtitles/audio, catch-up/timeshift, retry/zap/recovery, performance, full parity, and final release readiness.
