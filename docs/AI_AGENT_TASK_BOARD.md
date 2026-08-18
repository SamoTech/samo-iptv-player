# AI Agent Task Board

## Operating rule

Tasks advance only through **inspect → implement → test → analyze → fix → verify → update status → commit → push → remote verification**. A file's existence is not evidence of completion. `DONE` requires implementation plus tests and the required security/platform evidence; otherwise the task remains `IN PROGRESS`, `BLOCKED`, or `PENDING`.

| ID | Priority | Task | Owner | Reviewer | Depends on | Status | Evidence |
|---:|---:|---|---|---|---|---|---|
| 1–7 | 0–1 | Existing reconnaissance, audit, parity, feasibility, architecture decision, bootstrap, initial domain | 00/04/15 | 14/22 | — | DONE | Existing migration documents and commit `d2fd5ab` |
| 8 | 2 | Provider identity, capabilities, configuration, registry, factory, lifecycle, switching, health | 02 | 01/04/07/14 | 7 | IN PROGRESS | `provider_architecture.dart`; registry/factory/generation guard and lifecycle tests pass; persisted registration/use cases remain |
| 9 | 1 | M3U/M3U8 parser, source adapter, mapper, fixtures, URL/security limits | 01/02/18 | 07/08/14 | 8 | IN PROGRESS | `m3u.dart`; deterministic parser/source tests pass; HLS manifest-specific and application integration remain |
| 10 | 1 | Typed Xtream request/response mapping, synthetic transport, auth/catalogue/EPG/resolution | 01/02/18 | 07/14/15 | 8–9 | IN PROGRESS | `xtream.dart`; tests cover auth, live/VOD/Series, seasons, episodes, EPG, timeout, malformed records, and resolution |
| 11 | 1 | Evidence-bounded MAG/Stalker adapter and deterministic protocol laboratory | 01/02/18 | 07/14/15 | 8 | IN PROGRESS | `mag.dart`; live/auth/EPG/resolution and explicit unsupported VOD/Series tests; production compatibility unverified |
| 12 | 1 | Safe bounded XMLTV/EPG parser and source mapping | 01/18 | 07/14 | 8 | IN PROGRESS | `xmltv.dart` with `xml` 7.0.1; bounded local-source, mapping, metadata, timestamp, malformed, and size tests pass |
| 13 | 4 | Versioned persistence, repositories, migrations, transactions, provider-scoped identity | 06 | 8,12 | IN PROGRESS | `storage_contract.dart`; migration/transaction/rollback/library tests pass; production cross-platform database backend pending |
| 14 | 4 | Secure credential/session storage contracts, redaction canaries, cleanup lifecycle | 07/06 | 8,13 | IN PROGRESS | `CredentialStore`, `SessionStore`, volatile test stores, and safe logging canaries pass; native secure-storage adapter pending |
| 15 | 3 | Evidence-based playback backend decision and typed state machine | 03/16 | 8–14 | IN PROGRESS | `playback_contract.dart`; provider-resolved media, controls, buffering, subtitles, recovery, lifecycle, error, and disposal tests pass |
| 16 | 3 | Platform playback implementations and controlled media fixtures | 03/10 | 15 | PENDING | Native backend evaluation and runner-specific validation required |
| 17+ | 7 | UI, platform UX, testing expansion, CI/CD, release, parity, and legacy gates | Assigned by 00 | 14/22 | 8–16 | PENDING | — |

## Current milestone

The current milestone is **IPTV core preservation foundation**. No decorative UI work is allowed to displace provider correctness, secure data boundaries, deterministic fixtures, or playback contracts. The current worktree includes verified provider/protocol, storage/security, and playback-abstraction foundations, but it does not claim production platform playback or full parity.

## Review checklist

Every provider/protocol task must demonstrate protocol-specific behavior, malformed-input handling, safe URL boundaries, provider-scoped identity, no raw JSON in presentation, synthetic fixtures, and comparison with the original Python behavior. Every security-sensitive task must demonstrate redaction before logging and must avoid real credentials. Every platform task must distinguish build, test, artifact, signing, release, and store publication.
