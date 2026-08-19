# Agent Decision Records

## ADR-001 — Flutter architecture and state management

**Decision:** feature-first Clean Architecture with Riverpod, immutable domain models, application ports/use cases, infrastructure adapters, and platform implementations. **Reason:** preserves dependency direction and testable lifecycle injection. **Status:** accepted in `docs/FLUTTER_ARCHITECTURE_DECISION.md`.

## ADR-002 — Provider architecture

**Decision:** capability-oriented provider adapters with explicit configuration, registry, factory, transport metadata, session lifecycle, non-destructive activation/deactivation, atomic replacement, and provider-scoped request generations that include active-provider generation. Switching activates another provider without deleting registered providers; stale results are rejected when provider identity, adapter generation, active provider, or active generation changes. **Reason:** prevents protocol JSON and stale async results from leaking into presentation while allowing multiple configured providers to coexist. **Status:** local application implementation and targeted lifecycle/race tests verified; provider-manager UI, runtime/device evidence, and full parity remain.

## ADR-003 — M3U and HLS boundary

**Decision:** extended M3U parser maps into canonical channels/streams; structured M3U8/HLS parsing distinguishes master/media playlists and produces variants/segments for a playback backend. HTTP(S) and explicitly injected local file sources are accepted at their separate source boundaries; arbitrary cookies/headers and unsupported stream transports are not claimed. **Reason:** preserves the original verified boundary without building a complete HLS player inside the parser. **Status:** parser/application tests verified; playback integration remains.

## ADR-004 — Xtream boundary

**Decision:** typed request builder, transport seam, response translation, account/server metadata, catalogue/EPG/resolution contracts, Riverpod catalogue state, and sanitized errors. No real provider calls. **Reason:** preserves Xtream behavior without leaking credentials or raw JSON. **Status:** application integration and synthetic tests verified; persistence/favorites/history/playback dispatch remain.

## ADR-005 — MAG/Stalker boundary

**Decision:** separate evidence-bounded adapter and deterministic laboratory; live/auth/session/EPG/search/resolution only where original evidence supports it. VOD/Series/catch-up remain unclaimed without authorized evidence. **Reason:** production portal compatibility is unresolved in the original repository. **Status:** adapter/laboratory tests verified; production compatibility remains unverified.

## ADR-006 — Persistence

**Decision:** adopt Drift 2.34.3 with drift_flutter 0.3.1 as the production persistence implementation behind the existing `PersistenceStore` contract. The schema uses versioned migrations, indexed provider/favorite/history tables, settings, and database transactions; provider secrets and resolved URLs remain outside ordinary tables. Drift documents transactions, migrations, indexes, typed queries, Android/iOS/macOS/Windows/Linux/Web support, and SQLite foundations [1]. Web requires the documented `sqlite3.wasm` and `drift_worker.js` assets before Web persistence can be claimed [2]. **Status:** implementation verified with real in-memory Drift tests; native/Web artifact validation remains pending.

## ADR-007 — Secure credentials

**Decision:** adopt flutter_secure_storage 11.0.0 behind `SecureKeyValueStore`, `SecureCredentialStore`, and `SecureSessionStore`. The package documents platform secure mechanisms for Android, iOS, macOS, Windows, Linux, and an experimental WebCrypto strategy; Web is explicitly not equivalent to an OS keychain and requires HTTPS/localhost plus security headers [3]. Linux requires libsecret runtime/development support, Windows requires C++ ATL libraries, and macOS/iOS require Keychain Sharing configuration [3]. No SQLite, SharedPreferences, logs, or generic UI Riverpod state stores secrets. **Status:** adapter and canaries verified with an injected in-memory key-value implementation; native platform canaries remain pending correct runners.

## ADR-008 — Playback

**Decision:** no single backend is assumed. A fresh evidence-based evaluation must precede selecting platform implementations. The common state machine is independent of plugin calls. **Status:** pending evaluation.

## ADR-009 — Release

**Decision:** native hosted runners, explicit missing-secret reports, deterministic artifacts/checksums/manifests, and no fabricated signing/store claims. **Status:** existing foundation documents the boundary; workflows pending.

## References

[1]: https://pub.dev/packages/drift "Drift package documentation and cross-platform feature set"
[2]: https://pub.dev/packages/drift_flutter "drift_flutter database opening and Web asset requirements"
[3]: https://pub.dev/packages/flutter_secure_storage "flutter_secure_storage platform behavior, Web limitations, and native prerequisites"


## ADR-010 — Deterministic Linux hosted dependency installation

**Decision:** retain Linux as a required Build Matrix target and harden its dependency-install step with a bounded workflow timeout, noninteractive apt configuration, bounded repository/network/lock waits, transient-repository retries, runner/package diagnostics on failure, and explicit installed-package verification. **Reason:** the cancelled `8f0b790` Build Matrix run stalled indefinitely in `Install Linux desktop dependencies`; removing Linux or weakening the matrix would violate the Phase 6 authority. **Status:** hosted verification is complete at `eb86386` via Flutter CI `32220701996`, Security `32220701982`, Build Matrix `32220702034`, all platform jobs, and dependent artifact validation. Runtime, device, signing, and release claims remain separate and unverified.
