# Flutter Architecture Decision

## Decision status

**Decision:** use feature-first Clean Architecture with immutable Dart domain models, application use cases, capability-oriented provider ports, infrastructure repositories/adapters, platform abstractions, and a single Riverpod-based dependency/state-management layer.

**Status:** selected for bootstrap; package and version verification remains mandatory once the Flutter SDK is available.

## Context

The existing application already separates domain, application, infrastructure, provider, playback, persistence, and presentation concerns. The migration must preserve those behavioral boundaries while supporting mobile, desktop, Web, and feasible TV interaction. Widgets must not own business logic, issue HTTP requests, access SQLite directly, construct provider URLs, or contain platform-specific media behavior.

## State-management choice

Riverpod is selected over Provider and Bloc/Cubit for this migration because the target requires testable dependency injection, asynchronous provider workflows, lifecycle-aware cancellation/disposal, provider-scoped invalidation, and the ability to override dependencies in unit/widget tests without introducing a second service-locator system. The project will use Riverpod consistently; competing state-management frameworks will not be introduced unless a later evidence-backed decision record supersedes this one.

The selection is not a claim that Riverpod is already installed or verified. The first Flutter bootstrap must pin the package version, run formatter/analyzer/tests, and record the actual dependency and lockfile evidence.

## Dependency direction

```text
presentation/features
        ↓
application/use-cases + DTOs + ports
        ↓
domain/entities + value objects + failures

infrastructure/providers, persistence, networking, credentials
        implements application/domain ports

platform/media, storage, lifecycle
        implements application/platform ports
```

The domain imports no Flutter, Riverpod, database, HTTP, provider, or media package. Application code imports domain contracts and owns orchestration. Infrastructure translates provider payloads into canonical records. Presentation consumes application DTOs and state providers. Platform implementations are selected through dependency injection and are not scattered through widgets.

## Project boundary

The target project must have these top-level boundaries, with feature-first organization inside them where practical:

```text
lib/
  core/
  domain/
  application/
  infrastructure/
  presentation/
  features/
  providers/
  playback/
  persistence/
  platform/
  shared/
  main.dart
```

A feature may contain its own data/application/presentation files, but it must not bypass the global dependency rule. Provider-specific DTOs remain under provider infrastructure. Generic UI receives canonical records and capability-derived view state.

## Domain and failures

Domain models will be immutable and validated at construction. Provider-specific JSON structures will not cross the infrastructure boundary. Typed failures include provider authentication/network/protocol errors, invalid playlist/stream, playback, storage, secure-storage, unsupported-platform, and timeout failures. User-facing copy will be derived from safe failure categories and will never expose raw exceptions or credentials.

## Provider architecture

Providers implement only supported capability interfaces. A registry owns provider identity and lifecycle. Adapters own authentication, sessions, request construction, protocol mapping, stream resolution, and health checks. Capability discovery is explicit. M3U, Xtream, MAG/Stalker, XMLTV, and any future Ministra integration must remain separate adapters.

## Playback architecture

The application will depend on a typed `PlaybackEngine`/`PlaybackController` abstraction. Platform implementations will be selected at composition time. The common contract covers load, play, pause, resume, stop, seek where supported, volume, fullscreen, buffering/state/error, stream metadata, subtitles, lifecycle, and cleanup. No provider URL construction or media plugin API will appear in widgets.

## Persistence and credentials

Persistence is accessed through repositories and migrations, not from UI. Non-secret provider metadata, favorites, history, and settings are stored in a versioned database. Credentials and session material use a secure-storage abstraction. The implementation must reject plaintext credential persistence and must clear provider-scoped sensitive state during provider removal or switching.

## Verification consequences

This decision is accepted only after the following evidence exists:

| Gate | Evidence required |
|---|---|
| Bootstrap | Generated Android, iOS, Windows, macOS, Linux, and Web project files |
| Static quality | Formatter check and analyzer pass |
| State testability | Provider overrides and deterministic async tests |
| Boundary enforcement | Dependency/import checks and code review |
| Platform seam | Native implementations selected behind interfaces |
| Security | Logging canaries, URL validation, secure-storage tests, dependency review |
| Release | CI builds and artifact validation on correct hosted runners |

## Rejected alternatives

A global mutable service locator was rejected because it weakens lifecycle ownership and test isolation. A widget-centric architecture was rejected because it would leak HTTP, persistence, and provider logic into presentation. Multiple state-management systems were rejected because they would create competing lifecycle and dependency rules. A single libVLC implementation for all platforms remains unselected because Web, mobile, native surfaces, licensing, and controlled media evidence must be evaluated per platform.

## References

[1]: https://riverpod.dev "Riverpod documentation"
[2]: https://docs.flutter.dev/app-architecture "Flutter architecture guidance"
[3]: https://github.com/SamoTech/samotech-iptv-player/blob/main/ARCHITECTURE.md "Existing dependency boundaries"
