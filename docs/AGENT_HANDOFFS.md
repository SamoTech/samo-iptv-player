# Agent Handoffs

## Handoff record format

Every milestone handoff records: **task**, **status**, **files modified**, **tests**, **security review**, **architecture review**, **blockers**, **remaining limitations**, **commit**, and **next dependency-ready task**.

## Handoff — Phase 3 provider application and HLS integration

| Field | Record |
|---|---|
| Task | Continue from the verified core foundation; integrate application provider use cases, Riverpod catalogue state, HLS parsing, Xtream account/server metadata, dynamic README metadata badges, and document protection |
| Status | Implementation and local verification complete for this milestone; not yet remotely committed at the time this handoff was written |
| Files modified | `provider_application.dart`, `catalog_application.dart`, `hls.dart`, Xtream metadata mapping, provider/catalogue/HLS tests, README, Todo/parity/status/task-board documents, document governance/ownership/protection docs, CODEOWNERS, badge strategy/research |
| Tests | `flutter analyze` passed with no issues; full Flutter suite passed 38 tests; `git diff --check` passed |
| Build | `flutter build web --release` passed; non-empty `build/web/flutter_bootstrap.js` verified |
| Security review | HLS URI scheme/userinfo/size limits tested; provider URL and credential boundaries retained; dynamic badges are repository metadata only; native secure storage, CodeQL, secret scanning, and full SSRF/file/deep-link review remain |
| Architecture review | Widgets consume application state rather than adapters; canonical models remain the presentation boundary; HLS parser produces structured data and does not implement playback; provider-specific DTOs do not cross into application state |
| Blockers | Native runner prerequisites; production database/secure-storage/media backends not selected; no authorized MAG production evidence |
| Commit | Pending milestone commit and remote verification |
| Next task | XMLTV/EPG application refresh and persistence integration, followed by production database and secure-storage decisions |

## Handoff rule

A handoff does not mark a feature complete. Completion is recorded only in `FLUTTER_MIGRATION_TODO.md`, `FLUTTER_FEATURE_PARITY_MATRIX.md`, and `MIGRATION_STATUS.json` after evidence exists and the milestone is pushed.

## Handoff — Responsive shell, production adapters, and automation foundations

| Field | Record |
|---|---|
| Task | Wire the responsive Material 3 IPTV shell, verify the EPG application boundary, record Drift/secure-storage/media_kit adapters, and add CI, security, native build, release, and artifact validation workflows |
| Status | Local implementation and static verification complete for this milestone; hosted workflow runs, native targets, and final parity gate remain open |
| Files modified | `lib/presentation/iptv_shell.dart`, `lib/main.dart`, `test/widget_test.dart`, `test/epg_application_test.dart`, `MIGRATION_STATUS.json`, parity/Todo/status handoff documents, `.github/workflows/flutter-ci.yml`, `.github/workflows/security.yml`, `.github/workflows/flutter-build.yml`, `.github/workflows/flutter-release.yml`, `scripts/validate_artifacts.sh`, `scripts/validate_repository_automation.py`, `docs/SECURITY_REVIEW.md`, `docs/PLATFORM_BUILD_MATRIX.md`, `docs/RELEASE_PIPELINE.md` |
| Tests | `dart format lib test` passed; `flutter analyze` passed with no issues; full Flutter suite passed 46 tests; workflow structure, shell syntax, artifact validator fixture, and `git diff --check` passed |
| Build | `flutter build web --release` passed; non-empty `build/web/flutter_bootstrap.js` verified |
| Security review | Provider URL, HLS scheme/header, credential redaction, Drift secret exclusion, and secure-storage canaries remain verified; CodeQL/dependency review/Gitleaks workflows are configured but hosted results remain pending; deep links and complete SSRF policy remain unimplemented |
| Architecture review | The shell consumes Riverpod application state; persistence, credentials, and playback remain behind ports/adapters; media_kit is selected without claiming native/browser runtime playback; Web persistence assets remain explicit prerequisites |
| Blockers | Correct hosted runners for Android/iOS/Windows/macOS/Linux; controlled media fixtures; Web sqlite assets/runtime test; authorized MAG production evidence; distribution signing and notarization credentials |
| Commit | `cbb2f32` pushed to `origin/main`; remote synchronization verified |
| Next task | Execute hosted workflow/native/runtime gates when prerequisites are available; parity and release remain blocked. The current single audit is `docs/FINAL_AUDIT_REPORT.md`. |
