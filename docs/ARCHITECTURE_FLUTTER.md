# Flutter Architecture

## Current implementation boundary

The repository now contains a genuine Flutter project generated with Flutter 3.47.0 and Dart 3.13.0 for Android, iOS, Windows, macOS, Linux, and Web. The implemented foundation includes a Riverpod composition root, a canonical domain model, typed failures, an initial provider adapter/registry contract, and a safe HTTP(S) stream URL validator.

The provider adapters, persistence, secure credential stores, playback engines, feature screens, CI/CD workflows, and release automation are not yet implemented. This document describes the actual boundary, not the target state as if it were complete.

## Dependency direction

```text
presentation/features
        ↓
application contracts and use cases
        ↓
domain entities, value objects, and failures

infrastructure/provider, persistence, networking, credentials
        implements inward contracts

platform/media, storage, lifecycle
        implements platform contracts
```

The domain layer currently lives under `lib/domain`. Shared failure taxonomy is under `lib/core`. The first application boundary is under `lib/application`. The Riverpod `ProviderScope` is placed at the composition root in `lib/main.dart`; future providers will be overridden in tests and will not become a substitute for domain or application contracts.

## Canonical domain boundary

`lib/domain/models.dart` defines immutable representations for providers, capabilities, credentials, sessions, categories, channels, streams, movies, series, seasons, episodes, EPG entries, favorites, history, playback requests/resolutions, subtitles, settings, search queries, provider health, and playback state snapshots. Constructors and factories validate required IDs and HTTP(S) URLs where appropriate. Sensitive credential/session string representations are redacted.

Provider JSON, database rows, network clients, and platform plugin objects are intentionally absent from the domain model. Those concerns belong to infrastructure adapters and repository implementations that will be introduced in later tasks.

## Provider boundary

`lib/application/provider_contract.dart` defines `IptvProviderAdapter`, `ProviderRegistry`, and `StreamUrlValidator`. The adapter contract is capability-oriented in intent; concrete adapters must advertise only implemented capabilities and must keep authentication/session state private. The current contract is an interface, not a claim that M3U, Xtream, or MAG/Stalker support has already been migrated.

## Presentation boundary

The current `SamoIptvApp` is a foundation shell. It uses Material 3 dark-first theming and reports only verified toolchain/target/test scope. It does not pretend that provider setup, catalogue browsing, playback, or persistence are implemented. Feature UI will be added only after the corresponding application and infrastructure ports exist.

## Platform boundary

Platform-specific playback, secure storage, filesystem paths, lifecycle, window behavior, and Web media behavior must be implemented behind platform abstractions. Native plugin APIs must not be imported by domain models or generic widgets. Platform support is tracked independently in [`PLATFORM_SUPPORT.md`](PLATFORM_SUPPORT.md).

## Verification

The current foundation passes:

```text
Dart format check
flutter analyze
flutter test (8 tests)
flutter build web --release
```

Native platform builds are not claimed from the Linux sandbox. They require the correct hosted runner and platform toolchain, as recorded in [`FLUTTER_TOOLCHAIN.md`](FLUTTER_TOOLCHAIN.md).
