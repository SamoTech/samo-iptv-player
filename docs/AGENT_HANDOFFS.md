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
