# Agent Decision Records

## ADR-001 — Flutter architecture and state management

**Decision:** feature-first Clean Architecture with Riverpod, immutable domain models, application ports/use cases, infrastructure adapters, and platform implementations. **Reason:** preserves dependency direction and testable lifecycle injection. **Status:** accepted in `docs/FLUTTER_ARCHITECTURE_DECISION.md`.

## ADR-002 — Provider architecture

**Decision:** capability-oriented provider adapters with explicit configuration, registry, factory, transport metadata, session lifecycle, and provider-scoped generation guards. **Reason:** prevents protocol JSON and stale async results from leaking into presentation. **Status:** implementation in progress; contracts require verification.

## ADR-003 — M3U boundary

**Decision:** extended M3U parser maps into canonical channels/streams; HTTP(S) and explicitly injected local file sources are accepted; arbitrary cookies/headers and unsupported stream transports are not claimed. **Reason:** matches the original verified boundary and security rules. **Status:** implementation in progress.

## ADR-004 — Xtream boundary

**Decision:** typed request builder, transport seam, response translation, account/catalogue/EPG/resolution contracts, and sanitized errors. No real provider calls. **Reason:** preserves Xtream behavior without leaking credentials or raw JSON. **Status:** pending implementation.

## ADR-005 — MAG/Stalker boundary

**Decision:** separate evidence-bounded adapter and deterministic laboratory; live/auth/session/EPG/search/resolution only where original evidence supports it. VOD/Series/catch-up remain unclaimed without authorized evidence. **Reason:** production portal compatibility is unresolved in the original repository. **Status:** pending implementation.

## ADR-006 — Persistence

**Decision:** persistence must use an explicit repository and migration contract; provider secrets and resolved URLs remain outside ordinary tables. Final cross-platform database package selection requires maintenance, license, native-dependency, and Flutter-version evidence before adoption. **Status:** pending final package selection.

## ADR-007 — Secure credentials

**Decision:** platform-aware `CredentialStore` and volatile `SessionStore`; no SQLite, SharedPreferences, logs, or generic UI Riverpod state for secrets. **Status:** pending implementation.

## ADR-008 — Playback

**Decision:** no single backend is assumed. A fresh evidence-based evaluation must precede selecting platform implementations. The common state machine is independent of plugin calls. **Status:** pending evaluation.

## ADR-009 — Release

**Decision:** native hosted runners, explicit missing-secret reports, deterministic artifacts/checksums/manifests, and no fabricated signing/store claims. **Status:** existing foundation documents the boundary; workflows pending.
