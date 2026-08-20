# Wave 1 — Control Plane Closure Evidence

**Project:** SamoTech IPTV Player  
**Baseline commit:** `3dc423c`  
**Implementation commit:** `d1664b5c7a890659406dcfd1aad33a1f039d3807`
**Final documentation/format-repair checkpoint:** `b925c42ed558495974df64ce74d63488fbed57ab`
**Date:** 2026-08-20
**Status:** **Implemented and locally verified; final hosted code/build/security gates green. Runtime, device, release-signing, and authorized-provider limitations remain explicit.**

## Objective

Wave 1 closes the IPTV control plane before further native media-runtime work. The scope covers provider connection lifecycle, safe HTTP transport, Xtream and M3U normalization, provider-scoped catalogue caching, persistence-facing boundaries, EPG source contracts, catch-up/timeshift contracts, and the rule that unresolved catalogue entries must never become playable URLs. The implementation does **not** add a native MPEG-TS backend, an IPTV proxy, a CORS relay, or changes to the verified Web HLS playback engine.

The service boundaries follow Flutter’s documented separation between services and repositories, with well-defined inputs and outputs for reuse and testability [1]. Asynchronous operations use Dart `Future`/`async` semantics and preserve typed error propagation at the application boundary [2]. The Web artifact gate follows Flutter’s documented `flutter build web` release workflow and `/build/web` output contract [3].

## Architecture overview

The control plane remains layered as **domain → application → infrastructure → presentation**. Canonical domain models contain provider-neutral identities and metadata. Application services own lifecycle, cache, generation, cancellation, capability, and error policies. Infrastructure adapters own HTTP, Xtream, M3U, MAG, XMLTV, Drift, secure storage, and playback seams. Presentation consumes application state and does not inspect media-protocol URL prefixes.

| Boundary | Wave 1 implementation | Evidence status |
|---|---|---|
| Provider lifecycle | `ProviderConnectionManager` with serialized per-provider operations, generation guards, cancellation, activation/deactivation, replacement, removal, refresh, health, and reconnect transitions | Deterministic tests and analyzer pass |
| HTTP transport | `SafeHttpTransport` with GET/POST, timeout, cancellation, redirect policy, bounded retry/backoff, response-size limits, request IDs, status classes, and header sanitization | Deterministic MockClient tests pass |
| Xtream | Existing typed adapter extended with `getVodInfo` → `get_vod_info` and `getSimpleDataTable` → `get_simple_data_table`; resolved streams remain distinct from catalogue placeholders | Synthetic transport tests pass |
| M3U | Attribute normalization for `tvg-url`, `tvg-country`, `tvg-language`, `radio`, `catchup`, and `catchup-source`; UTF-8 BOM handling retained | Parser tests pass |
| Catalogue | Provider-scoped `CatalogueService` for load, refresh, invalidate, cache, search, filtering, categories, pagination, lazy loading, and stale-result rejection | Deterministic service tests pass |
| EPG | Provider-independent `EpgService` with Xtream-style injected loader, XMLTV factory, M3U `tvg-url` factory, cache, mapping, current/next queries, invalidation, and stale refresh protection | Deterministic tests pass |
| Catch-up/timeshift | `CatchupCapability`, `CatchupRequest`, `TimeshiftRequest`, `ArchiveStreamRequest`, and capability service with explicit not-verified/unsupported states | Deterministic validation tests pass |
| Stream resolution | `Stream.url` is nullable; `Stream.unresolved()` represents catalogue state; resolver and playback engines reject unresolved streams | Analyzer, full tests, and placeholder scan pass |
| Persistence boundary | Existing Drift and secure-storage ports remain provider-scoped; Wave 1 catalogue and EPG services do not leak storage or UI concerns | Existing persistence tests plus local quality gate pass |

## Provider connection lifecycle

`ProviderConnectionManager` is the single application-level owner of provider lifecycle state. It serializes operations per provider, increments a generation for each operation, cancels superseded work, and rejects stale results before mutating the snapshot. The implemented states are `DISCONNECTED`, `CONNECTING`, `AUTHENTICATING`, `AUTHENTICATED`, `LOADING`, `READY`, `DEGRADED`, `RECONNECTING`, `AUTH_FAILED`, `NETWORK_ERROR`, and `EXPIRED`.

The deterministic suite covers connect, authenticate, load, refresh, health check, reconnect, disconnect, activate, deactivate, replace, remove, concurrent serialization, stale-generation cancellation, and provider-service integration. No real provider credential or unauthorized service was used.

## Safe HTTP transport

`SafeHttpTransport` centralizes the control-plane HTTP policy. It accepts explicit method, URI, headers, body, timeout, response-size, retry, redirect, and cancellation parameters. Only the approved transport headers are forwarded; authorization and arbitrary sensitive headers are excluded, newline characters are removed, and failures expose a request ID plus a sanitized classification rather than raw backend text.

The test suite verifies successful GET and POST operations, request ID generation, header redaction, redirect non-following, transient 5xx retry, maximum retry behavior, non-retry of 401/403, timeout classification, cancellation, and response handling. The transport is not an IPTV proxy and does not forward credentials or arbitrary stream traffic.

## Xtream and M3U normalization

The Xtream adapter preserves the existing provider protocol boundary and now exposes typed map responses for VOD information and simple data-table actions. IDs are normalized only at the request boundary; credentials remain in the request builder and are not copied into resolved-stream metadata or diagnostics.

The M3U parser continues to treat M3U as a playlist/container format, not as an HLS media protocol. Each entry is mapped independently into canonical channel and stream models. `tvg-url` is normalized to `Channel.tvgUrl`/`epgUrl`, `radio` to `isRadio`, locale fields to `tvgCountry` and `tvgLanguage`, and catch-up fields to `catchup` and `catchupSource`. UTF-8 input with a leading BOM is accepted. Unsupported or invalid stream schemes remain rejected at the source boundary.

## Catalogue and persistence boundary

`CatalogueService` keys every snapshot and generation by provider identity. It supports category, live, VOD, Series, and EPG loads; refresh and invalidation; cache inspection; search; predicate filtering; category filtering; pagination; and lazy page loading. A result is accepted only if its generation and active provider still match. Provider switching clears stale catalogue state rather than allowing cross-provider data leakage.

Persistence remains behind the existing `PersistenceStore`, Drift, credential-store, and session-store contracts. This milestone does not claim that catalogue cache contents are durable across every platform or browser reload; the existing Web SQLite/WASM asset and runtime evidence is retained separately from the control-plane tests.

## EPG service

`EpgService` is provider-independent and receives an injected source loader. The source kind is explicit for Xtream, XMLTV, M3U `tvg-url`, or custom loaders. It exposes `refresh()`, `invalidate()`, `cache()`, `channelMapping()`, `currentProgramme()`, and `nextProgramme()`. Refresh generation protects against a late response overwriting newer data, and all time comparisons normalize to UTC.

XMLTV loading retains its existing explicit local-file boundary. M3U `tvg-url` support is a normalized source contract; it does not create a network relay or bypass the source loader’s security policy. Xtream EPG remains supplied by the provider adapter’s typed `getEpg` contract.

## Catch-up and timeshift contracts

Catch-up and timeshift are control-plane contracts only. A provider defaults to `notVerified`, and archive request creation rejects unsupported or not-verified providers and invalid time windows. A supported capability produces an `ArchiveStreamRequest` in `resolving` state. No archive URL, recording backend, or playback claim is created by this milestone.

## Resolved-stream and placeholder boundary

Catalogue entries from Xtream and MAG are represented using `Stream.unresolved()` rather than `https://unresolved.invalid/...` placeholders. M3U catalogue entries retain their actual parsed source URLs, while provider-resolved Xtream, MAG, and M3U playback requests produce a validated non-null URL and `ResolvedStream` metadata. `ResolvedStreamResolver`, `MediaKitPlaybackEngine`, `WebHlsPlaybackEngine`, and the M3U adapter reject unresolved streams before opening or classifying playback.

A production scan of `lib/` after implementation found no `unresolved.invalid` reference. This is a static boundary check; it does not claim that a provider’s remote URL is reachable or playable.

## Security and non-claims

The implementation preserves the no-proxy boundary: no arbitrary IPTV proxy, credential-forwarding proxy, SSRF-prone stream proxy, or open CORS relay was added. Credentials are not stored in URLs, `ResolvedStream`, catalogue snapshots, or diagnostics. MAG remains evidence-bounded and production compatibility remains unverified. Web RTSP, RTMP, RTP, UDP, and SRT remain explicitly unavailable rather than being reported as generic playback failures. Native media runtime, device smoke, browser persistence input, signing, notarization, and production release remain separate gates.

## Local verification

| Command | Result |
|---|---|
| `dart format --output=none --set-exit-if-changed lib test` | PASS; 76 files, no changes |
| `flutter analyze` | PASS; no issues found |
| `flutter test` | PASS; **112 tests** |
| `flutter build web --release` | PASS; non-empty `build/web` including `main.dart.js`, `sqlite3.wasm`, and `drift_worker.js` |
| `python3 -m json.tool MIGRATION_STATUS.json` | PASS before final documentation update |
| `python3 -m json.tool AI_TEAM_STATUS.json` | PASS before final documentation update |
| `python3 -m json.tool docs/evidence/EVIDENCE_MANIFEST.json` | PASS before final documentation update |
| `git diff --check` | PASS |
| `grep -RIn 'unresolved\\.invalid' lib` | PASS; no production match |

## Final hosted verification

The implementation checkpoint `d1664b5c` was verified first. A later documentation checkpoint `fb4e3ef` failed only at hosted Dart formatting because the sandbox reset restored four Dart files with noncanonical formatting. The formatter-only repair checkpoint `b925c42ed558495974df64ce74d63488fbed57ab` was then pushed and is the final hosted checkpoint waited on and inspected.

| Workflow or job | ID | Result |
|---|---:|---|
| Flutter CI | [32293709969](https://github.com/SamoTech/samo-iptv-player/actions/runs/32293709969) | SUCCESS |
| Security | [32293709988](https://github.com/SamoTech/samo-iptv-player/actions/runs/32293709988) | SUCCESS |
| Build Matrix | [32293709947](https://github.com/SamoTech/samo-iptv-player/actions/runs/32293709947) | SUCCESS |
| Windows release build | `96200101081` | SUCCESS |
| iOS unsigned validation build | `96200101185` | SUCCESS |
| Linux release build | `96200101280` | SUCCESS |
| Android and Web release builds | `96200101290` | SUCCESS |
| macOS release build | `96200101555` | SUCCESS |
| Validate hosted artifacts and checksums | `96203969797` | SUCCESS |
| Vercel Flutter Web validation and health (push) | [32293710014](https://github.com/SamoTech/samo-iptv-player/actions/runs/32293710014) | SUCCESS; deployment verification job skipped |
| Vercel deployment verification (repository dispatch) | [32293995561](https://github.com/SamoTech/samo-iptv-player/actions/runs/32293995561) | SUCCESS; verification job `96200993938` SUCCESS |

The final formatter-repair checkpoint produced the following terminal hosted results:

| Final checkpoint workflow or job | ID | Result |
|---|---:|---|
| Flutter CI | [32323919185](https://github.com/SamoTech/samo-iptv-player/actions/runs/32323919185) | SUCCESS; formatting, analyzer, tests, generated-code, dependency, and secret checks |
| Security | [32323919147](https://github.com/SamoTech/samo-iptv-player/actions/runs/32323919147) | SUCCESS |
| Build Matrix | [32323919149](https://github.com/SamoTech/samo-iptv-player/actions/runs/32323919149) | SUCCESS |
| Android/Web release builds | `96291241658` | SUCCESS |
| Linux release build | `96291241560` | SUCCESS |
| Windows release build | `96291241692` | SUCCESS |
| macOS release build | `96291241678` | SUCCESS |
| iOS unsigned validation build | `96291241700` | SUCCESS |
| Validate hosted artifacts and checksums | `96292256054` | SUCCESS |
| Vercel Flutter Web validation and health | [32323919218](https://github.com/SamoTech/samo-iptv-player/actions/runs/32323919218) | SUCCESS; source validation passed and actual-deployment check was skipped |

Hosted build success verifies compilation and artifact integrity. It does not promote the public Vercel deployment to a production release, and it does not establish native decoded-frame playback, device smoke, secure-storage runtime canaries, universal HLS, or authorized production provider compatibility.

## Known limitations and blocked external tests

The remaining blockers are external or intentionally evidence-bounded. No authorized real Xtream or MAG credentials were available, so remote provider authentication, catalogue, EPG, archive, and playback tests were not run. Native runtime/device tests require target runners and controlled media fixtures; hosted builds are not runtime or device evidence. Web browser provider creation/reload persistence remains blocked by the available Flutter input harness and lack of authorized credentials. Catch-up/timeshift remains not verified by provider. Signing, notarization, store packaging, and public production release were not requested and remain unclaimed.

The Wave 1 milestone is therefore **green for the control plane and hosted code/build/security gates**, while the overall migration remains **in progress** until the separately tracked runtime, device, release, and final parity requirements are satisfied.

## References

[1]: https://docs.flutter.dev/app-architecture/guide "Flutter guide to app architecture"
[2]: https://dart.dev/libraries/async/async-await "Dart asynchronous programming: futures, async, and await"
[3]: https://docs.flutter.dev/deployment/web "Flutter build and release a web app"
[4]: https://github.com/SamoTech/samo-iptv-player/actions "SamoTech IPTV Player GitHub Actions"
