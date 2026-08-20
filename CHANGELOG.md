# Changelog

All notable changes to SamoTech IPTV Player are documented here. Version numbers follow `pubspec.yaml`; release tags use `vMAJOR.MINOR.PATCH`.

## Unreleased — Phase 9 release engineering

### Added

- Added a gated GitHub Release workflow with semantic-tag validation, reusable CI/security/build stages, artifact packaging, archive validation, SHA256 checksums, machine-readable release manifests, generated release notes, and optional release-metadata synchronization.
- Added explicit Android APK/AAB, Web tarball, Windows ZIP, Linux x64 tar.gz, macOS runner-architecture ZIP, and iOS unsigned-validation ZIP naming.
- Added `docs/evidence/RELEASE_MANIFEST.json`, Phase 9 evidence documents, platform release matrix, artifact evidence, badge evidence, and official release-engineering research.
- Added a project-level visitor badge and GitHub release/download/repository/platform/Web badges whose metrics and destinations are documented.
- Added the repository MIT license and third-party notices.

### Changed

- Rebuilt the README as a public project landing page with the verified Web application URL, platform status table, download destinations, feature/protocol/engine positioning, security, documentation, and contribution guidance.
- Updated artifact validation to verify non-zero packages, archive integrity, SHA256 checksums, platform naming, version, commit, and manifest fields.

### Fixed

- Prevented generic build outputs and debug-symbol archives from being mistaken for release packages.
- Kept release metadata absent until an actual authorized GitHub Release exists; no fabricated release URL or download counter is published.

### Security

- No credentials, tokens, keystores, signing certificates, or provider data are added to artifacts or visitor/download tracking.
- Native media binary licensing remains explicitly gated on exact libmpv/FFmpeg provenance and corresponding source-offer materials.

### Platform

- Build and artifact availability are distinct from runtime, device, signing, store, and IPTV acceptance status. iOS remains unsigned validation only; macOS is unsigned/notarization-blocked; Android Play publication is credential-blocked; Web deployment is available but IPTV runtime is not claimed.

### Known limitations

- Wave 8 first-real-IPTV acceptance remains `NOT_COMPLETE — STOP_CONDITION_INVOKED`.
- No Android runtime is available in the current environment because `/dev/kvm` is absent; no authorized IPTV provider/source or physical audio target was supplied.
- No public production release is claimed in this checkpoint. Real-provider playback, native target runtime, physical audio, signing, notarization, store publication, and native media license/source-offer closure require independent evidence.
