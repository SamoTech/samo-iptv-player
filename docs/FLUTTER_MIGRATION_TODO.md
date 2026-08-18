# Flutter Migration Todo List

## Status convention

Each task follows the required loop: **inspect → implement → verify → mark complete**. A task is marked `DONE` only when the repository contains the implementation or evidence and a verification command has passed. `BLOCKED` is reserved for an external prerequisite that cannot be solved through repository code or configuration. `IN PROGRESS` means work has started but the verification gate is not yet satisfied.

## Dependency-ordered execution plan

| ID | Specification step | Task | Depends on | Status | Verification evidence |
|---:|---|---|---|---|---|
| 1 | 1 | Repository reconnaissance: inspect history, branches, tags, manifests, source, tests, workflows, packaging, security, and release evidence. | — | DONE | Baseline captured from the original repository in the audit; new target repository was verified empty before implementation. |
| 2 | 2 | Architecture audit: document current runtime boundaries, domain, application, infrastructure, presentation, provider, playback, persistence, security, CI/CD, release process, limitations, and risks. | 1 | DONE | `docs/FLUTTER_MIGRATION_AUDIT.md` |
| 3 | 3 | Feature parity extraction: map existing executable behavior and evidence to planned Flutter behavior, platform, tests, and status. | 1, 2 | DONE | `docs/FLUTTER_FEATURE_PARITY_MATRIX.md` |
| 4 | 4 | Dependency and platform feasibility analysis, including Flutter/Dart version control, playback strategy, native integrations, licensing, and runner constraints. | 1, 2 | DONE | `docs/DEPENDENCY_PLATFORM_FEASIBILITY.md`, `docs/PLATFORM_SUPPORT.md` |
| 5 | 5 | Flutter architecture decision: choose one state-management approach and define dependency direction, modules, platform seams, and native playback abstraction. | 2, 3, 4 | DONE | `docs/FLUTTER_ARCHITECTURE_DECISION.md` |
| 6 | 6 | Bootstrap a genuine multiplatform Flutter project with Android, iOS, Windows, macOS, Linux, and Web targets, and pin the toolchain. | 4, 5 | DONE | Flutter 3.47.0/Dart 3.13.0; generated six target directories; `flutter analyze`, `flutter test`, and `flutter build web --release` passed. Native target builds remain runner-dependent. |
| 7 | 7 | Implement immutable, validated canonical domain models and typed failures. | 5, 6 | DONE | `lib/domain/models.dart`, `lib/core/failures.dart`; analyzer and 8-test suite passed. |
| 8 | 8 | Implement capability-oriented provider contracts, registration, validation, sessions, health, and provider-scoped identities. | 7 | IN PROGRESS | `lib/application/provider_contract.dart` defines the initial adapter/registry contract and URL validator; concrete adapters, persistence, and full lifecycle tests remain. |
| 9 | 9 | Implement secure M3U/M3U8 parsing, URL validation, source isolation, and synthetic fixtures. | 7, 8 | PENDING | Parser and URL-validation tests |
| 10 | 10 | Implement Xtream adapter, request construction, authentication, catalogues, EPG, metadata, and stream resolution with sanitized logging. | 7, 8 | PENDING | Synthetic Xtream server and mapping tests |
| 11 | 11 | Implement evidence-bounded MAG/Stalker adapter and deterministic protocol laboratory without claiming unverified production compatibility. | 7, 8 | PENDING | Protocol fixture and failure-path tests |
| 12 | 12 | Implement XMLTV/EPG parsing and provider/source mapping. | 7, 8 | PENDING | XMLTV parser and application tests |
| 13 | 13 | Implement versioned cross-platform persistence for providers, favorites, history, settings, and migrations. | 7, 8 | PENDING | Database migration and repository tests |
| 14 | 14 | Implement secure credential storage abstraction and platform-specific adapters with documented fallback behavior. | 8, 13 | PENDING | Secure-storage contract and canary tests |
| 15 | 15 | Implement `PlaybackEngine`/`PlaybackController` abstraction and typed playback state machine. | 7, 8 | PENDING | Playback state-machine tests |
| 16 | 16 | Implement platform playback backends behind the common abstraction, including native surface, subtitles, buffering, recovery, and lifecycle. | 15 | PENDING | Platform builds and controlled media fixtures |
| 17 | 17 | Implement responsive Material 3 IPTV shell with provider selector, Live TV, Movies, Series, EPG, Favorites, History, Settings, and Smart Import. | 7, 8, 12, 13, 15 | PENDING | Widget tests and golden tests where useful |
| 18 | 18 | Implement phone/tablet mobile UX, lifecycle, orientation, safe areas, touch, and platform navigation. | 17 | PENDING | Android/iOS builds and widget/integration tests |
| 19 | 19 | Implement desktop UX for Windows, macOS, and Linux, including keyboard/mouse, resizable windows, fullscreen, and conventions. | 17 | PENDING | Desktop builds and platform smoke tests |
| 20 | 20 | Implement Android TV feasibility boundary and D-pad/focus behavior where supported by evidence. | 17, 18 | PENDING | TV-oriented tests or explicit deferral evidence |
| 21 | 21 | Implement Web-specific playback/UI adaptation and document browser/provider limitations. | 15, 17 | PENDING | Web build and generated-asset validation |
| 22 | 22 | Add unit tests for domain, validators, parsers, mappings, search, persistence, capabilities, and playback state. | 7–15 | PENDING | `flutter test` |
| 23 | 23 | Add widget tests for navigation, setup, Smart Import, search, libraries, EPG, details, settings, and player controls. | 17 | PENDING | `flutter test` |
| 24 | 24 | Add integration tests for startup, registration, local M3U, synthetic Xtream, persistence, and controlled playback lifecycle. | 8–16, 22–23 | PENDING | Integration test runner |
| 25 | 25 | Run security review: dependencies, storage, URL/SSRF, files, deep links, HTTP, logging, CodeQL, and secret scanning. | 6–24 | PENDING | Security workflow and reports |
| 26 | 26 | Run performance audit with explicit goals for startup, memory, catalogues, search, artwork, playback, database, and rebuilds. | 13, 17, 22–24 | PENDING | Benchmark results and documented limits |
| 27 | 27 | Add GitHub Actions Flutter CI for formatting, analysis, tests, security checks, and validation. | 6, 22–25 | PENDING | `.github/workflows/flutter-ci.yml` |
| 28 | 28 | Add native build matrix for Android, Windows, macOS, Linux, and Web using correct hosted runners. | 6, 27 | PENDING | `.github/workflows/flutter-build.yml` |
| 29 | 29 | Add tag/manual zero-touch release pipeline with versioning, packaging, signing detection, GitHub Release, and artifact upload. | 27, 28 | PENDING | `.github/workflows/flutter-release.yml` |
| 30 | 30 | Add artifact validation, SHA256 manifest, release manifest, version checks, and platform-specific smoke checks. | 28, 29 | PENDING | Validation scripts and workflow evidence |
| 31 | 31 | Rewrite product documentation and keep it aligned with executable reality. | 2–30 | IN PROGRESS | Initial audit, decision, feasibility, parity, platform, and status documents created; remaining documents pending implementation. |
| 32 | 32 | Execute feature parity gate and classify every feature as Critical, Important, Optional, or Deferred. | 7–31 | PENDING | Updated parity matrix and gate report |
| 33 | 33 | Remove Python/PySide6 legacy only after parity gate passes; preserve historical evidence. | 32 | PENDING | Reviewable cleanup commit |
| 34 | 34 | Run final regression across tests, security, builds, and release validation. | 32–33 | PENDING | Final regression evidence |
| 35 | 35 | Produce a final release through the automated pipeline without manual artifact handling. | 29, 30, 34 | PENDING | GitHub Release and artifacts |
| 36 | 36 | Write the final acceptance report with exact commands, workflows, artifacts, limitations, blockers, and evidence. | 35 | PENDING | `docs/FLUTTER_MIGRATION_FINAL_REPORT.md` |

## First implementation set

The first implementation set covered tasks **1–8 at their current evidence boundary**. Tasks 1–5 are complete as audit/documentation work. Task 6 is complete for project generation, analyzer/test verification, and Web release build; native builds remain assigned to the correct CI runners. Task 7 is complete for the initial canonical model/failure slice. Task 8 is in progress because the contracts and URL validator exist but concrete adapters, registration persistence, and full lifecycle tests do not. No full feature parity or platform support is claimed.

## Source-of-truth rules

The original Python repository remains the behavioral reference until the parity gate passes. The new repository must retain migration records and must not delete or alter the original implementation as a substitute for feature parity. Real provider credentials and unauthorized services are prohibited; all provider and playback validation must use synthetic fixtures or authorized evidence supplied outside the repository.
