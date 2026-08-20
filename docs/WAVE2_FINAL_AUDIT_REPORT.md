# Wave 2 — Media Control Plane Final Audit Report

**Project:** SamoTech IPTV Player  
**Specification:** attached `pasted_content.txt`, treated as authoritative  
**Baseline:** `46cde4d`  
**Wave 2 implementation commit:** `395885b62eb5916e8b81ba2b60b07754b2cafddd`  
**Final hosted verification checkpoint:** `d8591b0ce26cabec8f58e86f97736e68c5e81da3`  
**Final hosted evidence/status commit:** `3b1d66c35691679f5639e83013a745e7603cb9bd`  
**Audit artifact:** `docs/WAVE2_FINAL_AUDIT_REPORT.md`  
**Overall status:** **Wave 2 media-control-plane contracts locally verified and hosted code/build/security gates green; native runtime, device, decoded-frame, audio, performance, signing, and release requirements remain open or externally blocked.**

## 1. Completed tasks

The attached specification was read completely and converted into the dependency-ordered execution plan in [`docs/WAVE2_EXECUTION_TODO.md`](WAVE2_EXECUTION_TODO.md). The plan preserved the Wave 1 control-plane milestone, kept the verified Web HLS engine unchanged, and separated implementation acceptance from platform/runtime acceptance.

The following Wave 2 tasks were implemented and verified at the contract or deterministic-test boundary:

| Task | Completed scope | Evidence |
|---|---|---|
| W2-01 | Wave 1 baseline freeze, repository inspection, engineering-role mapping, and official media_kit/Flutter/hls.js research | `docs/evidence/wave2-official-research.md` |
| W2-02 | Single lifecycle-owning backend-neutral `PlaybackSession` with typed resolving/opening/buffering/playing/paused/seeking/stopping/stopped/error/recovering/disposed states | `lib/infrastructure/playback_session_base.dart` |
| W2-03 | Preserved provider-to-resolved-stream-to-capability-to-backend-to-session architecture; no presentation protocol branches or raw URL routing | `docs/evidence/wave2-architecture-audit.md` |
| W2-04 | media_kit capability audit with explicit documented, verified, not-verified, unsupported, and externally blocked classifications | `docs/evidence/media-kit-runtime-capability.md` |
| W2-05 | Backend-neutral video/audio/subtitle track metadata and media_kit track inventory mapping | `lib/application/playback_tracks.dart`, `lib/infrastructure/media_kit_playback.dart` |
| W2-06 | Runtime buffer, track, recovery, metadata, diagnostics, and sanitized event contracts | `lib/application/playback_runtime.dart`, `lib/application/playback_contract.dart` |
| W2-07 | Explicit buffering state and bounded categorized recovery; codec/unsupported/auth/provider failures are not retried as transient failures | `PlaybackRecoveryPolicy`, `wave2_playback_session_test.dart` |
| W2-08 | Generation-safe channel switching, stale-operation protection, serialized operations, terminal disposal, and deterministic ten-change final-channel authority | `lib/infrastructure/playback_session_base.dart`, `test/wave2_playback_session_test.dart` |
| W2-09 | Typed provider-to-playback launch boundary through `PlaybackLaunchService`; existing Live/VOD/Series/EPG/catch-up/history services remain provider/application-owned | `lib/application/playback_launch_service.dart`, parity/Todo reconciliation |
| W2-10 | Bounded controlled Web HLS evidence preserved through the existing hls.js 1.7.0/MSE engine; no Web HLS engine rewrite | `docs/evidence/runtime-playback/hls-web-7c58c8f-controlled-hls-clean-2026-08-19.md` |
| W2-14/W2-15 | Capability-gated track selection, audio-track boundary, volume/mute restoration, and explicit target-audio evidence limitation | `PlaybackTrackEngine`, `wave2_playback_session_test.dart` |
| W2-19/W2-20 | Architecture/security scans and reconciliation of README, parity, migration Todo, status JSON, AI-team status, evidence manifest, backend decision, and Wave 2 evidence | `docs/evidence/wave2-architecture-audit.md`, machine-readable status files |
| W2-21 | Local gate, final checkpoint push, hosted workflows, artifact validation, and Vercel validations completed successfully | Hosted records listed below |

No task introduced an IPTV proxy, open CORS relay, credential-forwarding relay, SSRF endpoint, MPEG-TS conversion path, native MPEG-TS backend, speculative provider compatibility, or universal codec/platform claim. `docs/FINAL_AUDIT_REPORT.md` was not modified.

## 2. Verification results

### Local verification

The official Flutter 3.47.0/Dart 3.13.0 SDK was restored from the Flutter stable archive after the sandbox reset removed the earlier local SDK. The following final local quality gate passed after the Wave 2 implementation and documentation reconciliation:

```bash
/home/ubuntu/flutter/bin/dart format --output=none --set-exit-if-changed lib test
/home/ubuntu/flutter/bin/flutter analyze
/home/ubuntu/flutter/bin/flutter test
/home/ubuntu/flutter/bin/flutter build web --release
python3 -m json.tool MIGRATION_STATUS.json >/dev/null
python3 -m json.tool AI_TEAM_STATUS.json >/dev/null
python3 -m json.tool docs/evidence/EVIDENCE_MANIFEST.json >/dev/null
bash -n scripts/validate_artifacts.sh scripts/vercel_build.sh
python3 scripts/validate_repository_automation.py
git diff --check
```

| Check | Result |
|---|---|
| Dart formatting | PASS; no changes required by the final gate |
| Flutter analyzer | PASS; no issues found |
| Full Flutter tests | PASS; **119 tests** |
| Focused Wave 2 session tests | PASS; lifecycle, buffering, recovery, tracks, mute, disposal, stale generation, rapid zap, and live-history cases |
| Web release build | PASS; `build/web` generated successfully |
| Workflow validation | PASS; five workflow files validated |
| JSON status and manifest validation | PASS |
| `unresolved.invalid` production scan | PASS; no production placeholder URL |
| Git whitespace check | PASS |
| Protected audit check | PASS; `docs/FINAL_AUDIT_REPORT.md` unchanged |

The acceptance boundary remains strict: compilation, HTTP status, manifest parsing, segment bytes, ffprobe output, backend opening, or buffering are not decoded-playback acceptance.

### Hosted verification for the final checkpoint

All records below were queried by exact head SHA `d8591b0`; intermediate pushes were not used as acceptance checkpoints.

| Hosted workflow or dependent job | ID | Result |
|---|---:|---|
| Flutter CI | `32327846704` | Success |
| Security | `32327846689` | Success |
| Flutter Build Matrix | `32327846691` | Success |
| Hosted artifact validation and checksums | `96303778817` | Success |
| Vercel source validation | `32327846701` | Success |
| Vercel deployment-health callback | `32327968180` | Success |
| Vercel deployment-health callback | `32328158669` | Success |

The Build Matrix completed its Android, iOS, Windows, macOS, Linux, and Web artifact jobs and the dependent artifact validator. These results establish hosted build, automation, security, artifact, and deployment-health status only; they do not establish native decoded frames, audio initialization, device runtime, signing, notarization, or release readiness.

## 3. Changes made

The implementation changes added a lifecycle owner around existing backend-neutral and platform-specific playback components. `PlaybackSession` now serializes operations, owns generation state, rejects stale changes, exposes typed lifecycle status, retains active media identity, maps runtime events, handles buffering and bounded recovery, and reaches a terminal disposed state. The existing `PlaybackController` API and the verified Web HLS engine were preserved rather than duplicated or rewritten.

Runtime contracts now include backend-neutral track inventories and optional selection, buffer observations, categorized recovery reasons, codec/container/track metadata, mute restoration, and a typed `PlaybackLaunchService` that rejects provider results without a validated `ResolvedStream`. The media_kit adapter maps its official `Tracks` API into the neutral model and exposes only capability-backed selection methods.

The repository gained focused deterministic coverage in `test/wave2_playback_session_test.dart`. Documentation and governance files were reconciled in `README.md`, `docs/WAVE2_EXECUTION_TODO.md`, `docs/FLUTTER_MIGRATION_TODO.md`, `docs/FLUTTER_FEATURE_PARITY_MATRIX.md`, `docs/PLAYBACK_BACKEND_DECISION.md`, `MIGRATION_STATUS.json`, `AI_TEAM_STATUS.json`, and `docs/evidence/EVIDENCE_MANIFEST.json`. New evidence files are `docs/evidence/wave2-official-research.md`, `docs/evidence/media-kit-runtime-capability.md`, `docs/evidence/wave2-architecture-audit.md`, and `docs/evidence/wave2-media-control-plane.md`.

## 4. Blocked items and exact reasons

| Item | Status | Exact reason and required evidence |
|---|---|---|
| Native HLS on Android | BLOCKED_EXTERNAL | No authorized Android runtime/device fixture in the current boundary. Hosted Android compilation is not decoded-frame evidence. |
| Native HLS on iOS | BLOCKED_EXTERNAL | Requires a macOS runner/device, Apple toolchain, signing/runtime setup, and authorized fixture. |
| Native HLS on Windows/macOS/Linux | BLOCKED_EXTERNAL | Requires target runtime/device/runner and decoded-frame observation; the Linux sandbox lacks the complete native desktop runtime prerequisites. |
| Direct MPEG-TS decoded playback | BLOCKED_EXTERNAL | The controlled fixture has transport/provider/ffprobe evidence, but direct Web MPEG-TS has no selected backend and native target execution is unavailable. No MPEG-TS backend or HLS conversion was added. |
| Target audio initialization | NOT_VERIFIED | Track-selection and mute contracts are deterministic; actual audio-track initialization must be observed on each target with an authorized fixture. |
| Subtitle format acceptance | NOT_VERIFIED | Backend-neutral subtitle selection exists, but SRT/ASS/SSA/VTT target acceptance requires runtime fixtures and surface evidence. |
| Provider-backed HLS and production MAG | BLOCKED_EXTERNAL | No real credentials or authorized provider portal trace is available. External 403/geo/provider behavior must not be generalized. |
| Per-platform runtime matrix | BLOCKED_EXTERNAL | Hosted builds succeeded, but build, launch, demux, decoder, decoded frame, audio, controls, disposal, and release must be recorded separately by platform. |
| Performance measurements | BLOCKED_EXTERNAL | Startup-to-first-frame, buffering/recovery, CPU, memory, GPU, throughput, catalogue, search, and database measurements require valid application-generated runtime frames. |
| Web credentialed persistence/browser input | BLOCKED_EXTERNAL | The available browser boundary did not provide an authorized provider input/reload session for a truthful persistence claim. |
| Signing, notarization, store/release publication | BLOCKED_EXTERNAL | Credentials and platform release environments are not available; no public production release was made. |

These are prerequisite boundaries, not hidden failures. No unsupported result was relabeled as playback failure or platform support.

## 5. Remaining actions

The next execution wave must use authorized or synthetic controlled fixtures and target runners to complete native HLS and MPEG-TS runtime observations, audio initialization, subtitle acceptance, surface/lifecycle disposal, per-platform runtime matrices, and performance measurements. The implementation must continue to keep Web, Android, iOS, Windows, macOS, and Linux results separate.

After valid target runtime evidence exists, the project can evaluate provider-backed M3U/Xtream chains, bounded MAG/Stalker traces, browser persistence input, signing, release manifests, and distribution readiness. The final migration audit must remain the last milestone; no universal IPTV/HLS/codec/platform or production-release claim should be made before those dependencies are satisfied.

## 6. Final status

**Wave 2 is complete at the media-control-plane contract, deterministic-test, documentation, hosted build/security, artifact, and Vercel validation boundaries.** The repository is not migration-complete and is not release-ready. Native decoded playback, target audio, device runtime, direct MPEG-TS playback, performance, signing, and production-provider evidence remain explicitly `NOT_VERIFIED` or `BLOCKED_EXTERNAL`.

The final Wave 2 hosted evidence/status commit is `3b1d66c35691679f5639e83013a745e7603cb9bd`. The final audit report is this file; the historical `docs/FINAL_AUDIT_REPORT.md` remains protected and unchanged.

## 7. References

[1]: https://docs.flutter.dev/deployment/web "Flutter Web deployment documentation"
[2]: https://pub.dev/documentation/media_kit/latest/media_kit/Player-class.html "media_kit Player API reference"
[3]: https://github.com/media-kit/media-kit "Official media_kit repository"
[4]: https://github.com/video-dev/hls.js/blob/master/docs/API.md "Official hls.js API documentation"
[5]: https://dart.dev/libraries/async/async-await "Dart asynchronous programming guidance"
