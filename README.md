# Samo IPTV Player

[![License](https://img.shields.io/github/license/SamoTech/samo-iptv-player)](https://github.com/SamoTech/samo-iptv-player/blob/main/LICENSE) [![Last commit](https://img.shields.io/github/last-commit/SamoTech/samo-iptv-player)](https://github.com/SamoTech/samo-iptv-player/commits/main) [![Vercel Web validation](https://github.com/SamoTech/samo-iptv-player/actions/workflows/vercel-deploy.yml/badge.svg)](https://github.com/SamoTech/samo-iptv-player/actions/workflows/vercel-deploy.yml) [![Commit activity](https://img.shields.io/github/commit-activity/t/SamoTech/samo-iptv-player)](https://github.com/SamoTech/samo-iptv-player/graphs/commit-activity) [![Stars](https://img.shields.io/github/stars/SamoTech/samo-iptv-player)](https://github.com/SamoTech/samo-iptv-player/stargazers) [![Forks](https://img.shields.io/github/forks/SamoTech/samo-iptv-player)](https://github.com/SamoTech/samo-iptv-player/network/members) [![Issues](https://img.shields.io/github/issues/SamoTech/samo-iptv-player)](https://github.com/SamoTech/samo-iptv-player/issues) [![Pull requests](https://img.shields.io/github/issues-pr/SamoTech/samo-iptv-player)](https://github.com/SamoTech/samo-iptv-player/pulls)

> A provider-agnostic, cross-platform IPTV application migration from the original Python/PySide6/libVLC product to Flutter/Dart.

## Current status

This repository is the active Flutter migration target. The original Python implementation remains the behavioral reference and has not been removed. The current implementation is an evidence-bounded application milestone, not a completed product migration or release-ready player.

| Area | Current status |
|---|---|
| Flutter toolchain | Flutter 3.47.0 stable / Dart 3.13.0 |
| Generated targets | Android, iOS, Windows, macOS, Linux, Web |
| Architecture | Feature-first Clean Architecture with Riverpod state/dependency management |
| Provider application layer | Non-destructive registration, switching, deactivation, atomic identity update/re-authentication, refresh, health, capabilities, provider-scoped catalogue loads, category filtering, details navigation, library/history controllers, local search, typed playback-history persistence hooks, and stale-result guards verified in synthetic tests |
| IPTV protocol foundation | M3U/M3U8/HLS parsing, Xtream typed mappings, evidence-bounded MAG/Stalker, and bounded XMLTV parsing verified with deterministic fixtures |
| Storage/security foundation | Drift persistence adapter, secure-storage adapter, safe logging redaction, and security canaries verified at their documented boundaries |
| Playback foundation | `ResolvedStream` → protocol detector → capability resolver → backend selector → lifecycle-owning `PlaybackSession` → `PlaybackEngine` flow, provider-aware M3U/Xtream/MAG resolution, typed health diagnostics, backend-neutral track/buffer/recovery contracts, native media_kit candidate, and controlled Web MP4 plus controlled Web HLS decoded-frame evidence; direct Web MPEG-TS and native target runtime remain unverified |
| Responsive shell | Material 3 wide NavigationRail/narrow NavigationBar shell for Live TV, Movies, Series, EPG, Favorites, History, and Settings; provider manager, Smart Import, provider-backed catalogue loading, category filters, movie/series details, favorite toggles, provider-scoped library/history surfaces, provider-backed EPG current/next context, and the media_kit player surface are integrated; full EPG refresh/cache and native lifecycle evidence remain incomplete |
| Verified locally | Formatting, `flutter analyze`, 119 Flutter tests, Wave 2 PlaybackSession lifecycle/rapid-zap/track/mute/recovery tests, controlled HLS application decoded frames, direct MPEG-TS fixture/provider integration, Web release/bootstrap with Drift assets and deployment headers, local Web shell startup, workflow structure, artifact validator, JSON status, bounded iptv-org validation, and diff checks pass for the recorded runtime checkpoint; see `docs/evidence/wave2-media-control-plane.md`, `docs/evidence/runtime-playback/`, `docs/evidence/protocol-platform-status.md`, and `docs/evidence/PLAYBACK_PROTOCOL_MATRIX.md` |
| Hosted CI state | Prior hosted-green evidence is preserved; intermediate pushes are not workflow-wait checkpoints, and the final Todo-list commit will wait for and inspect all required workflows |
| Platform claims | Prior hosted builds passed all six target jobs and artifact validation, but runtime, device, signing, and release verification remain unverified; see `docs/evidence/DEVICE_SMOKE_MATRIX.md` |
| Not yet complete | Production/provider-backed HLS, direct Web MPEG-TS decoded frames, native protocol runtime/device evidence, application performance metrics, final parity closure, signing, and release; Web RTSP/RTMP/RTP/UDP/SRT remain explicitly unsupported rather than failed |

## Web app — test now

The active architecture is a Vercel Git-linked development/test runtime. A GitHub push triggers Vercel’s automatic deployment from the repository; Vercel runs the pinned Flutter source build through `scripts/vercel_build.sh`, serves `build/web` with `vercel.json` security headers and SPA routing, and emits a deployment-success callback for the automatic HTTP/asset/SPA health check. The verified development URL is [`https://samo-iptv-player.vercel.app`](https://samo-iptv-player.vercel.app); it is backed by deployment `dpl_8hGBmGzVUfQqyse1Ker84gAX18Hj` from commit `116f65a`. The URL is a development/test runtime for phone-browser testing and HLS investigation, **not a production release**. HTTP/static/SPA health passed; browser startup and Settings/Diagnostics/Provider Manager/Smart Import rendering passed with the input/persistence/HLS boundaries documented separately. See [`docs/WEB_DEPLOYMENT_DECISION.md`](docs/WEB_DEPLOYMENT_DECISION.md), [`docs/evidence/vercel-official-research.md`](docs/evidence/vercel-official-research.md), [`docs/evidence/web-deployment/116f65ac436949522805470c9fbf61e5ab709913.md`](docs/evidence/web-deployment/116f65ac436949522805470c9fbf61e5ab709913.md), and [`docs/FLUTTER_MIGRATION_TODO.md`](docs/FLUTTER_MIGRATION_TODO.md). The former Cloudflare workflow remains preserved under [`docs/evidence/historical/cloudflare/flutter-web-deploy-cloudflare.yml`](docs/evidence/historical/cloudflare/flutter-web-deploy-cloudflare.yml) as superseded historical evidence.

## HLS investigation status

HLS is **verified only for the controlled Web fixture**. Deterministic M3U8 parser coverage and safe error classification are verified, and `WebHlsPlaybackEngine` now produces application decoded frames through vendored hls.js 1.7.0/MSE (`19` frames at `320×180`) after the media_kit Web gap was demonstrated. This does not certify production/provider-backed HLS, arbitrary codecs, authentication, or native HLS. External iptv-org failures are treated as endpoint/provider or geo-blocking observations rather than proof of a global application defect. See [`docs/evidence/runtime-playback/hls-web-7c58c8f-controlled-hls-clean-2026-08-19.md`](docs/evidence/runtime-playback/hls-web-7c58c8f-controlled-hls-clean-2026-08-19.md), [`docs/evidence/HLS_COMPATIBILITY_MATRIX.md`](docs/evidence/HLS_COMPATIBILITY_MATRIX.md), [`docs/evidence/HLS_PLATFORM_MATRIX.md`](docs/evidence/HLS_PLATFORM_MATRIX.md), and [`docs/PLAYBACK_BACKEND_DECISION.md`](docs/PLAYBACK_BACKEND_DECISION.md).

## Protocol-aware playback boundary

Playback is now classified before backend selection. The provider adapter resolves a stream, `ResolvedStream` records safe stream metadata, `StreamProtocolDetector` identifies the actual media protocol, `PlaybackCapabilityResolver` classifies platform capability, `PlaybackBackendSelector` chooses an evidence-backed backend outcome, and only then does the existing `PlaybackEngine` receive the media. Widgets do not inspect URL prefixes or implement protocol branches.

M3U is a playlist/container and is not treated as HLS. Xtream and MAG/Stalker are provider/control-plane protocols; the resolved stream is classified independently. Web RTSP, RTMP, RTP, UDP, and SRT return an explicit unavailable-platform outcome without a proxy. A transport response, manifest parse, segment download, or ffprobe result is not a decoded-frame claim.

The current protocol matrix and limitations are maintained in [`docs/evidence/PLAYBACK_PROTOCOL_MATRIX.md`](docs/evidence/PLAYBACK_PROTOCOL_MATRIX.md), with fixture evidence in [`docs/evidence/protocol-fixtures.md`](docs/evidence/protocol-fixtures.md) and platform evidence in [`docs/evidence/protocol-platform-status.md`](docs/evidence/protocol-platform-status.md).

## Wave 2 media control-plane status

The current Wave 2 implementation has one `PlaybackSession` lifecycle owner per active media session. It provides typed resolving/opening/buffering/playing/paused/seeking/stopping/stopped/error/recovering/disposed states, provider/content/stream metadata, generation-safe channel switching, bounded transient recovery, backend-reported track selection, mute restoration, live-history exclusion, and a typed provider-to-playback launch boundary. The deterministic suite passes with 119 tests. This is a control-plane and contract milestone; native target decoded frames, audio initialization, authorized provider-backed HLS, direct MPEG-TS playback, device runtime, performance, signing, and release remain unverified or externally blocked.

See [`docs/WAVE2_EXECUTION_TODO.md`](docs/WAVE2_EXECUTION_TODO.md), [`docs/evidence/wave2-media-control-plane.md`](docs/evidence/wave2-media-control-plane.md), [`docs/evidence/media-kit-runtime-capability.md`](docs/evidence/media-kit-runtime-capability.md), and [`docs/evidence/wave2-architecture-audit.md`](docs/evidence/wave2-architecture-audit.md).

## Core protocols and boundaries

The project preserves protocol-specific behavior rather than reducing providers to a generic HTTP client.

| Protocol | Current evidence-bounded behavior |
|---|---|
| M3U / extended M3U | Bounded parser, metadata mapping, source isolation, HTTP(S)/local source rules, duplicate identity handling |
| M3U8 / HLS | Structured master/media manifest parsing and provider-to-stream classification are implemented; the controlled Web fixture is verified end to end through `WebHlsPlaybackEngine` with decoded frames, while production/provider and native HLS remain unverified |
| HTTP / HTTPS progressive media | Actual resolved media protocol; controlled Web MP4 frame evidence is bounded to the documented local fixture, while generic HTTP(S) rows remain evidence-dependent |
| MPEG-TS over HTTP(S) | Direct MPEG-TS is distinct from HLS; synthetic H.264/AAC fixture, localhost `video/mp2t` transport, and Smart Import/provider integration pass, but direct Web MPEG-TS selects no backend and has no decoded frame; native media_kit remains a runner-dependent candidate |
| RTSP / RTMP / RTP / UDP / SRT | Detector and matrix boundaries are present; Web is explicitly unsupported, native support is not verified in the current environment, and no proxy/relay is added |
| Xtream Codes | Synthetic transport adapter with authentication, account/server metadata, live/VOD/Series/seasons/episodes, EPG, and provider-owned stream resolution |
| MAG / Stalker | Evidence-bounded handshake/session/live/EPG/resolution laboratory; production portal compatibility and unsupported VOD/Series are not claimed |
| XMLTV | Bounded local-file parsing with explicit channel mapping, timezone-safe timestamps, metadata, limits, and malformed-input handling |

## Sample playlist for testing

Opt-in external M3U samples are documented in [`docs/SAMPLE_PLAYLISTS.md`](docs/SAMPLE_PLAYLISTS.md), including a bounded nine-list category/country/language matrix and its recorded results in [`docs/evidence/iptv-org-matrix-validation.json`](docs/evidence/iptv-org-matrix-validation.json). The public-category URL [`https://iptv-org.github.io/iptv/categories/public.m3u`](https://iptv-org.github.io/iptv/categories/public.m3u) remains the primary sample for parser, provider-registration, category, health, error-path, and playback experiments. Availability is not guaranteed; individual channels may be geo-blocked or unavailable, and SamoTech IPTV Player does not bundle or control the destination streams.

## Responsive application foundation

`IptvShellScreen` is wired as the application home screen. It consumes Riverpod application state and keeps incomplete features visible as explicit boundaries rather than fake actions. Task 41 is hosted-verified at `e9457dc`, Task 42 is locally closed at `a045334`, and runtime checkpoint `7fd0d9a` adds Drift Web persistence assets, startup hydration, backend-neutral playback surfaces, a bounded Web HLS backend, and positive controlled Web MP4/HLS decoded-frame evidence. Device, lifecycle, native runtime, provider-backed HLS, direct Web MPEG-TS, performance, release, and final parity remain open.

## CI/CD and hosted verification

The repository contains five active workflows:

| Workflow | Purpose |
|---|---|
| `.github/workflows/flutter-ci.yml` | Format, analyze, test, Drift generated-code reproducibility, dependency evidence, and Gitleaks |
| `.github/workflows/security.yml` | CodeQL for GitHub Actions workflow files, dependency review on pull requests, and full-history Gitleaks |
| `.github/workflows/flutter-build.yml` | Android, Web, Linux, Windows, macOS, and unsigned iOS hosted builds |
| `.github/workflows/flutter-release.yml` | Version gate, reusable build, artifact validation, checksums, release manifest, and conditional GitHub Release publication |
| `.github/workflows/vercel-deploy.yml` | Flutter source validation on pushes and automatic actual-Vercel HTTP/asset/SPA health checking on deployment-success callbacks |

The workflows use `actions/checkout@v7`, `actions/upload-artifact@v7`, `actions/download-artifact@v8`, `gitleaks/gitleaks-action@v3`, and `github/codeql-action@v4`, which target the Node.js 24 action runtime. These versions require an Actions runner at or above `v2.327.1`; GitHub-hosted runners satisfy this prerequisite. The warning-resolution cycle is recorded in [`docs/evidence/github-actions/2cc9e68.md`](docs/evidence/github-actions/2cc9e68.md), [`docs/evidence/github-actions/22ac002.md`](docs/evidence/github-actions/22ac002.md), and [`docs/evidence/github-actions/dcb438e.md`](docs/evidence/github-actions/dcb438e.md). Per the current execution policy, intermediate pushes are not workflow-wait checkpoints; the final Todo-list commit will wait for and inspect Flutter CI, Security, Build Matrix, and dependent artifact validation. A workflow existing or starting is not treated as verification.

## Local verification

The repository uses the Flutter SDK at `/home/ubuntu/flutter` in the current sandbox. The local quality gate is:

```bash
/home/ubuntu/flutter/bin/dart format lib test
/home/ubuntu/flutter/bin/flutter analyze
/home/ubuntu/flutter/bin/flutter test
/home/ubuntu/flutter/bin/flutter build web --release
test -s build/web/flutter_bootstrap.js
python3 scripts/validate_repository_automation.py
bash -n scripts/validate_artifacts.sh
```

Native builds are not claimed from the Linux sandbox. Hosted builds must additionally validate artifacts, sizes, checksums, architecture, signing state, and limitations. Web HLS is verified only for the controlled local fixture through `WebHlsPlaybackEngine`; direct Web MPEG-TS, provider-authenticated IPTV streams, and native decoded-frame playback remain unverified or externally blocked. See [`docs/evidence/PLAYBACK_PROTOCOL_MATRIX.md`](docs/evidence/PLAYBACK_PROTOCOL_MATRIX.md), [`docs/PLAYBACK_BACKEND_DECISION.md`](docs/PLAYBACK_BACKEND_DECISION.md), [`docs/PLATFORM_BUILD_MATRIX.md`](docs/PLATFORM_BUILD_MATRIX.md), [`docs/RELEASE_PIPELINE.md`](docs/RELEASE_PIPELINE.md), and [`docs/FINAL_AUDIT_REPORT.md`](docs/FINAL_AUDIT_REPORT.md).

## Security boundary

Provider passwords, tokens, MAC identities, cookies, authorization headers, signed URLs, and resolved playback URLs are sensitive. The Flutter migration sanitizes before logging, keeps secrets outside ordinary persistence records, validates HTTP(S) URLs, rejects credential-bearing stream URLs, and avoids real provider credentials in source or tests. The current security review, hosted findings, and unresolved SSRF/deep-link/platform gates are documented in [`docs/SECURITY_REVIEW.md`](docs/SECURITY_REVIEW.md).

CodeQL is currently scoped to the repository’s actual GitHub Actions workflow source surface. Dart-specific semantic coverage is not claimed. Hosted CodeQL, Gitleaks, dependency-review, native build, and runtime playback evidence are required before final acceptance.

## Migration evidence and governance

The dependency-ordered work plan is in [`docs/FLUTTER_MIGRATION_TODO.md`](docs/FLUTTER_MIGRATION_TODO.md), with the Phase 6 continuation plan in [`docs/PHASE6_EXECUTION_PLAN.md`](docs/PHASE6_EXECUTION_PLAN.md) and the post-green execution plan in [`docs/AI_PHASE_NEXT_EXECUTION_PLAN.md`](docs/AI_PHASE_NEXT_EXECUTION_PLAN.md). The original-repository audit is in [`docs/FLUTTER_MIGRATION_AUDIT.md`](docs/FLUTTER_MIGRATION_AUDIT.md), and the extracted behavioral contract is in [`docs/FLUTTER_FEATURE_PARITY_MATRIX.md`](docs/FLUTTER_FEATURE_PARITY_MATRIX.md).

The persistent engineering control plane is documented in [`docs/AI_AGENT_TEAM.md`](docs/AI_AGENT_TEAM.md), [`docs/AI_AGENT_TASK_BOARD.md`](docs/AI_AGENT_TASK_BOARD.md), [`docs/AI_AGENT_GOVERNANCE.md`](docs/AI_AGENT_GOVERNANCE.md), and [`docs/PROTECTED_IPTV_CORE.md`](docs/PROTECTED_IPTV_CORE.md). Machine-readable status is maintained in [`MIGRATION_STATUS.json`](MIGRATION_STATUS.json) and [`AI_TEAM_STATUS.json`](AI_TEAM_STATUS.json). Historical audits, decisions, blockers, and evidence are preserved; corrections are recorded as addenda or new milestone evidence.

## Visitor and traffic policy

No visitor counter or traffic number is published until a reliable, privacy-conscious mechanism is selected and documented. Fake visitor numbers are prohibited.

## Release policy

No public release, signing, notarization, store publication, or full platform-support claim is made until parity, hosted security, native builds, Web persistence, controlled playback, artifact validation, and signing prerequisites are resolved or explicitly classified. The original Python/PySide6/libVLC implementation remains protected until the parity gate passes.

## License

The intended application license remains MIT. Dependency license review and `THIRD_PARTY_LICENSES.md` are required before adopting native media, storage, or other significant packages.


## External IPTV references and acknowledgements

SamoTech IPTV Player is an independent implementation. For protocol behavior, provider lifecycle, EPG edge cases, playback/backend limitations, persistence patterns, testing strategy, and cross-platform constraints, the project reviewed the public repositories for [Kiddac EStalker](https://github.com/kiddac/EStalker), [Kiddac XStreamity](https://github.com/kiddac/XStreamity), and [IPTVnator](https://github.com/4gray/iptvnator). We thank the maintainers and contributors of those projects for making their work and issue discussions available to the community.

This acknowledgement does **not** imply partnership, endorsement, or shared ownership. No code from EStalker, XStreamity, or IPTVnator was copied into this repository in the current milestone. IPTVnator declares the MIT license; EStalker and XStreamity did not expose a declared license in the inspected official repository metadata, so their code remains a no-copy reference boundary. The complete inspection, attribution, licensing notes, issue findings, and source links are recorded in [`docs/EXTERNAL_PROJECT_RESEARCH.md`](docs/EXTERNAL_PROJECT_RESEARCH.md) and [`docs/evidence/external-reference-browser-findings.md`](docs/evidence/external-reference-browser-findings.md).

## Wave 3 media-player capability slice

Wave 3 now adds typed Xtream server/account/expiration data, separate provider and media capability models, codec metadata schemas, an explicit platform/protocol/container/codec/backend evidence registry, and a provider dashboard that displays real values or `NOT_AVAILABLE`. The existing provider-to-`ResolvedStream`-to-capability-to-backend-to-`PlaybackSession` architecture remains intact, and the verified Web HLS/hls.js path is preserved.

These additions do **not** claim universal IPTV playback. The controlled Web HLS fixture remains bounded to 19 decoded frames at 320×180. Native HLS, direct MPEG-TS decode, target audio initialization, subtitles, device runtime, performance, signing, and release remain independently `NOT_VERIFIED` or `BLOCKED_EXTERNAL`. M3U is a playlist/container input and is never equated with HLS; Xtream and MAG/Stalker are provider protocols, not media protocols. See [`docs/evidence/wave3-full-media-player.md`](docs/evidence/wave3-full-media-player.md) for the current Wave 3 matrix and evidence.


## Wave 4 native runtime status

Wave 4 adds an observation-only runtime diagnostics snapshot, provider-returned account username mapping, first-decoded-frame timestamps, and a dynamic diagnostics panel that reports provider, server, account, expiration, media protocol, container, backend, codec, resolution, FPS, tracks, buffering, decoded frames, recovery attempts, errors, and platform from sanitized application state. Credentials, passwords, cookies, authorization headers, signed URLs, and credential-bearing URLs remain excluded.

The existing native `media_kit`/libmpv backend was exercised on the available Linux desktop using synthetic local fixtures and a rendered `media_kit_video` surface. H.264 video decoded on MP4 (33 frames at 320×180), direct MPEG-TS (39 frames at 320×180), and local HTTP HLS (44 frames at 320×180); play/pause/resume/seek/stop, buffering observations, and disposal completed. These are bounded Linux fixture results, not universal platform or provider claims. Native audio initialization remains **NOT_VERIFIED/BLOCKED_EXTERNAL** because the sandbox has no usable audio output device. Subtitle rendering, hardware acceleration, Android/iOS/Windows/macOS runtime, provider-authenticated playback, performance profiling, signing, and release evidence remain external or unverified.

Supporting records: [`wave4-native-runtime.md`](docs/evidence/wave4-native-runtime.md), [`wave4-media-engine-capability-matrix.md`](docs/evidence/wave4-media-engine-capability-matrix.md), [`wave4-runtime-environment.md`](docs/evidence/wave4-runtime-environment.md), and [`wave4-official-research.md`](docs/evidence/wave4-official-research.md). The existing Vercel development URL remains `https://samo-iptv-player.vercel.app`; deployment health and Web HLS claims remain bounded by their respective evidence records.


## Wave 5 synthetic Xtream/native runtime status

Wave 5 now includes a bounded Linux desktop probe that runs a local synthetic Xtream server through the production adapter. The observed chain is authentication → server information → account information → expiration/timezone → capabilities → Live/VOD/Series/seasons/episodes → EPG → provider stream resolution → native `media_kit/libmpv` MPEG-TS playback. The probe exposed a 320×180 video stream, 40 decoded-frame observations, first-frame and first-audio timestamps, audio parameters (`floatp`, mono, 48 kHz), pause/seek/resume/stop controls, buffering events, and disposal. The exact machine-readable record is [`docs/evidence/runtime/wave5-synthetic-xtream-native.json`](docs/evidence/runtime/wave5-synthetic-xtream-native.json), with interpretation in [`docs/evidence/wave5-runtime-closure.md`](docs/evidence/wave5-runtime-closure.md) and the capability matrix in [`docs/evidence/wave5-runtime-matrix.md`](docs/evidence/wave5-runtime-matrix.md).

This is **synthetic local evidence**, not an authorized real-provider or production-stream claim. The environment still has no Android SDK/ADB/emulator, no iOS/macOS/Windows runtime, no usable physical audio device, no authorized IPTV credentials, no profile-mode target, and no subtitle-rendering evidence. The probe recorded an audio-device diagnostic even though the backend exposed audio initialization parameters; physical audio acceptance is therefore not claimed. Web HLS evidence is not used as proof of Android HLS, and no proxy, CORS relay, credential-forwarding service, or speculative media backend was added. Wave 5 remains in progress until the specification’s real-target full-chain acceptance and final hosted checkpoint are independently verified.


## Wave 6 real IPTV target-runtime acceptance

Wave 6 is the next acceptance milestone after the bounded Wave 5 synthetic Linux runtime. Its objective is **real target plus real IPTV runtime**, not another synthetic-only architecture layer or media backend. The existing `media_kit/libmpv` backend remains selected; no FFmpeg replacement, proxy, relay, CORS service, credential forwarding, or protocol workaround was added.

The current environment was inspected using Flutter’s target-runtime guidance. Linux is available with Flutter 3.47.0/Dart 3.13.0, clang, CMake, Ninja, and OpenGL llvmpipe. Android is `BLOCKED_EXTERNAL`: no Android SDK, ADB, emulator, AVD, or physical device exists. Audio is `BLOCKED_EXTERNAL`: `/dev/snd` is absent and PulseAudio refuses connection. `gcloud`/Firebase Test Lab tooling is not configured, no GitHub self-hosted runners exist, and iOS/macOS/Windows runtimes are unavailable. No authorized IPTV credentials or sanctioned real provider were supplied, and random IPTV providers were not probed.

The only new deterministic implementation coverage is [`test/wave6_expiration_test.dart`](test/wave6_expiration_test.dart), which adds five justified tests for `ACTIVE`, `EXPIRING_SOON`, `EXPIRED`, `UNKNOWN`, UTC normalization, timezone labels, and missing timestamps. The post-change local gate passes **135 tests**, analyzer, Web release, Linux release, JSON/workflow/artifact/security/diff checks. These results do not close real-target runtime acceptance.

Wave 6 evidence is maintained in [`docs/evidence/wave6-runtime-environment.md`](docs/evidence/wave6-runtime-environment.md), [`docs/evidence/wave6-official-research.md`](docs/evidence/wave6-official-research.md), [`docs/evidence/wave6-provider-runtime.md`](docs/evidence/wave6-provider-runtime.md), [`docs/evidence/wave6-audio.md`](docs/evidence/wave6-audio.md), [`docs/evidence/wave6-recovery.md`](docs/evidence/wave6-recovery.md), [`docs/evidence/wave6-performance.md`](docs/evidence/wave6-performance.md), and [`docs/evidence/wave6-runtime-matrix.md`](docs/evidence/wave6-runtime-matrix.md). Wave 6 remains **IN PROGRESS** until one legitimate target proves the full server/account/expiration/catalogue/EPG/real-stream/protocol/engine/demux/codec/video/audio/controls/buffering/recovery/disposal chain and at least one real UI path through Live TV, VOD, or Series.


## Wave 7 external runtime acquisition and first real IPTV acceptance

Wave 7 changes the objective from synthetic regression evidence to the first **real IPTV video plus observable audio on a legitimate target through the actual application UI**. No new architecture, media backend, FFmpeg replacement, synthetic-only milestone, IPTV proxy, CORS relay, SSRF endpoint, credential-forwarding service, or speculative codec implementation was added.

The required runtime acquisition paths were investigated in priority order. The environment still has no Android SDK/ADB/emulator/AVD/physical device, no Firebase/gcloud project or authentication, no self-hosted GitHub runner, no Linux audio device, and no Windows/macOS/iOS runtime. Flutter 3.47.0/Dart 3.13.0 and Linux build tooling remain available. Hosted build jobs are not device runtime evidence.

No user-authorized Xtream account, sanctioned internal IPTV server, authorized real-stream fixture, or approved test infrastructure was supplied. Random IPTV providers, scraped/leaked credentials, guessing, enumeration, brute force, unauthorized portals, and credential-bearing diagnostics were not used. The Wave 5/6 Linux synthetic Xtream/MPEG-TS result remains a regression baseline and is not repeated as a Wave 7 acceptance milestone.

Wave 7 evidence is recorded in [`wave7-runtime-acquisition.md`](docs/evidence/wave7-runtime-acquisition.md), [`wave7-official-research.md`](docs/evidence/wave7-official-research.md), [`wave7-real-provider.md`](docs/evidence/wave7-real-provider.md), [`wave7-android.md`](docs/evidence/wave7-android.md), [`wave7-audio.md`](docs/evidence/wave7-audio.md), [`wave7-recovery.md`](docs/evidence/wave7-recovery.md), [`wave7-subtitles.md`](docs/evidence/wave7-subtitles.md), and [`wave7-performance.md`](docs/evidence/wave7-performance.md). Wave 7 remains **IN PROGRESS / BLOCKED_EXTERNAL** until a legitimate target proves the full server → account → catalogue/EPG → real stream → media engine → decoded video → observable audio → controls → buffering → recovery → disposal chain through at least one real Live TV, VOD, or Series UI path.


## Wave 8 autonomous runtime enablement

Wave 8 required active enablement attempts before classifying a missing target as external. The repository restored Flutter 3.47.0/Dart 3.13.0, installed the official Android command-line tools, API 37.0 platform, Build-Tools 37.0.0, platform-tools 37.0.1, emulator 37.1.11, API 36 Google APIs system image, OpenJDK 21 with `javac`, Chromium Web discovery, Linux Flutter dependencies, libsecret, libmpv, and PulseAudio. Flutter doctor is green for Flutter, Android, Chrome/Web, Linux, connected device, and network resources. A release APK was built successfully at `build/app/outputs/flutter-apk/app-release.apk`; this is **BUILD_VERIFIED**, not Android runtime evidence.

An AVD `wave8_api36` was created, but the host has no `/dev/kvm`; `emulator -accel-check` reports that KVM/VT is unavailable. A bounded software-emulation boot produced no ADB device, so no Android application UI, `flutter run`, or Android media acceptance is claimed. Firebase Test Lab was not launched because gcloud, project/authentication, billing authorization, and test-matrix configuration are unavailable. No self-hosted runner exists and no runner infrastructure was registered.

The Linux audio route was actively attempted. A local PulseAudio `module-null-sink` accepted media_kit playback of an existing local audio asset. The probe recorded `audioInitialized=true`, float PCM, stereo, 44.1 kHz, no player errors, disposal, 680,820 virtual-monitor bytes, and 545,872 non-zero bytes. This proves media_kit virtual output only; `/dev/snd` and physical speaker/headphone output remain unavailable.

No authorized IPTV provider, sanctioned Xtream server, approved real-stream fixture, or target runtime was supplied. The real Add Provider → Connect → Server Information → Account → Expiration → Live/VOD/Series → EPG → Play path therefore remains `BLOCKED_EXTERNAL`. The Wave 5/6 synthetic Linux MPEG-TS result and prior Web HLS result remain regression evidence only and are not promoted to first-real-IPTV acceptance. Wave 8 evidence is indexed in [`docs/evidence/wave8-runtime-enablement.md`](docs/evidence/wave8-runtime-enablement.md), [`wave8-android-runtime.md`](docs/evidence/wave8-android-runtime.md), [`wave8-audio.md`](docs/evidence/wave8-audio.md), [`wave8-provider-acceptance.md`](docs/evidence/wave8-provider-acceptance.md), [`wave8-recovery.md`](docs/evidence/wave8-recovery.md), [`wave8-subtitles.md`](docs/evidence/wave8-subtitles.md), [`wave8-performance.md`](docs/evidence/wave8-performance.md), and [`wave8-runtime-matrix.md`](docs/evidence/wave8-runtime-matrix.md).

Wave 8 remains **IN PROGRESS / BLOCKED_EXTERNAL** until a legitimate target and authorized source prove real application UI, server/account/expiration/catalogue/EPG, real stream, engine, demux, codec, decoded video, observable audio, controls, buffering, recovery, and disposal. No Wave 9 is created when these exact external prerequisites remain absent after the enablement attempts.
