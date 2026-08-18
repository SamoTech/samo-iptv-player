# Samo IPTV Player

[![License](https://img.shields.io/github/license/SamoTech/samo-iptv-player)](https://github.com/SamoTech/samo-iptv-player/blob/main/LICENSE) [![Last commit](https://img.shields.io/github/last-commit/SamoTech/samo-iptv-player)](https://github.com/SamoTech/samo-iptv-player/commits/main) [![Commit activity](https://img.shields.io/github/commit-activity/t/SamoTech/samo-iptv-player)](https://github.com/SamoTech/samo-iptv-player/graphs/commit-activity) [![Stars](https://img.shields.io/github/stars/SamoTech/samo-iptv-player)](https://github.com/SamoTech/samo-iptv-player/stargazers) [![Forks](https://img.shields.io/github/forks/SamoTech/samo-iptv-player)](https://github.com/SamoTech/samo-iptv-player/network/members) [![Issues](https://img.shields.io/github/issues/SamoTech/samo-iptv-player)](https://github.com/SamoTech/samo-iptv-player/issues) [![Pull requests](https://img.shields.io/github/issues-pr/SamoTech/samo-iptv-player)](https://github.com/SamoTech/samo-iptv-player/pulls) [![Repository size](https://img.shields.io/github/repo-size/SamoTech/samo-iptv-player)](https://github.com/SamoTech/samo-iptv-player)

> A provider-agnostic, cross-platform IPTV application migration from the original Python/PySide6/libVLC product to Flutter/Dart.

## Current status

This repository is the active Flutter migration target. The original Python implementation remains the behavioral reference and has not been removed. The current implementation is an evidence-bounded application-core milestone, not a completed product migration.

| Area | Current status |
|---|---|
| Flutter toolchain | Flutter 3.47.0 stable / Dart 3.13.0 |
| Generated targets | Android, iOS, Windows, macOS, Linux, Web |
| Architecture | Feature-first Clean Architecture with Riverpod state/dependency management |
| Provider application layer | Provider registration, validation, switching, health, capabilities, Riverpod controller, catalogue state, local search, and stale-result guards verified in synthetic tests |
| IPTV protocol foundation | M3U/extended M3U, structured M3U8/HLS master/media parsing, Xtream typed mappings, evidence-bounded MAG/Stalker, and bounded XMLTV parsing verified with deterministic fixtures |
| Storage/security foundation | Transactional persistence contract, volatile credential/session contracts, safe logging redaction, and security canaries verified; production adapters remain pending |
| Playback foundation | Provider-resolved `PlaybackController`/`PlaybackEngine` state machine verified; platform playback backends remain pending |
| Verified locally | Formatting, `flutter analyze`, 38 Flutter tests, and `flutter build web --release` |
| Platform claims | Web release bundle verified for the current foundation shell; native targets require their correct hosted runners and toolchains |
| Not yet complete | Production database, native secure storage, backend playback, full responsive IPTV UI, CI/CD, release automation, security/performance gates, and feature parity |

## Core protocols and boundaries

The project preserves protocol-specific behavior rather than reducing providers to a generic HTTP client. The current Flutter boundaries are:

| Protocol | Current evidence-bounded behavior |
|---|---|
| M3U / extended M3U | Bounded parser, metadata mapping, source isolation, HTTP(S)/local source rules, duplicate identity handling |
| M3U8 / HLS | Structured master/media manifest parsing for variants, bandwidth, resolution, codecs, segments, relative URLs, media sequence, target duration, and end-list state; it is not a playback engine |
| Xtream Codes | Synthetic transport adapter with authentication, account/server metadata, live/VOD/Series/seasons/episodes, EPG, and provider-owned stream resolution |
| MAG / Stalker | Evidence-bounded handshake/session/live/EPG/resolution laboratory; production portal compatibility and unsupported VOD/Series are not claimed |
| XMLTV | Bounded local-file parsing with explicit channel mapping, timezone-safe timestamps, metadata, limits, and malformed-input handling |

## README badge policy

The active badges are dynamic public repository metadata only. CI, test, analyzer, CodeQL, security, platform, Web deployment, release, download, and visitor badges are intentionally deferred until the corresponding workflow, artifact, or privacy-reviewed service exists. See [`docs/README_BADGES.md`](docs/README_BADGES.md) for the decision record.

## Migration evidence

The dependency-ordered work plan is in [`docs/FLUTTER_MIGRATION_TODO.md`](docs/FLUTTER_MIGRATION_TODO.md). The original-repository audit is in [`docs/FLUTTER_MIGRATION_AUDIT.md`](docs/FLUTTER_MIGRATION_AUDIT.md), and the extracted behavioral contract is in [`docs/FLUTTER_FEATURE_PARITY_MATRIX.md`](docs/FLUTTER_FEATURE_PARITY_MATRIX.md).

The persistent engineering control plane is documented in [`docs/AI_AGENT_TEAM.md`](docs/AI_AGENT_TEAM.md), [`docs/AI_AGENT_TASK_BOARD.md`](docs/AI_AGENT_TASK_BOARD.md), [`docs/AI_AGENT_GOVERNANCE.md`](docs/AI_AGENT_GOVERNANCE.md), and [`docs/PROTECTED_IPTV_CORE.md`](docs/PROTECTED_IPTV_CORE.md). The machine-readable status is [`MIGRATION_STATUS.json`](MIGRATION_STATUS.json); team status is [`AI_TEAM_STATUS.json`](AI_TEAM_STATUS.json). Milestone evidence is kept under [`docs/evidence/`](docs/evidence/).

## Local verification

The repository uses the Flutter SDK at `/home/ubuntu/flutter` in the current sandbox. The current quality gate is:

```bash
/home/ubuntu/flutter/bin/dart format --output=none --set-exit-if-changed lib test
/home/ubuntu/flutter/bin/flutter pub get
/home/ubuntu/flutter/bin/flutter analyze
/home/ubuntu/flutter/bin/flutter test
/home/ubuntu/flutter/bin/flutter build web --release
```

The Web build must produce non-empty `build/web/index.html` and `build/web/flutter_bootstrap.js`. Native builds are intentionally not claimed from the Linux sandbox because Android, Apple, Windows, and Linux runner prerequisites are not all installed locally. The baseline and current milestone logs are [`docs/evidence/phase-baseline.txt`](docs/evidence/phase-baseline.txt) and [`docs/evidence/milestone-quality.txt`](docs/evidence/milestone-quality.txt).

## Security boundary

Provider passwords, tokens, MAC identities, cookies, authorization headers, signed URLs, and resolved playback URLs are sensitive. The Flutter migration sanitizes before logging, keeps secrets outside the current ordinary persistence records, validates HTTP(S) URLs, rejects credential-bearing stream URLs, and avoids real provider credentials in source or tests. The security baseline and remaining security gates are documented in [`docs/SECURITY.md`](docs/SECURITY.md).

## Development status

The next dependency-ordered work is XMLTV/EPG application refresh integration, production persistence selection, native secure-storage adapters, an evidence-based playback backend decision, real platform playback, and then the responsive IPTV shell. Optional UI polish must not displace the IPTV core. The Python/PySide6/libVLC implementation remains untouched until the feature parity, security, platform, playback, and release gates pass.

## Latest milestone

The provider application and HLS milestone was implemented and verified in the working tree. The latest pushed repository commit is tracked in the final audit report after the milestone commit. No full IPTV support, release readiness, store availability, platform parity, or completed playback support is claimed.

## License

The intended application license remains MIT. Dependency license review and `THIRD_PARTY_LICENSES.md` are required before adopting native media, storage, or other significant packages.
