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

## Handoff — Phase 4 hosted CI failure loop

| Field | Record |
|---|---|
| Task | Enforce the new push → wait → inspect → classify → fix → local verify → push → rerun governance rule |
| Status | Hosted failures inspected; local repairs prepared; corrected workflow run pending push |
| Workflow runs | fb756c9: Flutter CI `32201027390` passed; Security `32201027295` failed CodeQL source-scope/autobuild jobs; Build Matrix `32201027372` failed Android API requirement and Linux media_kit native dependency setup while Windows, macOS, and unsigned iOS passed |
| Root causes | Security workflow requested absent JavaScript/TypeScript and unautobuildable C/C++ surfaces. Android `flutter_secure_storage` required compileSdk/API 37 while the project used 36. Linux media_kit CMake could not create imported mpv/epoxy targets because development packages were not installed. |
| Fixes | CodeQL narrowed to GitHub Actions files; Android compileSdk set to 37 and API 37 installation added; Linux workflow adds `libmpv-dev` and `libepoxy-dev`; README, security review, status, and permanent workflow evidence updated. |
| Local verification | Format, analyzer, 46 tests, Web release/bootstrap, workflow structure, artifact syntax, JSON validation, and diff checks passed after the repair. |
| Required next action | Commit and push the repair, wait for all triggered workflows, inspect every matrix job and artifact, and repeat the fix loop until required checks pass or an exact external blocker is documented. |

## Handoff — Phase 4 hosted platform matrix passed

| Field | Record |
|---|---|
| Commit | `7192ecd` pushed to `origin/main` |
| Hosted workflows | Security `32203009225` passed; Flutter CI `32203009223` passed; Build Matrix `32203009254` passed |
| Platform jobs | Android APK/AAB, Web/bootstrap, Linux with media_kit native libraries, Windows, macOS, and unsigned iOS all passed |
| Artifacts | `android-web-release` 131,314,917 bytes; `macos-release` 36,404,928 bytes; `windows-release` 33,812,786 bytes; `ios-unsigned-validation` 14,652,924 bytes; `linux-release` 8,259,204 bytes |
| Remaining gate | The matrix uploaded artifacts but did not yet validate package contents, checksums, or release manifest in a dependent hosted job. `artifact-validation` was added to the Build Matrix and must be pushed and inspected next. |

## Handoff — Phase 4 hosted artifact validation passed

| Field | Record |
|---|---|
| Commit | `78f0d1a` pushed to `origin/main` |
| Hosted workflows | Flutter CI `32203818769`, Security `32203818789`, and Build Matrix `32203818788` all passed |
| Artifact validation | Job `95924064493` downloaded all platform artifacts, validated non-empty packages and manifest JSON, generated `SHA256SUMS` and `release-manifest.json`, and uploaded `validated-artifact-manifest` |
| Manifest | Version `0.1.5+1`; six non-empty packages; exact bytes and SHA256 values recorded in `docs/evidence/github-actions/78f0d1a.md` |
| Acceptance boundary | Hosted compilation and artifact integrity are verified. Runtime playback, Web persistence, device smoke tests, signing/notarization, store publication, and parity remain open. |
| Next task | Implement Smart Import and capability-aware provider setup, then continue responsive application integration with local and hosted gates after every push. |

## Handoff — Phase 4 Smart Import and provider setup

| Field | Record |
|---|---|
| Scope | Smart Import detect → classify → review → validate → add → health workflow and capability-aware provider setup |
| Implemented | `lib/application/smart_import.dart`; real HTTP M3U/Xtream transports with timeout/response-size bounds; evidence-bounded MAG transport; `M3uProviderAdapter`; `HttpProviderFactory`; duplicate identity protection; Riverpod factory composition; responsive setup dialog wired from Settings |
| Provider fields | M3U/M3U8 URL; Xtream server/username/password; MAG/Stalker portal/MAC. Unsupported fields are not shown for the selected type. |
| Local evidence | 58 tests passed; analyzer clean; Web release/bootstrap passed; widget test opens Smart Import and detects a pasted M3U URL; MockClient tests cover transport limits and real M3U factory path. |
| Security boundary | Credentials remain in memory until adapter authentication succeeds; no credentials are written before validation/authentication. URL requests have explicit timeouts and response-size limits. |
| Blockers | No real IPTV credentials were used. Authorized Xtream/MAG remote validation, production MAG compatibility, provider catalogue persistence, playback dispatch, Web persistence, device runtime, and full integration/performance tests remain open. |
| Required next action | Commit and push this milestone, wait for Flutter CI/Security/Build Matrix, inspect every job and artifact, fix any hosted failure, then continue provider switching/catalogue/EPG/library integration. |

## Handoff — 4d3968e hosted retry completed

The previously interrupted hosted verification was retried after GitHub authentication recovered. Commit `4d3968e` passed Flutter CI run `32206655748`, Security run `32206655760`, and Flutter Build Matrix run `32206655751`. The Build Matrix passed Android/Web, Linux, Windows, macOS, unsigned iOS, and its dependent hosted artifact-validation job. Six non-expired artifacts were confirmed through the GitHub API, including `validated-artifact-manifest` (1,174 bytes), `linux-release` (8,475,122 bytes), `android-web-release` (134,169,702 bytes), `macos-release` (37,048,930 bytes), `windows-release` (34,154,732 bytes), and `ios-unsigned-validation` (14,965,572 bytes). The final local retry gate also passed JSON validation, workflow structure validation, shell syntax, formatting, analyzer, 58 tests, Web release/bootstrap validation, and diff checks.

The hosted result does not close the remaining runtime boundaries: no real IPTV credentials were used; production MAG/Stalker compatibility, authorized Xtream/MAG remote checks, native/browser playback, Web persistence, end-user device smoke tests, signing, and full parity remain unverified.

## Handoff — final ee237bd hosted verification

The follow-up evidence commit `ee237bd` passed Flutter CI run `32212355212`, Security run `32212355535`, and Build Matrix run `32212355178`. The six-target matrix and dependent artifact-validation job passed. The final non-expired artifact inventory is recorded in `docs/evidence/github-actions/ee237bd.md`. The hosted retry now has two consecutive successful workflow cycles after the Smart Import implementation. Remaining acceptance blockers are unchanged: authorized real-provider validation, production MAG/Stalker compatibility, native/browser playback runtime, Web persistence runtime, device smoke tests, signing, and full parity closure.


## Handoff — Phase 5 provider management redesign

| Field | Record |
|---|---|
| Task | Complete non-destructive provider switching and lifecycle management before broader product-surface work |
| Status | Local implementation and focused verification passed; full post-change quality gate and hosted verification are pending this milestone push |
| Files modified | `lib/application/provider_architecture.dart`, `lib/application/provider_application.dart`, `test/provider_and_m3u_test.dart`, `test/provider_application_test.dart`, `docs/PHASE5_EXECUTION_PLAN.md`, migration/governance/status documents, and `docs/evidence/DEVICE_SMOKE_MATRIX.md` |
| Implementation | Registry activation is non-destructive; active provider and active generation are tracked; `ProviderResultGuard` rejects stale results after switches/deactivation/replacement; service/controller expose deactivate, refresh-session, and atomic update/re-authentication flows |
| Tests | Targeted provider/M3U/Smart Import suite passed 21 tests; analyzer passed with no issues; full suite, Web release, automation validators, and hosted workflows remain to be run after governance updates |
| Security review | Provider-scoped credentials and sessions remain behind ports; no real credentials or unauthorized services were used; stale results are rejected before application state acceptance; URL and logging boundaries remain unchanged |
| Architecture review | Widgets continue to consume Riverpod application state rather than adapters; registry lifecycle is explicit; inactive-provider edits do not activate the provider; `replace` preserves active identity when an active provider ID changes |
| Blockers | Authorized Xtream/MAG remote validation, production MAG compatibility, native/browser playback, Web persistence assets/runtime, device smoke, signing, release, and full parity remain unverified |
| Commit | Pending provider-management milestone commit and required push → wait → inspect CI gate |
| Next task | Build the provider-manager UI, then continue catalogue/library/player integration and runtime evidence while preserving separate build/runtime/device/release statuses |


## Handoff — Phase 6 Linux workflow hardening

| Field | Record |
|---|---|
| Authority | Attached Phase 6 specification: return to `dcb438e` and move toward runtime product execution |
| Baseline | `dcb438e` remains the last fully green code state; Flutter CI `32215931187`, Security `32215931122`, and Build Matrix `32215931162` passed |
| Historical boundary | `8f0b790` is documented in `docs/evidence/github-actions/8f0b790.md` as cancelled, not green; Linux stalled in `Install Linux desktop dependencies` and dependent artifact validation was cancelled |
| Owner | DevOps/Platform Agent (`AGENT_11_DEVOPS_ENGINEER`) with QA and Documentation review |
| Implementation | `.github/workflows/flutter-build.yml` now uses a 15-minute step timeout, `DEBIAN_FRONTEND=noninteractive`, bounded `apt-get` update/install commands, retries, HTTP(S) and dpkg-lock timeouts, runner/package diagnostics, and explicit `dpkg-query` verification |
| Local verification | Workflow structure validator, extracted Linux shell `bash -n`, artifact-script syntax, JSON validation, and `git diff --check` passed |
| Hosted verification | Pending the required push → wait → inspect cycle for the hardened workflow; no Linux runtime/device/release claim is made |
| Security boundary | Node.js 24-compatible CodeQL v4, Gitleaks v3, checkout v7, upload-artifact v7, and download-artifact v8 remain intact; no security job is disabled |
| Next action | Commit the workflow/governance milestone, push once, inspect Flutter CI, Security, Build Matrix, and all artifacts, then fix and repeat until all required workflows are green |


## Handoff — eb86386 Linux repair hosted gate green

| Field | Record |
|---|---|
| Milestone | Complete bounded Linux dependency-install repair and required hosted verification |
| Commit | `eb86386` |
| Hosted results | Flutter CI `32220701996` SUCCESS; Security `32220701982` SUCCESS; Build Matrix `32220702034` SUCCESS; Android/Web, Linux, Windows, macOS, unsigned iOS, and dependent artifact validation all SUCCESS |
| Root cause history | `8f0b790` stalled in Linux dependency installation; `059acb6` exposed a `dpkg-query` literal-escaped-newline verification bug; `eb86386` corrected it |
| Evidence | `docs/evidence/github-actions/8f0b790.md`, `docs/evidence/github-actions/059acb6.md`, `docs/evidence/github-actions/eb86386.md`, and `docs/evidence/phase6-linux-research.md` |
| Status boundary | Linux hosted build and artifact gate VERIFIED; runtime, device, Web persistence, playback, performance, parity, signing, and release remain unverified/open |
| Next plan | `docs/AI_PHASE_NEXT_EXECUTION_PLAN.md`; first unblocked product work is Smart Import edge cases/provider-manager UI, followed by real catalogues, libraries, player, Web persistence, lifecycle, device smoke, performance, and external project research |


## Handoff — external IPTV reference inspection and acknowledgements

| Field | Record |
|---|---|
| Scope | Read-only inspection of all files in temporary public archives for Kiddac `EStalker` (496 files, 176 text), Kiddac `XStreamity` (615 files, 258 text), and IPTVnator (3,227 files, 3,061 text), plus official repository pages and representative issue history |
| Method | Official GitHub pages/API and codeload archives only; no Git clone, no external code execution, no copied implementation |
| Findings | Protocol-specific portal/account/catalogue separation, receiver/browser/native playback boundaries, EPG and persistence failure modes, stale-request/cancellation patterns, codec/backend limitations, cross-platform feature differences, and security/licensing implications recorded in `docs/EXTERNAL_PROJECT_RESEARCH.md` |
| Licensing | IPTVnator declares MIT and includes `LICENSE.md`; Kiddac EStalker and XStreamity exposed no declared SPDX/license metadata or license file in the inspected repositories, so their code remains a no-copy boundary |
| Attribution | README thanks the maintainers/contributors, links the three projects and research report, distinguishes reviewed concepts from SamoTech implementation, states no code reuse, and avoids partnership/endorsement claims |
| Evidence | `docs/evidence/external-reference-browser-findings.md`, `docs/EXTERNAL_PROJECT_RESEARCH.md`, README, parity matrix, Todo, status JSON, and evidence manifest updated |
| Next task | Smart Import edge cases and provider-manager UI; preserve the green eb86386 hosted gate and run the full post-push workflow gate for the next milestone |
