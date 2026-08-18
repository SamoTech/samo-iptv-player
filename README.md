# Samo IPTV Player

> A provider-agnostic, cross-platform IPTV application migration from the original Python/PySide6/libVLC product to Flutter/Dart.

## Current status

This repository is the active Flutter migration target. The original Python implementation remains the behavioral reference and has not been removed. The current implementation is an evidence-bounded foundation, not a completed product migration.

| Area | Current status |
|---|---|
| Flutter toolchain | Flutter 3.47.0 stable / Dart 3.13.0 |
| Generated targets | Android, iOS, Windows, macOS, Linux, Web |
| Architecture | Feature-first Clean Architecture with Riverpod selected for state/dependency management |
| Domain foundation | Immutable canonical IPTV models, typed failures, provider capabilities, and HTTP(S) stream validation |
| Verified locally | Dart formatting, `flutter analyze`, 8 Flutter tests, and `flutter build web --release` |
| Not yet implemented | Concrete M3U, Xtream, MAG/Stalker, XMLTV, persistence, secure-storage adapters, playback backends, full UI, CI/CD, and release automation |
| Platform claims | Web release bundle verified locally; native targets require their correct hosted runners and toolchains |

## Migration evidence

The dependency-ordered work plan is in [`docs/FLUTTER_MIGRATION_TODO.md`](docs/FLUTTER_MIGRATION_TODO.md). The original-repository audit is in [`docs/FLUTTER_MIGRATION_AUDIT.md`](docs/FLUTTER_MIGRATION_AUDIT.md), and the extracted behavioral contract is in [`docs/FLUTTER_FEATURE_PARITY_MATRIX.md`](docs/FLUTTER_FEATURE_PARITY_MATRIX.md).

The machine-readable status is [`MIGRATION_STATUS.json`](MIGRATION_STATUS.json). It records verified work separately from pending, deferred, and runner-dependent work. The current platform boundary is documented in [`docs/PLATFORM_SUPPORT.md`](docs/PLATFORM_SUPPORT.md), and the current Flutter/Dart evidence is in [`docs/FLUTTER_TOOLCHAIN.md`](docs/FLUTTER_TOOLCHAIN.md).

## Local verification

The repository uses the Flutter SDK at `/home/ubuntu/flutter` in the current sandbox. With Flutter 3.47.0 available, the initial quality gate is:

```bash
/home/ubuntu/flutter/bin/dart format --output=none --set-exit-if-changed lib test
/home/ubuntu/flutter/bin/flutter pub get
/home/ubuntu/flutter/bin/flutter analyze
/home/ubuntu/flutter/bin/flutter test
/home/ubuntu/flutter/bin/flutter build web --release
```

The Web build must produce non-empty `build/web/index.html` and `build/web/flutter_bootstrap.js`. Native builds are intentionally not claimed from the Linux sandbox because Android, Apple, Windows, and Linux runner prerequisites are not all installed locally.

## Behavioral source of truth

The original implementation is [`SamoTech/samotech-iptv-player`](https://github.com/SamoTech/samotech-iptv-player). It contains the existing Python domain, application, provider, persistence, playback, presentation, test, security, and release evidence. Migration work must preserve meaningful behavior, use synthetic fixtures rather than unauthorized IPTV services, and retain the original implementation until the feature parity gate passes.

## Security boundary

Provider passwords, tokens, MAC identities, cookies, authorization headers, signed URLs, and resolved playback URLs are sensitive. The Flutter migration must sanitize before logging, keep secrets out of SQLite and user-facing failures, validate HTTP(S) URLs, and avoid real provider credentials in source or tests. The current URL validator and redacted credential representation are foundation-only checks; the complete security audit is pending.

## License

The intended application license remains MIT. Dependency license review and `THIRD_PARTY_LICENSES.md` are required before adopting native media, storage, or other significant packages.
