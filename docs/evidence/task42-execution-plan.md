# Task 42 Execution Plan — Full IPTV Catalogue and Library Integration

## Objective

Task 42 will connect the existing provider adapters, application contracts, canonical domain models, persistence ports, Riverpod state, responsive Material 3 presentation, and playback-controller boundary into a usable end-to-end catalogue and library experience. The implementation must provide real provider-backed Live TV, VOD, Series, EPG, Favorites/Library, History, and resume integration using synthetic or authorized fixtures only. Task 43 runtime playback and Web persistence runtime verification remain separate and must remain open.

## Current state

Task 41 is complete. The repository is at `origin/main` commit `426a247`, with Task 41 implementation and hosted evidence recorded. The current application already provides a real `IptvProviderAdapter` contract, M3U/Xtream transports, an evidence-bounded MAG boundary, canonical `Channel`, `Movie`, `Series`, `Season`, `Episode`, `EpgEntry`, `Favorite`, and `HistoryEntry` models, a Riverpod `CatalogController`, XMLTV application service, Drift persistence for providers/favorites/history/settings, secure credential/session ports, provider lifecycle generation guards, a `PlaybackController`, and a responsive shell. The current catalogue UI is still a thin list/status surface and Favorites/History are placeholders; provider-scoped application integration is therefore the primary gap.

## Dependency order

The implementation proceeds in five dependency layers. First, introduce provider-scoped catalogue state and application services that load categories, Live TV, VOD, Series, seasons, episodes, and provider EPG through the existing adapter contract, with generation guards and explicit loading/empty/error/retry states. Second, introduce library and history application services/controllers over `PersistenceStore`, enforcing provider-plus-content-type-plus-canonical-ID identity and cleanup on provider deletion. Third, integrate XMLTV/provider EPG mapping and cache semantics into provider-scoped EPG state without manufacturing programmes. Fourth, connect catalogue and library state to Live TV, Movies, Series, EPG, Favorites, and History screens, including details and search/filter interactions. Fifth, connect stream resolution to the existing `PlaybackController` boundary and resume decisions without claiming playback runtime verification.

## Agent assignments and ownership

| Role | Responsibility | Completion evidence |
|---|---|---|
| Orchestrator | Dependency graph, acceptance gate, milestone coordination | This plan, decisions, final Task 42 evidence |
| IPTV Protocol Agent | Preserve adapter contracts, provider DTO isolation, protocol/error boundaries | Provider integration fixtures and architecture review |
| Provider Agent | Provider-scoped catalogue loading, capability checks, generation/race protection | Application/controller tests |
| Flutter Architect | Riverpod state boundaries and cross-layer enforcement | Analyzer, architecture review, state tests |
| Database Agent | Favorites/history/library persistence, reload, deletion cleanup, migrations | Drift and persistence integration tests |
| UI Agent | Responsive catalogue, details, search, empty/error/retry/navigation flows | Widget and navigation tests |
| Playback Agent | Resolve Stream to `PlaybackController` boundary and resume policy only | Boundary tests; runtime remains unverified |
| QA Agent | Synthetic integration, provider-isolation, search, lifecycle, widget regression | Full local test suite and integration evidence |
| Security Agent | Secret, URL, provider identity, history/favorite, EPG, and logging review | Security checklist and scan results |
| Performance Agent | Bounded lists, lazy rendering, search complexity, preliminary observations | `task42-performance-baseline.md` if measurements are collected |
| Documentation Agent | README, TODO, parity, status, task board, handoff, evidence updates | Documentation diff and evidence manifest |
| Architecture Guardian | Verify widgets do not call HTTP, Drift, secure storage, DTOs, or native playback directly | Review checklist and tests |

## Parallel and sequential work

Independent preparatory work may proceed conceptually in parallel: application-state design, persistence-service design, UI state mapping, and security/test fixture design. Integration must remain sequential: provider-scoped application contracts before controllers; controllers and persistence services before widgets; provider EPG/cache mapping before EPG context UI; and all implementation before the local quality gate and hosted push gate. No work on Task 43 begins while Task 42 workflows or acceptance criteria remain open.

## Acceptance criteria

Task 42 may be marked DONE only when provider-backed Live TV categories/channels/search/favorites/EPG context, VOD catalogue/search/details/favorites/history/resume, Series catalogue/search/details/seasons/episodes/favorites/history/resume, EPG refresh/mapping/current-next/cache, persistent provider-scoped library/history, provider switching/deletion isolation, loading/empty/error/retry states, navigation, integration/widget tests, security review, local verification, documentation, hosted Flutter CI, Security, Build Matrix, and dependent artifact validation are all evidenced. Playback may be classified as **integrated at the controller boundary**, but playback runtime verified, Web persistence runtime verified, device verified, release verified, and final parity remain open.

## Test plan

Tests will cover provider registration and activation; Live TV, VOD, Series, seasons, episodes, EPG, favorites, history, resume rules, provider isolation, provider deletion cleanup, provider switching races, search with empty/partial/case-insensitive/special-character/no-result/duplicate/large synthetic catalogues, loading/empty/error/retry states, navigation/back/deep navigation, persistence create/read/update/delete/reload, XMLTV valid/missing/unknown/malformed/timezone/empty/refresh-failure/cache cases, and resolve-stream-to-PlaybackController boundary behavior. Only synthetic adapters, deterministic fixtures, and authorized local sources are permitted.

## CI requirements

Before the implementation commit, run Dart formatting, analyzer, all Flutter tests, added integration/widget tests, Web release build with non-empty bootstrap, repository automation validation, workflow validation, artifact script syntax validation, governance JSON validation, and `git diff --check`. After every code or workflow push, wait for and inspect Flutter CI, Security, Build Matrix, every platform job, and dependent artifact validation. Any failure must be classified, repaired at root, locally re-verified, re-pushed, and hosted-verified green. Documentation-only evidence pushes may follow the confirmed user-approved no-wait policy.

## Runtime evidence requirements

Task 42 evidence must distinguish application integration from runtime playback, device, Web persistence, and release evidence. It must explicitly state that no real IPTV credentials or unauthorized provider was used, that media_kit runtime is not verified unless an actual authorized fixture runs, and that Web persistence runtime remains a Task 43 requirement.

## Risks and mitigations

The primary risks are stale provider responses, provider-state leakage, unbounded catalogue rendering, accidental secret exposure, persistence identity collisions, malformed provider data, and confusing unsupported capabilities with empty catalogues. Mitigations are existing provider generation guards, provider-scoped canonical identities, bounded/lazy UI lists, sanitized diagnostics, transactional persistence and deletion cleanup, typed failures, capability-aware states, and synthetic integration fixtures.

## Rollback strategy

Each implementation layer remains isolated behind existing application ports. If a layer fails, revert the latest layer commit while preserving prior Task 41 and historical evidence, or disable only the new presentation route while retaining tested application contracts. Never weaken provider validation, remove supported platform jobs, delete historical failure evidence, or claim a skipped runtime path as verified. Every rollback or repair is recorded in `docs/AGENT_DECISIONS.md` and the evidence manifest.

## Official guidance used

The implementation will retain explicit application-level loading/error/empty/retry state rather than relying on experimental Riverpod offline persistence or mutation APIs. Riverpod 3 documents experimental persistence and mutations, automatic retry, and `Ref.mounted` lifecycle checks; this supports keeping the existing explicit Notifier state and adding mounted/generation guards around asynchronous catalogue operations [1]. Drift’s transaction guidance requires awaiting every database operation inside a transaction and keeping writes atomic; Task 42 persistence services will follow that rule and continue using the repository’s transactional `PersistenceStore` boundary [2].

## References

[1]: https://riverpod.dev/docs/whats_new "Riverpod 3.0 changes and lifecycle guidance"
[2]: https://drift.simonbinder.eu/dart_api/transactions/ "Drift transactions"
