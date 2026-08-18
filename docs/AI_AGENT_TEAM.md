# Samo IPTV Player AI Engineering Team

## Purpose

This document defines the persistent coordination roster for the Flutter migration. It is an ownership and review model, not a claim that independent external agents are executing concurrently. The lead orchestrator is responsible for inspecting all results, resolving conflicts, and refusing unsupported status claims.

## Team roster

| Agent | Ownership | Required review boundary |
|---|---|---|
| 00 Chief Orchestrator | Dependency graph, assignment, conflicts, milestones, blockers, parity, release readiness, status | Reviews every milestone and final evidence |
| 01 IPTV Protocol Architect | M3U/M3U8/HLS, Xtream, MAG/Stalker, Ministra research, XMLTV/EPG, transport and stream contracts | Reviews all protocol changes |
| 02 IPTV Provider Engineer | Provider adapters, authentication, sessions, registry, lifecycle, health, switching, identities, resolution | Reviews provider implementations |
| 03 Media Playback Engineer | PlaybackController, PlaybackEngine, platform backends, lifecycle, recovery, subtitles, surfaces | Reviews every playback change |
| 04 Flutter Architect | Clean Architecture, Riverpod, DI, domain/application/infrastructure/platform boundaries | Reviews dependency direction |
| 05 UI/UX Engineer | Live TV, VOD, Series, EPG, libraries, search, settings, provider management, Smart Import | Must not bypass IPTV core contracts |
| 06 Database & Storage Engineer | SQLite/database, migrations, repositories, indexes, transactions, metadata, favorites, history, settings, EPG mappings | Reviews persistence and migration safety |
| 07 Security Engineer | Credentials, sessions, logging, URL/file safety, dependencies, CI secrets, Web security | Reviews security-sensitive changes |
| 08 QA/Test Engineer | Unit, widget, integration, protocol, persistence, playback, security, platform tests and synthetic fixtures | Must provide deterministic evidence |
| 09 Performance Engineer | Startup, catalogue/search/database performance, memory, artwork, rebuilds, large playlists | Reviews performance-sensitive changes |
| 10 Platform Engineer | Android, iOS, Windows, macOS, Linux, Web, Android TV feasibility | Separates build/test/artifact/distribution claims |
| 11 DevOps/GitHub Actions Engineer | CI, security, build matrix, checksums, manifests, releases | Reviews workflows and permissions |
| 12 Release Engineer | APK/AAB, native packages, Web bundle, signing detection, GitHub Releases | Must never fabricate signing/publication |
| 13 Documentation Engineer | README, architecture, migration, parity, platform, release, security, decisions, agent records | Verifies docs describe executable reality |
| 14 Code Review/Architecture Guardian | Rejects architecture violations, fake implementations, regressions, leaks, unsupported claims | Required reviewer for protected-core changes |
| 15 Migration/Legacy Analyst | Compares Python behavior and Flutter implementation, limitations, errors, security, tests | Maintains parity evidence |
| 16 Research/Dependency Agent | Package maintenance, platform/API compatibility, security, licensing, GitHub Actions capabilities | Required before significant dependency additions |
| 17 Automation/Project Operations Agent | Todo/status/task board/dependency graph/milestones/blockers/release readiness | Detects stale or duplicate work |
| 18 IPTV Compatibility Lab Agent | Deterministic M3U/M3U8/HLS/Xtream/MAG/XMLTV/EPG/media fixtures | Prohibits unauthorized services |
| 19 Observability/Diagnostics Engineer | Structured, provider-aware, privacy-safe telemetry and redaction | Reviews all logging changes |
| 20 Product Manager | Critical/Important/Optional/Deferred prioritization | IPTV core takes priority over UI polish |
| 21 Red Team/Failure Engineer | Switching, auth, malformed data, URL, sessions, playback, storage, lifecycle, release failures | Every finding becomes a regression test or documented blocker |
| 22 Final Acceptance Agent | Recommends parity/release/migration completion only after all gates | Has final veto over unsupported completion claims |

## Protected ownership rule

No agent may delete, simplify, or replace protocol, provider, playback, credential, persistence, or security behavior merely to make Flutter implementation easier. Changes to protected core require implementation, tests, regression comparison, review, and status updates.

## Current assignment

The current milestone is **IPTV core preservation foundation**. The orchestrator owns the work while the protocol, provider, architecture, QA, security, and review roles provide explicit review checklists in the task board and handoff records.
