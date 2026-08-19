# AI Agent Task Board

## Operating rule

Tasks advance only through **inspect → implement → test → analyze → fix → verify → update status → commit → push → remote verification**. A file's existence is not evidence of completion. `DONE` requires implementation plus tests and the required security/platform evidence; otherwise the task remains `IN PROGRESS`, `BLOCKED`, or `PENDING`.

| ID | Priority | Task | Owner | Reviewer | Depends on | Status | Evidence |
|---:|---:|---|---|---|---|---|---|
| 1–7 | 0–1 | Existing reconnaissance, audit, parity, feasibility, architecture decision, bootstrap, initial domain | 00/04/15 | 14/22 | — | DONE | Existing migration documents and commit `d2fd5ab` |
| 8 | 2 | Provider identity, capabilities, configuration, registry, factory, lifecycle, switching, health | 02 | 01/04/07/14 | 7 | IN PROGRESS | `provider_architecture.dart` plus Riverpod `provider_application.dart`; non-destructive register/remove/switch/deactivate/update/refresh/validate/health/capabilities lifecycle, active-generation stale-result guards, atomic identity replacement, and targeted tests pass; provider-manager UI and runtime evidence remain |
| 9 | 1 | M3U/M3U8 parser, source adapter, mapper, fixtures, URL/security limits | 01/02/18 | 07/08/14 | 8 | IN PROGRESS | `m3u.dart` plus `hls.dart`; master/media, variants, bandwidth, resolution, codecs, segments, relative URL, sequence, duration, size, and credential tests pass |
| 10 | 1 | Typed Xtream request/response mapping, synthetic transport, auth/catalogue/EPG/resolution | 01/02/18 | 07/14/15 | 8–9 | IN PROGRESS | `xtream.dart`; account/server metadata and protocol tests pass; Riverpod catalogue loads canonical live/VOD/Series/EPG/search; persistence/favorites/history/playback dispatch remain |
| 11 | 1 | Evidence-bounded MAG/Stalker adapter and deterministic protocol laboratory | 01/02/18 | 07/14/15 | 8 | IN PROGRESS | `mag.dart`; live/auth/EPG/resolution and explicit unsupported VOD/Series tests; production compatibility unverified |
| 12 | 1 | Safe bounded XMLTV/EPG parser and source mapping | 01/18 | 07/14 | 8 | IN PROGRESS | `xmltv.dart` with `xml` 7.0.1; parser tests pass; application refresh/cache/current-next UI state remains |
| 13 | 4 | Versioned persistence, repositories, migrations, transactions, provider-scoped identity | 06 | 8,12 | IN PROGRESS | `storage_contract.dart`; migration/transaction/rollback/library tests pass; production cross-platform database backend pending |
| 14 | 4 | Secure credential/session storage contracts, redaction canaries, cleanup lifecycle | 07/06 | 8,13 | IN PROGRESS | Credential/session contracts, volatile stores, and SafeLogger canaries pass; native secure-storage adapter pending |
| 15 | 3 | Evidence-based playback backend decision and typed state machine | 03/16 | 8–14 | IN PROGRESS | `playback_contract.dart` state-machine tests pass; backend decision document and platform engines pending |
| 16 | 3 | Platform playback implementations and controlled media fixtures | 03/10 | 15 | PENDING | Native backend evaluation and runner-specific validation required |
| 17 | 2 | Responsive IPTV shell: provider manager, Smart Import, Live TV, VOD, Series, EPG, libraries, settings, player | 05/04/02 | 14/22 | 8–16 | IN PROGRESS | Responsive shell and Smart Import setup are wired and tested; provider manager, catalogues, libraries, player surface, and platform lifecycle remain |
| 18 | 6 | Document governance, ownership, protected-doc register, CODEOWNERS, evidence manifest | 00/14/18 | 07 | 1–17 | IN PROGRESS | `DOCUMENT_GOVERNANCE.md`, `DOCUMENT_OWNERSHIP.md`, `PROTECTED_DOCUMENTS.md`, `.github/CODEOWNERS`, badge research; manifest pending milestone commit |
| 19 | 7 | CI, security, performance, release, badges, traffic/privacy review | 09/10/11/12/13/20 | 07/14/22 | 8–18 | IN PROGRESS | dcb438e Flutter CI, Security, Build Matrix, artifact validation, and Node.js 24 action modernization are green; 8f0b790 is preserved as cancelled; Linux dependency-install hardening is locally verified and awaits the required hosted gate. |

## Current milestone

The current milestone is **Phase 6 return to the last green code state and runtime product execution**. `dcb438e` is the last fully green code state; `8f0b790` is a cancelled run and is not a green gate. The DevOps owner is first hardening Linux dependency installation with bounded timeouts, noninteractive apt behavior, diagnostics, retries, and package verification. Once the hosted gate is green, the dependency-ready product sequence is provider-manager UI, real catalogue/library/player integration, Web persistence runtime, platform lifecycle, device smoke, performance, and final parity. No decorative UI work may displace provider correctness, deterministic fixtures, security boundaries, playback contracts, or hosted verification.

## Review checklist

Every provider/protocol task must demonstrate protocol-specific behavior, malformed-input handling, safe URL boundaries, provider-scoped identity, no raw JSON in presentation, synthetic fixtures, and comparison with the original Python behavior. Every security-sensitive task must demonstrate redaction before logging and must avoid real credentials. Every platform task must distinguish build, test, artifact, signing, release, and store publication.
