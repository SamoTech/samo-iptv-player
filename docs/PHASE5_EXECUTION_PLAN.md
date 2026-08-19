# Phase 5 Execution Plan — Runtime, Product Completion, and Device/Web Validation

**Author:** Manus AI  
**Specification:** `/home/ubuntu/upload/pasted_content.txt`  
**Repository:** `SamoTech/samo-iptv-player`  
**Execution rule:** Every pushed milestone must wait for Flutter CI, Security, Build Matrix, artifact validation, and any applicable Release workflow; failures stop feature work until fixed and re-verified.

## Objective

Advance the verified Flutter foundation toward runtime and product completion without conflating build evidence with runtime evidence. The immediate milestone is to close provider-management state gaps and extend Smart Import edge-case coverage. Subsequent milestones will integrate provider-scoped catalogue state, Live TV/EPG/libraries, playback UI, controlled runtime fixtures, Web persistence, lifecycle evidence, performance measurements, and final parity classification.

## Current evidence

| Area | Verified state | Open boundary |
|---|---|---|
| Repository | `HEAD` and `origin/main` are synchronized at `d36a032` | No uncommitted changes at the start of this plan |
| Local quality | 58 Flutter tests, analyzer, formatter, Web release/bootstrap, workflow validator, shell syntax, JSON, and diff checks passed | New milestone must rerun all relevant gates |
| Hosted CI | Final cycles for `4d3968e`, `ee237bd`, and `d36a032` passed Flutter CI, Security, six-target Build Matrix, and artifact validation | Runtime/device evidence is separate and absent |
| Smart Import | Detect/classify/review/validate/add/health UI and application boundary exist for M3U, Xtream, and evidence-bounded MAG | Invalid M3U/M3U8, cancel/retry/removal, edit, and broader integration coverage remain |
| Provider management | Register/remove/switch/health/capabilities application calls exist | Registry switching is destructive; edit/refresh/session cleanup and race-safe active-provider state require redesign |
| Catalogue/EPG | Riverpod catalogue and EPG refresh wrappers exist | Categories, provider-scoped state, current/next, cache, libraries, resume, and playback dispatch are not integrated |
| Playback | Typed state machine and media_kit adapter compile; lifecycle commands exist | No player surface, platform runtime fixture, browser playback, or device evidence |
| Persistence/security | Drift and secure-storage adapters have deterministic tests | Web runtime assets/browser persistence and native secure-storage canaries remain unverified |

## Dependency order and reordering decision

The specification order is intentionally reordered. **Provider state and persistence integration precede broad UI expansion** because the current registry removes non-selected providers during switching, while the required behavior is to select, activate, deactivate, refresh, clear stale requests, and preserve provider-scoped state safely. Playback UI follows catalogue/provider dispatch so it can receive typed `PlaybackRequest` values rather than fake or presentation-owned URLs. Web persistence and device smoke work follow the corresponding application surfaces. Final parity and release remain last.

## Workstreams and ownership boundaries

| Workstream | Responsible boundary | First deliverable |
|---|---|---|
| Provider application | `provider_architecture.dart`, `provider_application.dart`, typed failures | Non-destructive registry switching, active-provider/session transitions, edit/remove/refresh semantics, race tests |
| Smart Import | `smart_import.dart`, setup dialog, application tests | Malformed M3U/M3U8, unsupported protocol, duplicate, invalid credentials, cancel/retry/removal tests |
| Catalogue/product state | `catalog_application.dart`, EPG application, persistence ports | Provider-scoped categories, loading/error/retry state, current/next EPG, favorites/history/resume use cases |
| Presentation | Shell, provider manager, Live TV/VOD/Series/EPG/library/player widgets | Capability-aware, non-placeholder product surfaces consuming application use cases only |
| Playback | Playback contract, media_kit adapter, player surface | Controlled fixture plan and surface/controller integration; no runtime claim without execution evidence |
| Platform/runtime | Web assets/browser tests, hosted runners, device smoke matrix | Separate BUILD/RUNTIME/DEVICE/RELEASE statuses per target |
| Governance | README, Todo, parity, status, board, handoffs, evidence | Per-milestone addendum and exact workflow/artifact evidence |

## Parallel and sequential execution

Provider registry semantics, Smart Import edge-case tests, and documentation/status preparation may be developed in parallel only when they do not touch the same implementation files. Provider application redesign must be completed and tested before catalogue/provider-switch integration. Catalogue, EPG, favorites/history, and presentation can then proceed in dependency order. Playback surface integration is sequential after typed dispatch exists. Web persistence, lifecycle, and performance evidence are sequential after product surfaces are stable. Each logical milestone ends with local gates, documentation, commit, push, workflow wait, workflow inspection, and repair loop.

## Risks and controls

| Risk | Control |
|---|---|
| Destructive provider switching loses configured providers | Keep registered adapters and model active-provider state separately; add race and session-cleanup tests |
| Credentials leak through proposals/logs/artifacts | Keep typed credentials out of `toString`, logs, and evidence; persist only after validation/authentication |
| Runtime claims are inferred from builds | Maintain separate BUILD VERIFIED, RUNTIME VERIFIED, DEVICE VERIFIED, and RELEASE VERIFIED fields |
| Unverified MAG/Stalker behavior is overstated | Preserve deterministic laboratory and explicit unsupported/compatibility boundary |
| Web Drift assets are incomplete | Add `sqlite3.wasm`/worker configuration only with actual browser execution evidence; document fallback otherwise |
| Media backend is correct only at compile time | Use legal deterministic media fixture and record exact runner/device/browser results |
| Hosted workflows regress after each push | Stop new feature work, inspect all required jobs, fix, commit, push, and wait again |

## Acceptance criteria for the next milestone

The provider-management milestone is accepted only when provider switching is non-destructive, active-provider state is application-owned, stale async results cannot overwrite the active provider, edit/remove/refresh/logout cleanup behavior is covered, Smart Import malformed/cancel/retry/duplicate/credential cases are covered, formatter/analyzer/full tests/Web build pass, all status/governance documents are updated, a commit is pushed, and all required hosted workflows are green with a permanent evidence file.

## Verification commands

```text
/home/ubuntu/flutter/bin/dart format lib test
/home/ubuntu/flutter/bin/flutter analyze
/home/ubuntu/flutter/bin/flutter test
/home/ubuntu/flutter/bin/flutter build web --release
test -s build/web/flutter_bootstrap.js
python3 scripts/validate_repository_automation.py
bash -n scripts/validate_artifacts.sh
jq -e . MIGRATION_STATUS.json
jq -e . AI_TEAM_STATUS.json
git diff --check
```

Hosted verification must inspect Flutter CI, Security, Flutter Build Matrix, the dependent artifact-validation job, and Release when applicable. No real IPTV credentials, unauthorized services, or fabricated traffic/runtime data may be used.

## Rollback strategy

Each milestone is isolated in a logical commit. If local or hosted verification fails, do not begin the next workstream. Revert or amend only the failing milestone after preserving failure evidence, rerun local gates, push the fix, and wait for all required workflows. Historical evidence files are append-only; corrections are new addenda rather than overwrites.

## Expected artifacts

The next milestone should produce updated provider application code, deterministic provider/Smart Import tests, updated Todo/parity/status/AI-board/handoff/README records, and `docs/evidence/github-actions/<commit>.md`. Later milestones must add `docs/evidence/DEVICE_SMOKE_MATRIX.md`, runtime fixture records, Web persistence evidence, performance measurements, and a final Phase 5 audit without claiming unavailable runtime or release evidence.
