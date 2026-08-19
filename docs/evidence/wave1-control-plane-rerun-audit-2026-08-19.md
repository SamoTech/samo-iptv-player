# Wave 1 Control Plane Rerun Audit — 2026-08-19

## Executive result

The repository at HEAD `3dc423c5e8663578f7c63d9c184ee7e87fd8b3eb` has a substantial control-plane foundation and current local/hosted green gates, but **Wave 1 is not complete** under `pasted_content.txt`.

The specification’s current-head facts remain accurate: protocol-aware architecture is implemented; controlled Web HLS is verified through `WebHlsPlaybackEngine` with 19 decoded frames at 320×180; direct Web MPEG-TS remains not verified; Web special transports remain unsupported; native playback remains runtime-unverified; 95 tests pass; analyzer/Web build/current hosted checks pass; and Vercel is READY.

## Wave 1 acceptance matrix

| Acceptance criterion | Status | Evidence-backed finding |
|---|---|---|
| 1. One explicit `ProviderConnectionManager` owns lifecycle | **NOT COMPLETE** | Provider lifecycle operations are distributed across `ProviderApplicationService`, registry, and adapters. No dedicated central manager class/state machine was found. Generation guards and stale-result protections exist in surrounding application code. |
| 2. HTTP transport has bounded retry/cancellation/request IDs | **NOT COMPLETE** | GET, timeout, status mapping, response-size limits, and User-Agent/Referer boundaries exist. POST, cancellation, redirect policy abstraction, retry classification/backoff/max retry, request IDs, and full sanitized diagnostics are not complete. |
| 3. Xtream canonical API surface complete for supported scope | **PARTIAL** | Authentication, account/server info, live categories/streams, VOD streams, series/categories/info, seasons/episodes, and short EPG exist in synthetic adapter tests. `get_vod_info`, `get_simple_data_table`, XMLTV provider endpoint, search policy, retry/backoff, catch-up/timeshift, and authorized runtime verification remain open. |
| 4. M3U normalization complete for supported scope | **PARTIAL** | Remote M3U, EXTINF/core TVG/group metadata, per-entry classification, User-Agent/Referer, malformed input, and controlled HLS integration exist. Local playlist, charset breadth, radio, catch-up/catchup-source, and complete metadata closure remain open. M3U is correctly not treated as HLS. |
| 5. Catalogue refresh/cache/invalidate/provider isolation works | **PARTIAL** | Provider-scoped Live/VOD/Series/EPG Riverpod state, search/filter/category, guarded loads, provider switching, and stale-result protections exist. A complete explicit cache/refresh/invalidate/pagination/lazy-load service contract is not evidenced. |
| 6. Persistence create/reload/delete/switch works | **PARTIAL** | Drift tables, migrations, transaction boundaries, Web WASM/worker assets, credential separation, local browser hydration, provider/favorite/history/settings tests exist. A fresh supported-provider deployed create→reload→hydrate→update/delete/switch runtime matrix remains open. |
| 7. EPG is provider-independent | **PARTIAL** | XMLTV and Xtream/MAG-shaped normalization/current-next/application state exist. The complete provider-independent source/refresh/cache/invalidate/channel-mapping service, including M3U `tvg-url`, is not fully closed. |
| 8. Catch-up/timeshift has explicit capability contract | **NOT COMPLETE** | No complete `CatchupCapability`, `CatchupRequest`, `TimeshiftRequest`, or `ArchiveStreamRequest` control-plane contract was found. No fake archive URL is claimed, which is correct but does not satisfy the implementation requirement. |
| 9. No `unresolved.invalid` URL reaches a final application model | **NOT COMPLETE** | `XtreamTranslator` and bounded MAG catalogue objects still use `https://unresolved.invalid/...` placeholders. The specification permits these only in deterministic fixtures; final application models need nullable/unresolved resolution state instead. |
| 10. `ResolvedStream` is the only handoff into playback | **DONE WITH LIMITATION** | Provider adapters resolve through `ResolvedPlayback`/`ResolvedStream`; backend selection occurs below the PlayerScreen; credential-bearing diagnostics are redacted. |
| 11. All deterministic tests pass | **PASS, but coverage is incomplete for Wave 1** | Fresh full suite: 95 tests passed. Missing or incomplete Wave 1 deterministic areas include HTTP POST/cancellation/retry/request ID, concurrent provider connect, catch-up/timeshift contract, and complete persistence matrix. |
| 12. Local quality gate passes | **PASS** | Format, analyzer, tests, Web release build, JSON validation, workflow checks, and `git diff --check` passed in the current rerun. |
| 13. Hosted CI/security/build/Vercel gates pass | **PASS for current HEAD** | Current completed-success runs: Flutter CI `32285544003`, Security `32285543995`, Build Matrix `32285543952`, Vercel Web validation/health `32285831389` and `32285544033`. Current Vercel deployment is READY. |
| 14. Documentation reflects actual implementation | **PARTIAL** | Current matrix/status/Todo/evidence files are conservative and current in many places. The existing `docs/FINAL_AUDIT_REPORT.md` remains stale relative to later Web HLS evidence, and the required `docs/evidence/wave1-control-plane.md` artifact has not been created; a rerun audit artifact is being created instead. |
| 15. Existing Web HLS decoded-frame evidence remains intact | **PASS** | Immutable evidence still records `State: playing · frames: 19 · 320×180` through the controlled provider/application path, with no displayed false nonfatal error. |

## Files changed or added during this audit

No production implementation files were changed. The current working tree already contains two uncommitted audit artifacts from prior reruns and this new report artifact; HEAD remains `3dc423c`. The audit artifacts are:

- `docs/evidence/runtime-closure-rerun-audit-2026-08-19.md`
- `docs/evidence/phase-core-real-playback-rerun-audit-2026-08-19.md`
- `docs/evidence/wave1-control-plane-rerun-audit-2026-08-19.md`

The specification explicitly says to add `docs/evidence/wave1-control-plane.md`; that exact milestone artifact remains **not done** and should be created only after the Wave 1 implementation work and its final gate are complete.

## Component status

| Component | Status |
|---|---|
| Provider registry/adapters | Implemented foundation; lifecycle manager completion open |
| HTTP transport | Basic safe GET path implemented; complete transport/retry contract open |
| Xtream | Synthetic production-shaped foundation; complete API/normalization/runtime closure open |
| M3U | Core remote/parser/per-entry resolution path implemented; local/charset/radio/catch-up breadth open |
| MAG/Stalker | Evidence-bounded lab/provider boundary implemented; production compatibility intentionally unverified |
| Catalogue | Provider-scoped guarded catalogue state implemented; explicit cache/refresh/invalidate/pagination contract open |
| Persistence | Drift/Web storage foundation and local reload evidence implemented; deployed supported-provider runtime matrix open |
| EPG | Parser/application foundation implemented; full provider-independent lifecycle open |
| Catch-up/timeshift | Not implemented as an explicit control-plane contract |
| ResolvedStream | Implemented and used as playback handoff |
| Web HLS | Controlled fixture verified; production/provider HLS not verified |
| Direct MPEG-TS | Web no-backend boundary; decoded runtime not verified |
| Native playback | Blocked by target runners/toolchains/devices; no claims made |

## Next recommended wave

The next wave should remain control-plane-focused, as requested by the attachment. It should first implement `ProviderConnectionManager` over the existing registry/adapters with the required lifecycle state machine, generation/cancellation/concurrency protections, and sanitized diagnostics. It should then complete the transport abstraction with a bounded retry policy, request IDs, cancellation, redirect policy, and POST support. Next, remove `unresolved.invalid` from final application models, complete Xtream/M3U normalization and endpoint breadth, implement the provider-independent catalogue refresh/cache/invalidate contract, close the Drift supported-provider persistence matrix, and add the explicit catch-up/timeshift capability/request types. Only after those checks pass should native MPEG-TS and broader media-runtime work resume.

## Security and non-claims

No generic IPTV proxy, open CORS relay, credential-forwarding service, arbitrary URL fetch endpoint, SSRF mechanism, or token logger was added. No production MAG compatibility, direct Web MPEG-TS decode, native playback, universal HLS, or commercial release is claimed. Existing Web HLS decoded-frame evidence remains bounded to the controlled fixture.
