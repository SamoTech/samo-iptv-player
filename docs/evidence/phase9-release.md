# Phase 9 Release Engineering Evidence

Phase 9 is a new release/distribution track after the Wave 8 stop condition. Its purpose is to make the Flutter project buildable, distributable, downloadable, discoverable, and Web-accessible without promoting build or artifact results to runtime or IPTV acceptance.

## Implemented release path

The repository now has a semantic-tagged release workflow with reusable Flutter CI, security, and platform-build prerequisites. It packages Android APK/AAB, Web, Windows, Linux, macOS, and iOS unsigned-validation artifacts; validates archive integrity and SHA256; emits a machine-readable manifest; supports a non-publishing dry run; and publishes a GitHub Release only when the `publish` input is explicitly enabled for a matching semantic tag.

The README now exposes the verified Vercel Web application, actual repository/release destinations, a platform matrix, protocol and engine positioning, security boundaries, contribution guidance, and truthful badge/visitor sources. The repository includes `CHANGELOG.md`, `LICENSE`, `THIRD_PARTY_NOTICES.md`, and the required release evidence documents.

## Current release boundary

No public production release was created in this checkpoint. No signing credentials, keystores, Apple distribution credentials, notarization credentials, Play Store credentials, or native media binary source-offer materials were added. The release manifest therefore records `NOT_PUBLISHED` until a real authorized release exists.

## Runtime boundary

Wave 8 remains `NOT_COMPLETE — STOP_CONDITION_INVOKED`. The current Phase 9 work does not claim Android runtime, physical audio, authorized IPTV playback, subtitles, recovery, or device acceptance. Web deployment/bootstrap evidence remains separate from IPTV playback evidence.

## Evidence files

| Evidence | Path |
|---|---|
| Official research | `docs/evidence/phase9-official-research.md` |
| Platform matrix | `docs/evidence/release-platform-matrix.md` |
| Artifact contract | `docs/evidence/release-artifacts.md` |
| Badge and visitor sources | `docs/evidence/release-badges.md` |
| Machine-readable manifest | `docs/evidence/RELEASE_MANIFEST.json` |
| Pipeline implementation | `.github/workflows/flutter-release.yml`; `scripts/validate_artifacts.sh` |
| License notices | `THIRD_PARTY_NOTICES.md` |
