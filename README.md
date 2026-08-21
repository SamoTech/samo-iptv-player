# SamoTech IPTV Player

[![Build](https://github.com/SamoTech/samo-iptv-player/actions/workflows/flutter-ci.yml/badge.svg)](https://github.com/SamoTech/samo-iptv-player/actions/workflows/flutter-ci.yml)
[![Security](https://github.com/SamoTech/samo-iptv-player/actions/workflows/security.yml/badge.svg)](https://github.com/SamoTech/samo-iptv-player/actions/workflows/security.yml)
[![Release](https://img.shields.io/github/v/release/SamoTech/samo-iptv-player?display_name=tag&sort=semver)](https://github.com/SamoTech/samo-iptv-player/releases)
[![Stars](https://img.shields.io/github/stars/SamoTech/samo-iptv-player)](https://github.com/SamoTech/samo-iptv-player/stargazers)
[![Forks](https://img.shields.io/github/forks/SamoTech/samo-iptv-player)](https://github.com/SamoTech/samo-iptv-player/network/members)
[![Issues](https://img.shields.io/github/issues/SamoTech/samo-iptv-player)](https://github.com/SamoTech/samo-iptv-player/issues)
[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart)](https://dart.dev/)
[![Web](https://img.shields.io/badge/Web-Live-4285F4)](https://samo-iptv-player.vercel.app/)
[![Visitors](https://visitor-badge.laobi.icu/badge?page_id=SamoTech.samo-iptv-player)](https://visitor-badge.laobi.icu/)

A provider-agnostic Flutter IPTV media-player project for Android, iOS, Windows, macOS, Linux, and Web, with evidence-bounded provider protocols and media playback capabilities.

## Live Web App

Open the verified Web application at [samo-iptv-player.vercel.app](https://samo-iptv-player.vercel.app/).

The repository is connected to Vercel for automatic Web build and deployment validation. Web startup, Flutter bootstrap, required headers, asset integrity, and SPA routes are checked independently from IPTV runtime acceptance.

**[Open the Live Web App](https://samo-iptv-player.vercel.app/)**

## Release metadata

- Latest public GitHub Release: **Not published in this checkpoint**; see the [GitHub Releases page](https://github.com/SamoTech/samo-iptv-player/releases).
- Release artifacts are generated and validated by the tag-driven workflow, but no public production release is claimed without an authorized release decision and complete artifact/license evidence.
- Release metadata is maintained in [`docs/evidence/RELEASE_MANIFEST.json`](https://github.com/SamoTech/samo-iptv-player/blob/main/docs/evidence/RELEASE_MANIFEST.json).

## Downloads

The Web player is available immediately through the verified URL above.

Platform binaries and executable packages are **not linked from this README**. Per the repository distribution policy, binary/executable files should be distributed through the [GitHub Releases page](https://github.com/SamoTech/samo-iptv-player/releases) when an authorized semantic-version release is published and all publication prerequisites pass.

| Platform | Current state |
|---|---|
| Android | APK/AAB pipeline prepared; signing, Play publication, and runtime remain external or unverified. |
| Windows | x64 ZIP pipeline prepared; runtime and signing remain unverified. |
| Linux | x64 tar.gz pipeline prepared; runtime and packaging distribution remain unverified. |
| macOS | Runner-architecture ZIP pipeline prepared; unsigned and not notarized. |
| iOS | Unsigned build-validation artifact only; App Store availability is not claimed. |
| Web | [Open Web Player](https://samo-iptv-player.vercel.app/). Web shell and deployment validation available; IPTV runtime remains separately bounded. |

## Platform status

| Platform | Build | Artifact | Runtime | Signing | Distribution |
|---|---|---|---|---|---|
| Android | `BUILD_AVAILABLE` | `RELEASE_ARTIFACT_AVAILABLE` in CI | `NOT_VERIFIED`; no runnable Android target in the environment | `BLOCKED_EXTERNAL` | GitHub Release prepared; Play credentials unavailable |
| Web | `BUILD_AVAILABLE` | `RELEASE_ARTIFACT_AVAILABLE` in CI | `VERIFIED` for Web deployment/bootstrap only; IPTV playback not verified | `NOT_APPLICABLE` | Vercel Web deployment |
| Windows | `BUILD_AVAILABLE` | `RELEASE_ARTIFACT_AVAILABLE` in CI | `NOT_VERIFIED` | `BLOCKED_EXTERNAL` | GitHub Release prepared |
| Linux | `BUILD_AVAILABLE` | `RELEASE_ARTIFACT_AVAILABLE` in CI | `NOT_VERIFIED` for release artifact; bounded synthetic Linux runtime exists historically | `BLOCKED_EXTERNAL` | GitHub Release prepared |
| macOS | `BUILD_AVAILABLE` | `RELEASE_ARTIFACT_AVAILABLE` in CI | `NOT_VERIFIED` | `UNSIGNED`; notarization unavailable | GitHub Release prepared |
| iOS | `BUILD_AVAILABLE` | `UNSIGNED` validation artifact in CI | `NOT_VERIFIED` | `BLOCKED_EXTERNAL` — Apple signing/distribution credentials | No App Store claim |

`BUILD_AVAILABLE`, `RELEASE_ARTIFACT_AVAILABLE`, and Web deployment verification do not mean `RUNTIME_VERIFIED`, `DEVICE_VERIFIED`, or `IPTV_PLAYBACK_VERIFIED`.

## What it is

SamoTech IPTV Player is the active Flutter/Dart migration of the original Python/PySide6/libVLC application. The legacy implementation remains protected as a behavioral reference.

The Flutter application uses a feature-first architecture with Riverpod state management, Drift persistence, secure-storage boundaries, provider-aware resolution, and media_kit/libmpv as the native playback candidate.

## Features and protocols

The application preserves IPTV-specific provider behavior rather than reducing all inputs to a generic HTTP client.

The architecture covers provider registration and switching, Xtream server/account/expiration data, Live TV, VOD, Series, EPG/XMLTV, M3U/M3U8/HLS classification, MAG/Stalker evidence-bounded flows, library/history surfaces, diagnostics, buffering and recovery contracts, subtitles as a documented boundary, and platform-aware backend selection.

M3U is treated as a playlist/container input, not as HLS. Xtream and MAG/Stalker are provider/control-plane protocols. Resolved media is classified independently.

Web RTSP, RTMP, RTP, UDP, and SRT remain explicitly unsupported in the current evidence matrix, and no IPTV proxy, credential-forwarding service, open CORS relay, or SSRF-prone stream relay is included.

## Playback engine and evidence boundary

Native playback uses `media_kit`, `media_kit_video`, and `media_kit_libs_video` with libmpv/FFmpeg-based native libraries. Web HLS uses the vendored hls.js path.

Historical evidence includes controlled Web HLS decoded frames and bounded Linux synthetic media_kit/libmpv playback. These are not universal platform or real-provider claims.

Wave 8 ended with **`NOT_COMPLETE — STOP_CONDITION_INVOKED`** because the environment lacked `/dev/kvm` or a runnable Android target, an authorized IPTV provider/source, and physical/approved observable audio.

Phase 9 does not override those runtime limitations; it makes the project buildable, distributable, downloadable, discoverable, and Web-accessible while preserving the distinction:

**BUILD ≠ ARTIFACT ≠ RELEASE ≠ RUNTIME ≠ DEVICE ≠ IPTV ACCEPTANCE**

## Security and privacy

Provider usernames, passwords, tokens, MAC identities, cookies, authorization headers, signed URLs, and resolved stream URLs are sensitive.

The project avoids credentials in source and test fixtures, sanitizes diagnostics, rejects credential-bearing stream URLs, and does not collect IPTV credentials through visitor or download visibility.

Visitor visibility is project-level and anonymous through the documented badge source; it is not a provider or user-tracking system.

Before publication, the release pipeline runs formatting, analysis, tests, secret scanning, dependency review, CodeQL workflow analysis, artifact validation, checksums, and license/evidence checks.

Native media binary license provenance remains an explicit release prerequisite in [`THIRD_PARTY_NOTICES.md`](https://github.com/SamoTech/samo-iptv-player/blob/main/THIRD_PARTY_NOTICES.md).

## Documentation

| Topic | Document |
|---|---|
| Phase 9 release evidence | [`docs/evidence/phase9-release.md`](https://github.com/SamoTech/samo-iptv-player/blob/main/docs/evidence/phase9-release.md) |
| Platform release matrix | [`docs/evidence/release-platform-matrix.md`](https://github.com/SamoTech/samo-iptv-player/blob/main/docs/evidence/release-platform-matrix.md) |
| Release artifacts and manifest | [`docs/evidence/release-artifacts.md`](https://github.com/SamoTech/samo-iptv-player/blob/main/docs/evidence/release-artifacts.md) and [`docs/evidence/RELEASE_MANIFEST.json`](https://github.com/SamoTech/samo-iptv-player/blob/main/docs/evidence/RELEASE_MANIFEST.json) |
| Badge and visitor sources | [`docs/evidence/release-badges.md`](https://github.com/SamoTech/samo-iptv-player/blob/main/docs/evidence/release-badges.md) |
| Release workflow | [`docs/RELEASE_PIPELINE.md`](https://github.com/SamoTech/samo-iptv-player/blob/main/docs/RELEASE_PIPELINE.md) and [`.github/workflows/flutter-release.yml`](https://github.com/SamoTech/samo-iptv-player/blob/main/.github/workflows/flutter-release.yml) |
| Feature parity | [`docs/FLUTTER_FEATURE_PARITY_MATRIX.md`](https://github.com/SamoTech/samo-iptv-player/blob/main/docs/FLUTTER_FEATURE_PARITY_MATRIX.md) |
| Playback backend decision | [`docs/PLAYBACK_BACKEND_DECISION.md`](https://github.com/SamoTech/samo-iptv-player/blob/main/docs/PLAYBACK_BACKEND_DECISION.md) |
| Evidence manifest | [`docs/evidence/EVIDENCE_MANIFEST.json`](https://github.com/SamoTech/samo-iptv-player/blob/main/docs/evidence/EVIDENCE_MANIFEST.json) |
| Migration Todo | [`docs/FLUTTER_MIGRATION_TODO.md`](https://github.com/SamoTech/samo-iptv-player/blob/main/docs/FLUTTER_MIGRATION_TODO.md) |
| Changelog | [`CHANGELOG.md`](https://github.com/SamoTech/samo-iptv-player/blob/main/CHANGELOG.md) |
| Third-party notices | [`THIRD_PARTY_NOTICES.md`](https://github.com/SamoTech/samo-iptv-player/blob/main/THIRD_PARTY_NOTICES.md) |

## Contributing and testing

Contributions should preserve the existing IPTV core and its evidence boundaries.

Before submitting a change, run the local gate from [`docs/RELEASE_PIPELINE.md`](https://github.com/SamoTech/samo-iptv-player/blob/main/docs/RELEASE_PIPELINE.md), keep protocol resolution outside widgets, avoid credential-bearing logs, and update evidence when behavior or platform claims change.

Do not convert build success, HTTP success, manifest parsing, or synthetic fixtures into runtime acceptance claims.

## Roadmap

The next legitimate release-engineering steps are to validate the final hosted checkpoint, authorize a semantic-version release decision, resolve native media license/source-offer materials, and attach validated artifacts to a GitHub Release.

Real-provider IPTV playback, Android runtime, physical audio, signing, notarization, store publication, and additional platform runtime acceptance remain independently classified and require their own evidence.

## License

This project is distributed under the [MIT License](https://github.com/SamoTech/samo-iptv-player/blob/main/LICENSE).

Third-party notices and native media licensing limitations are recorded in [`THIRD_PARTY_NOTICES.md`](https://github.com/SamoTech/samo-iptv-player/blob/main/THIRD_PARTY_NOTICES.md).
