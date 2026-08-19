# Runtime Closure Rerun Audit — 2026-08-19

## Scope and conclusion

This is a **rerun audit**, not the final migration-completion report. It compares the repository at HEAD `3dc423c5e8663578f7c63d9c184ee7e87fd8b3eb` with the attached authoritative specification `pasted_content(3).txt` and the current runtime-closure Todo.

> **Overall status: IN PROGRESS.**
>
> The protocol-aware architecture is implemented. Controlled Web HLS now has application-produced decoded-frame evidence. The migration is not complete because direct MPEG-TS application decode, complete provider-to-media runtime closure, native/device runtime evidence, performance measurements, parity/release closure, and the final R21 audit milestone remain open or blocked.

## Current verified facts

| Area | Current result | Evidence |
|---|---|---|
| Local quality gate | PASS: Dart format unchanged; analyzer clean; 95 Flutter tests passed; Web release build passed; JSON validation passed; diff check passed | Current rerun shell gate on HEAD `3dc423c`; `MIGRATION_STATUS.json` tests section |
| Architecture boundary | PASS: provider adapter → resolved stream → protocol detector → capability/backend resolver → PlaybackEngine → controller/surface; no widget URL protocol branches found by static search | `lib/application/resolved_stream_resolver.dart`, `lib/application/stream_protocol.dart`, `lib/application/playback_capabilities.dart`, `lib/application/playback_contract.dart`, `lib/infrastructure/playback_session_web.dart` |
| Web HLS controlled fixture | **VERIFIED, bounded**: `WebHlsPlaybackEngine`, hls.js 1.7.0/MSE, PlayerScreen `State: playing · frames: 19 · 320×180`, clean error state, manifest → variant → segments → demux → decoder → frame | `docs/evidence/runtime-playback/hls-web-7c58c8f-controlled-hls-clean-2026-08-19.md` |
| Web HLS production/provider scope | NOT_VERIFIED | Same HLS evidence explicitly limits the claim to the local controlled fixture |
| Direct Web MPEG-TS | NOT_VERIFIED / no backend selected; no decoded frame | `docs/evidence/runtime-playback/mpegts-web-c4487a5-controlled-mpegts.md`; `docs/evidence/PLAYBACK_PROTOCOL_MATRIX.md` |
| Web special transports | UNSUPPORTED on Web: RTSP, RTMP, RTP, UDP, SRT | `lib/application/playback_capabilities.dart`; protocol matrix |
| MAG/Stalker Vercel path | Safe boundary verified: production MAG remains unavailable; the deployed UI detects the source, accepts MAC review, shows an explicit unavailable warning, and disables add | `docs/evidence/web-deployment/mag-import-boundary-dfefcd1-2026-08-19.md` |
| Current Vercel deployment | READY for HEAD `3dc423c`; latest deployment URL `samo-iptv-player-b5fzqrfs7-samotechs-projects.vercel.app`; canonical aliases remain active | Vercel deployment inspection on 2026-08-19 |
| Current GitHub workflows | The current HEAD has completed-success runs for Flutter CI, Security, Build Matrix, and Vercel Web validation/health | GitHub runs `32285543995`, `32285544003`, `32285543952`, `32285831389` |
| Security boundary | PASS for the audited scope: no arbitrary IPTV proxy, credential-forwarding proxy, open CORS relay, SSRF endpoint, or token logger added | Static architecture search; backend decision; current code changes |

## Runtime-closure Todo status

| ID | Status after rerun | Audit finding |
|---:|---|---|
| R01 | DONE | Runtime environment and architecture audit recorded; Web/Chromium path exists; native prerequisites are separately recorded. |
| R02 | **PENDING / status requires closure** | Playback runtime instrumentation exists in the controller/backend seams and Web HLS event path, but the Todo row still requires the complete safe stage instrumentation audit, including audio/runtime boundaries. Do not silently promote the row from PENDING without an explicit evidence update. |
| R03 | DONE | Deterministic decoded-frame acceptance is defined and demonstrated by the 19-frame controlled Web HLS observation. |
| R04 | DONE | Controlled HLS completed through the application/provider path using the evidence-justified Web HLS backend. |
| R05 | DONE | media_kit Web failed before segment fetch; isolated hls.js/MSE evidence justified the Web backend repair. |
| R06 | DONE | Rebuilt application repeatedly reproduced 19 decoded frames at 320×180 without the prior false nonfatal-error state. |
| R07 | **BLOCKED_EXTERNAL** | Controlled direct MPEG-TS transport and Smart Import/provider integration passed, but Web produced no decoded frame and native execution lacks a target runner/toolchain. |
| R08 | **PENDING** | Complete M3U, synthetic Xtream, and bounded MAG provider-to-media runtime chains are not all verified. MAG production remains intentionally blocked without authorized portal evidence. |
| R09 | **PENDING** | Vercel startup and MAG boundary are verified; supported M3U/Xtream add→reload persistence and complete deployed HLS/MPEG-TS regression are not closed. |
| R10 | BLOCKED_EXTERNAL | Android SDK/device/emulator unavailable locally. |
| R11 | BLOCKED_EXTERNAL | iOS requires macOS runner/device and signing/runtime prerequisites. |
| R12 | BLOCKED_EXTERNAL | Windows runner/device unavailable. |
| R13 | BLOCKED_EXTERNAL | macOS runner/device unavailable. |
| R14 | BLOCKED_EXTERNAL | Linux native toolchain missing `clang++`, `cmake`, `ninja`, and GTK 3 development libraries; one Linux device is enumerated but native app runtime was not executed. |
| R15 | BLOCKED_EXTERNAL | Native special-protocol runtime evidence is unavailable; Web unsupported outcomes are preserved. |
| R16 | DONE | Existing deterministic tests cover malformed HLS/URI, unavailable/network/HTTP/redirect/size cases, authentication, codec/diagnostic categories, unsupported protocols, and backend-unavailable classification; audit found no need to duplicate fixtures. |
| R17 | DONE | 95-test suite covers provider resolution, backend selection, runtime contracts, health/diagnostic transitions, negative paths, and disposal boundaries; native integration remains runner-blocked. |
| R18 | BLOCKED_EXTERNAL | Web HLS has a decoded frame, but no valid application performance dataset was recorded for startup-to-frame, buffering, recovery, CPU, memory, GPU, throughput, or database impact; native metrics are also unavailable. |
| R19 | DONE | Current protocol matrix records Web HLS VERIFIED only for the controlled fixture, direct Web MPEG-TS NOT_VERIFIED, Web special transports UNSUPPORTED, and native rows NOT_VERIFIED/BLOCKED_EXTERNAL. |
| R20 | DONE WITH DOCUMENTATION CAVEAT | Current README, parity matrix, backend decision, platform status, Todo, migration status, AI-team status, and evidence manifest were updated, but several older immutable HLS-history documents intentionally still describe the pre-repair state. They must not be rewritten stronger; the final audit should clearly supersede them. |
| R21 | **PENDING — LAST MILESTONE** | The existing `docs/FINAL_AUDIT_REPORT.md` is stale: it still says Web HLS has no application decoded frame and identifies itself as a completed prior protocol-phase audit. It must be rewritten only after R02/R08/R09/R18 and all remaining independent gates are reconciled. |

## What is done beyond runtime closure

The Flutter project, domain models, provider application, catalogue/library/EPG/favorites/history foundations, Smart Import, structured HLS parsing, Drift persistence boundary, secure-storage boundary, CI/CD workflows, Web deployment configuration, protocol detector, `ResolvedStream`, backend resolver, health/diagnostic model, and provider protocol integrations are present and locally tested. The current feature-parity matrix correctly keeps most broad IPTV features at `PARTIAL`, `In progress`, `Planned`, or `Deferred` rather than claiming full parity.

The Web persistence implementation is real Drift-backed persistence with SQLite WASM/worker assets and controlled browser hydration evidence for the persisted HLS provider. However, the attached runtime-closure acceptance still requires a fresh supported-provider add→reload regression on the deployed path before declaring provider persistence fully closed. The user’s MAG screenshot is not valid evidence for that supported persistence claim because production MAG authentication is intentionally rejected before the persistence transaction.

## What is not done

The most important missing acceptance evidence is **direct MPEG-TS decoded playback through the application**. The controlled fixture is valid H.264/AAC MPEG-TS and transport works, but that is not a decoded-frame result. The Web resolver now correctly selects no direct-TS backend instead of incorrectly routing it through HLS. Native media_kit direct-TS testing remains blocked by unavailable runners/toolchains.

Complete provider-to-media closure is also not done. M3U controlled Web HLS is verified, but synthetic Xtream HLS/TS application playback and authorized MAG portal-to-media playback are not verified. Production IPTV credentials and unauthorized portal operations remain out of scope.

Native runtime/device closure is not done for Android, iOS, Windows, macOS, or Linux. The current Flutter doctor reports missing Android SDK, missing Chrome executable under Flutter’s expected name, and incomplete Linux native dependencies; the environment has no Apple or Windows runner/device. Hosted artifact builds do not count as runtime or decoded-frame evidence.

Performance and release closure are not done. No valid application resource/performance dataset has been recorded, signing is not configured, no commercial/public production release is claimed, and the final R21 one-file audit has not yet been updated to incorporate the new Web HLS evidence.

## Documentation inconsistencies found

The following are not necessarily errors; several are historical evidence that must remain immutable. They do mean the repository is not yet fully reconciled for R21:

| File | Finding |
|---|---|
| `docs/FINAL_AUDIT_REPORT.md` | Stale current conclusion: says HLS decoded frame was not observed and marks the prior protocol audit P24 as final, while current R03–R06 evidence proves bounded Web HLS frames. |
| `docs/PLAYBACK_BACKEND_DECISION.md` | Current sections describe Web HLS as verified, but an older “Required next gates” sentence still says HLS Web is unresolved. |
| `docs/evidence/protocol-fixtures.md` | Historical Web-build paragraph still calls Web HLS partial; it should remain as historical fixture evidence but must be superseded by the newer runtime evidence. |
| `docs/evidence/HLS_FINAL_FINDINGS.md`, `HLS_PLATFORM_MATRIX.md`, `HLS_COMPATIBILITY_MATRIX.md` | Pre-repair HLS findings remain valid historical snapshots but are not the latest acceptance status. |
| `MIGRATION_STATUS.json` and `AI_TEAM_STATUS.json` | Correctly keep migration in progress, but some historical evidence strings and task labels still reference pre-runtime checkpoints. |

## Final rerun verdict

> **Not complete.**
>
> The current repository is in a defensible **runtime-closure in-progress** state: bounded Web HLS decoded-frame playback is genuinely verified; direct Web MPEG-TS is explicitly not verified; native and special-protocol claims remain conservative; local quality and current hosted checks pass; and the Vercel MAG behavior is correctly explicit and safe. The remaining work is R02 closure, R07/R08/R09/R18, native blockers R10–R15, then a documentation reconciliation and R21 final one-file audit as the last milestone.

## Primary references

1. `pasted_content(3).txt` — attached authoritative specification, especially sections 6, 8, 9, 12–18, 21–25, 27–32, and 41–33.
2. [`docs/FLUTTER_MIGRATION_TODO.md`](../../docs/FLUTTER_MIGRATION_TODO.md) — current dependency-ordered R01–R21 status.
3. [`docs/evidence/PLAYBACK_PROTOCOL_MATRIX.md`](../../docs/evidence/PLAYBACK_PROTOCOL_MATRIX.md) — current protocol/platform matrix.
4. [`docs/evidence/runtime-playback/hls-web-7c58c8f-controlled-hls-clean-2026-08-19.md`](../../docs/evidence/runtime-playback/hls-web-7c58c8f-controlled-hls-clean-2026-08-19.md) — controlled Web HLS decoded-frame evidence.
5. [`docs/evidence/runtime-playback/mpegts-web-c4487a5-controlled-mpegts.md`](../../docs/evidence/runtime-playback/mpegts-web-c4487a5-controlled-mpegts.md) — direct MPEG-TS no-frame evidence.
6. [`docs/evidence/web-deployment/mag-import-boundary-dfefcd1-2026-08-19.md`](../../docs/evidence/web-deployment/mag-import-boundary-dfefcd1-2026-08-19.md) — final Vercel MAG boundary verification.
7. [`docs/PLAYBACK_BACKEND_DECISION.md`](../../docs/PLAYBACK_BACKEND_DECISION.md) — backend selection and platform boundaries.
8. [`MIGRATION_STATUS.json`](../../MIGRATION_STATUS.json) and [`AI_TEAM_STATUS.json`](../../AI_TEAM_STATUS.json) — machine-readable status/blockers.
9. [`https://github.com/SamoTech/samo-iptv-player`](https://github.com/SamoTech/samo-iptv-player) — repository and current HEAD.
