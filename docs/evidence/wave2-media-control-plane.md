# Wave 2 — Media Control Plane Evidence

**Specification:** attached Wave 2 Master Execution Prompt in `pasted_content.txt`  
**Baseline:** `46cde4d`  
**Implementation checkpoint:** `395885b62eb5916e8b81ba2b60b07754b2cafddd`
**Scope:** control-plane and runtime-contract work only; no production release

## Objective

Wave 2 closes the backend-neutral media control plane around the existing provider and protocol architecture. The implementation preserves the verified Web HLS path, gives one lifecycle owner to each playback session, records sanitized runtime observations, and refuses to turn metadata or buffering into decoded-playback claims.

## Architecture

The application path remains:

> `ProviderAdapter → ResolvedStream → CapabilityResolver → BackendSelector → PlaybackSession → PlaybackBackend`

`PlaybackLaunchService` now validates provider resolution before a session is constructed. `PlaybackSession` owns serialized lifecycle operations, generation-safe stream switching, terminal disposal, state callbacks, buffering/recovery transitions, mute restoration, and capability-gated track selection. `PlayerScreen` drives session operations and does not inspect protocols or raw stream URLs.

## Implemented contracts

| Area | Implementation | Verification | Status |
|---|---|---|---|
| Session lifecycle | `PlaybackSession` and `PlaybackSessionStatus` with resolving/opening/buffering/playing/paused/seeking/stopping/stopped/error/recovering/disposed states | `test/wave2_playback_session_test.dart`; analyzer and focused tests | DONE, runtime target evidence pending |
| Session metadata | Provider/content/stream IDs, resolved protocol/container/codecs, live flag, seek capability, diagnostics, frame count, buffer state, recovery count | State assertions and runtime event mapping | DONE, runtime target evidence pending |
| Serialized operations | Queue tail captures previous operation; failed operations do not block recovery or zap | Rapid-switch deterministic tests | DONE |
| Generation safety | Superseded switches become safe no-ops after stale checks; final stream remains authoritative | Ten rapid changes and blocked-open test | DONE |
| Buffering/recovery | `PlaybackBufferState`, categorized `PlaybackRecoveryPolicy`, transient-only retry policy | Buffer transitions and unsupported-codec rejection tests | DONE, runtime target evidence pending |
| Tracks | Backend-neutral `PlaybackTrack`/`PlaybackTrackSet`; optional `PlaybackTrackEngine`; media_kit inventory mapping and selection | Focused fake-backend track-selection test; analyzer | DONE, target runtime evidence pending |
| Audio controls | Volume, mute, prior-volume restoration, audio-track selection boundary | Focused mute/track tests | PARTIAL, audio initialization evidence pending |
| Launch boundary | `PlaybackLaunchService` accepts typed `PlaybackRequest` and rejects unresolved provider results | Analyzer and full suite | DONE |
| Security boundary | No raw URL routing in presentation, no placeholder URLs, no proxy/relay/credential-forwarding path | Static scans and architecture evidence | DONE |

## Web HLS boundary

The existing `WebHlsPlaybackEngine` was not modified. The controlled hls.js 1.7.0/MSE path remains the evidence-justified Web HLS backend for the bounded local fixture, with 19 application-observed decoded frames at 320×180. This does not establish provider-backed HLS, arbitrary codecs, autoplay, credentialed external HLS, or universal browser support.

## Native and MPEG-TS boundaries

`MediaKitPlaybackEngine` remains the native backend candidate and now maps the official media_kit `Tracks` API into backend-neutral track metadata. Native HLS, native MPEG-TS, target audio initialization, hardware acceleration, and target-specific decoded frames remain **BLOCKED_EXTERNAL** in the current sandbox because Android/iOS/Windows/macOS/Linux runtime/device prerequisites and authorized fixtures are unavailable. No MPEG-TS backend, HLS conversion, IPTV proxy, CORS relay, or credential-forwarding proxy was added.

Direct Web RTSP, RTMP, RTP, UDP, SRT, and MPEG-TS remain explicitly unavailable or not verified. Provider protocols remain distinct from media protocols.

## Deterministic verification

The following commands passed during this execution after restoring the official Flutter 3.47.0 stable SDK and resolving dependencies:

```bash
/home/ubuntu/flutter/bin/flutter analyze
/home/ubuntu/flutter/bin/flutter test test/wave2_playback_session_test.dart
/home/ubuntu/flutter/bin/flutter test
```

Results: analyzer clean; focused Wave 2 session tests passed; full suite passed with **119 tests**. The focused suite covers lifecycle, buffering, bounded recovery, stale-generation protection, ten rapid channel changes, track selection, mute restoration, disposal terminality, and live-history exclusion.

The local Web release build and complete post-documentation quality gate remain a later checkpoint after the remaining Wave 2 documentation/status reconciliation is applied. Hosted workflow results must be collected only for the final Wave 2 checkpoint commit.

## Official research

Official media_kit and Flutter guidance is recorded in `docs/evidence/wave2-official-research.md`. The media_kit capability classifications are recorded in `docs/evidence/media-kit-runtime-capability.md`. The hls.js API documents categorized fatal errors and bounded `recoverMediaError()` recovery; the Web engine remains unchanged and no unbounded recovery loop is introduced.

## Known limitations and blocked items

The following are not claimed complete: authorized native HLS runtime, direct MPEG-TS decoded frames, per-platform Android/iOS/Windows/macOS/Linux runtime matrices, target audio initialization, subtitle-format acceptance, device controls, performance measurements, production provider persistence in browser sessions, signing, release packaging, and production deployment. These require external target runners, devices, authorized fixtures, or credentials and are recorded as `BLOCKED_EXTERNAL` or `NOT_VERIFIED`, not as failures of unrelated layers.

`FINAL_AUDIT_REPORT.md` remains untouched and is reserved for the final migration milestone.

## Final hosted checkpoint

The final hosted verification for implementation checkpoint `d8591b0ce26cabec8f58e86f97736e68c5e81da3` completed successfully. All runs below were queried by exact head SHA; no intermediate push was used as the acceptance checkpoint.

| Workflow or dependent job | ID | Result |
|---|---:|---|
| Flutter CI | `32327846704` | Success |
| Security | `32327846689` | Success |
| Flutter Build Matrix | `32327846691` | Success |
| Hosted artifact validation job | `96303778817` | Success |
| Vercel source validation | `32327846701` | Success |
| Vercel deployment-health callback | `32327968180` | Success |
| Vercel deployment-health callback | `32328158669` | Success |

The Build Matrix run completed all target jobs and its dependent artifact validation. These are hosted build, security, artifact, and deployment-health results; they do not upgrade native decoded-frame, audio, device, signing, or release claims.
