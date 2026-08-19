# SamoTech IPTV Player Flutter Migration
## Final One-File Audit Report — Vercel Deployment and HLS Continuation

**Repository:** [`SamoTech/samo-iptv-player`](https://github.com/SamoTech/samo-iptv-player)
**Audited hosted checkpoint:** `d65a70f3eb8d273cafc1b804ebdacbb8bf4e500a` (`chore(todo): prepare final hosted verification checkpoint`)
**Audit date:** 2026-08-19 UTC
**Active Web architecture:** Vercel Git integration with repository-owned Flutter build and health validation
**Verified development URL:** [`https://samo-iptv-player.vercel.app`](https://samo-iptv-player.vercel.app)
**Final status:** **IN PROGRESS — not a commercial production release, not migration-complete, and no universal HLS claim**

## Executive conclusion

The repository contains a genuine Flutter application targeting Android, iOS, Windows, macOS, Linux, and Web. Earlier migration work remains preserved, including canonical domain models, provider-scoped catalogue/library integration, Drift Web assets, lifecycle-aware playback disposal, controlled Web MP4 playback, deterministic IPTV protocol tests, external iptv-org sample classification, and read-only research acknowledgements for Kiddac EStalker/XStreamity and IPTVnator.

The active Web deployment path is now **Vercel**, superseding the earlier Cloudflare design while preserving Cloudflare files as historical evidence. Vercel project `samo-iptv-player` (`prj_jMUCikOT9Y5ybBPNfzfljt0xCydY`) is Git-linked to `SamoTech/samo-iptv-player`. The final checkpoint deployment `dpl_3SXFrjNWjHDcBktn94GB3QLpjwmD` reached `READY`; the public HTTP/static/SPA health checker returned `PASS`; the final checkpoint browser showed the Flutter shell; and the final hosted GitHub gate completed successfully.

The migration must nevertheless remain **IN PROGRESS**. Drift reload persistence was not proven through a provider create/load/reload cycle. HLS parser, MIME, transport, and synthetic fixture evidence is not application decoded-frame evidence. Web HLS end-to-end decoding, public HLS root-cause isolation, native runtime/device testing, signing, and commercial release acceptance remain open.

> **BUILD VERIFIED ≠ RUNTIME VERIFIED ≠ DEVICE VERIFIED ≠ RELEASE VERIFIED.**

## 1. Required workflow and specification interpretation

The requested workflow was followed: **READ → PLAN → EXECUTE → VERIFY → FIX → RE-VERIFY → AUDIT → 1 FILE REPORT**. The attached authoritative specification was read completely, converted into dependency-ordered Tasks 61–75, and executed sequentially wherever the environment and authorization boundary allowed. Existing Tasks 1–60 and their evidence were preserved.

The active specification requires zero-touch Git-driven public Web deployment, exact runtime evidence, COOP/COEP-compatible headers, a public-browser feedback loop, controlled HLS root-cause analysis, explicit Web/native separation, no invented URLs, no real IPTV credentials or unauthorized services, no generic proxy workaround, and no claim that buffering, HTTP 200, parser success, or an opened player equals decoded playback.

## 2. Ordered task audit

| Tasks | Status | Evidence-backed result |
|---:|---|---|
| 1–47 | Prior evidence preserved | Flutter bootstrap, domain/application/infrastructure/presentation layers, provider/catalogue/library/EPG/favorites/history flows, CI/build governance, Smart Import, lifecycle, and prior platform/build evidence remain in the repository. Earlier platform runtime, device, signing, and release boundaries remain explicit. |
| 48–51 | DONE at historical Cloudflare/local boundary | Repository/auth inspection, deployment preparation, local server header fix, 80-test Web gate, and local HTTP health evidence are preserved. Cloudflare is historical and no longer active. |
| 52–53 | SUPERSEDED_BY_VERCEL | The original Cloudflare credential/project blocker is preserved as historical evidence. The active public deployment requirement was completed through the Vercel Git-linked path in Tasks 64–66. |
| 54 | DONE | Safe Settings diagnostics panel and sanitized HLS diagnostic taxonomy are implemented; browser diagnostics rendered and the local suite passed 80 tests. Sensitive provider data is not exposed. |
| 55 | DONE_WITH_BOUNDARY | HLS compatibility/platform/final findings matrices are complete. Deterministic parser and diagnostic boundaries are verified; application HLS decoded-frame and native runtime remain open. |
| 56 | DONE | Deterministic M3U→M3U8 discovery, parser, MIME, transport error, and User-Agent/Referer metadata tests pass; full suite is 80 tests. |
| 57–60 | OPEN/PREVIOUSLY BOUNDED | Controlled HLS runtime acceptance, ordered backend decision closure, phone-browser/runtime feedback, and final prior reconciliation remain open where their evidence was not available. Their current boundaries are incorporated into Tasks 67–75. |
| 61 | DONE | Repository, Git state, Vercel access, existing deployment files, workflows, status metadata, and evidence inventory inspected. Vercel team and no-existing-project state recorded before project creation. |
| 62 | DONE | Official Vercel Git integration, `vercel.json`, rewrite/header, CLI/build, and Flutter/static hosting guidance recorded in `docs/evidence/vercel-official-research.md`; native Git integration selected. |
| 63 | DONE | `vercel.json`, `scripts/vercel_build.sh`, Vercel workflow, SPA rewrite, security headers, WASM MIME, and health checker implemented and locally verified. A hosted safe-directory failure and opaque assertion failure were fixed with evidence-backed iterations. |
| 64 | DONE | Git-linked Vercel project created in the authenticated SamoTech team; automatic main deployment reached Ready. |
| 65 | DONE | Final Vercel health returned `status: PASS`: HTTPS, HTML, Flutter bootstrap, `main.dart.js`, `sqlite3.wasm`, `drift_worker.js`, HLS/WASM MIME contract, COOP, COEP, nosniff, referrer, frame protection, and SPA route probes passed. |
| 66 | DONE_WITH_BOUNDARY | Public browser startup, Live TV shell, Settings, Diagnostics, Provider Manager, and Smart Import rendering were observed without a fatal console exception. Smart Import text detection and credentialed provider creation were not claimed because the available text bridge did not update Flutter state and no credentials were used. |
| 67 | BLOCKED_RUNTIME_INPUT | Deployed Drift assets are present, but provider create/load/reload persistence was not proven. No authorized provider credentials were available, and the public browser automation text bridge did not deliver the synthetic fixture into Flutter application state. |
| 68 | PARTIAL_TRANSPORT_ONLY | A local synthetic H.264/AAC HLS fixture was generated, ffprobe-validated, served with explicit playlist/segment MIME and controlled CORS, and fetched successfully. Samo application demux/decode/decoded-frame evidence and native runtime evidence are absent. |
| 69 | BLOCKED_AUTHORIZED_FIXTURE | Public HLS root-cause isolation across manifest, variant, segment, CORS, MIME, codec, MSE/media_kit, authentication, geo, and provider stages requires an authorized application fixture path. No generic proxy or unsupported fallback was added. |
| 70 | DONE | Static security boundary passed: no tracked `.vercel`/`.env` files, no deployment secret values, no auth-bearing proxy patterns, required Vercel headers/rewrite valid, no credentials in diagnostics, and no unrestricted IPTV proxy. |
| 71 | DONE_PRE_AUDIT | README, Vercel decision, Todo, migration status, AI-team status, evidence manifest, playback decision, HLS findings, deployment evidence, and browser evidence reconciled. This report is the reserved final audit artifact. |
| 72 | DONE | README contains the actual verified development URL and deployment identity only after successful deployment; it makes no commercial production-release claim. |
| 73 | DONE | Machine-readable and Markdown deployment evidence exists for the failed repair loop, successful 116f65a deployment, and final d65a70f hosted checkpoint. |
| 74 | DONE | Final checkpoint d65a70f received six successful GitHub records, including Flutter CI, Security, Build Matrix/artifact validation, and three Vercel validation/health records. Final Vercel deployment reached Ready and final public health passed. |
| 75 | DONE | This report is the final one-file audit. It records completed work, verification, changes, exact blockers, remaining actions, and final status without declaring unsupported completion. |

## 3. Changes made

| Area | Changes |
|---|---|
| Vercel deployment | Added root `vercel.json`, repository-owned `scripts/vercel_build.sh`, active `.github/workflows/vercel-deploy.yml`, SPA fallback, COOP/COEP/security headers, WASM MIME, source/build validation, automatic deployment callback validation, and public health checking. |
| Deployment migration | Replaced Cloudflare as the active architecture with Vercel Git integration. Preserved the former Cloudflare workflow under `docs/evidence/historical/cloudflare/` as explicit superseded history. |
| Deployment health | Extended `scripts/validate_web_deployment.py` for actual URL metadata, assets, MIME, security headers, SPA routes, and machine-readable limitations. Captured the initial hosted failures, targeted repairs, successful Ready deployment, and final health. |
| Browser evidence | Captured final shell startup and detailed public Settings, Diagnostics, Provider Manager, Smart Import, and no-fatal-console observations. Input, persistence, HLS, device, and native boundaries remain explicit. |
| HLS engineering | Added official FFmpeg/RFC/media_kit research, `scripts/generate_hls_fixture.sh`, `scripts/serve_hls_fixture.py`, synthetic H.264/AAC fixture evidence, local transport/MIME/CORS evidence, and updates to the compatibility matrix, final findings, and playback backend decision. |
| Diagnostics and tests | Preserved the safe HLS taxonomy, Settings diagnostics panel, deterministic discovery/MIME/transport/header tests, and the final 80-test suite. |
| Governance and documentation | Reconciled `README.md`, `FLUTTER_MIGRATION_TODO.md`, `MIGRATION_STATUS.json`, `AI_TEAM_STATUS.json`, `EVIDENCE_MANIFEST.json`, `WEB_DEPLOYMENT_DECISION.md`, `PLAYBACK_BACKEND_DECISION.md`, HLS findings, and this report. |

## 4. Verification results

### 4.1 Final local gate

The final local gate passed in `/home/ubuntu/samo-iptv-player`:

```text
dart format lib test                         PASS; 53 files, 0 changed
flutter analyze                              PASS; no issues
flutter test                                 PASS; 80 tests
flutter build web --release                  PASS
Flutter Web assets                           PASS; bootstrap, main.dart.js, sqlite3.wasm, drift_worker.js
Vercel/HLS script syntax                     PASS
Repository automation validation              PASS; 5 workflows valid
Artifact script syntax                        PASS
Migration/AI/evidence JSON                   PASS
Controlled HLS fixture                        PASS; H.264/AAC, 3 segments, ffprobe
Vercel configuration/security checks          PASS
 git diff --check                             PASS
```

The Web build emitted Flutter’s standard non-fatal WASM dry-run advisory and completed successfully. Full local details are in `docs/evidence/vercel-local-gate-116f65a.md`.

### 4.2 Final hosted gate

For exact SHA `d65a70f3eb8d273cafc1b804ebdacbb8bf4e500a`, the following six GitHub records completed successfully:

| Workflow | Run ID | Result |
|---|---:|---|
| Flutter CI | 32258125161 | SUCCESS |
| Security | 32258125263 | SUCCESS |
| Flutter Build Matrix | 32258125160 | SUCCESS; Android APK/AAB, Web, Linux, Windows, macOS, unsigned iOS, artifact/checksum validation |
| Vercel Flutter Web validation and health | 32258125294 | SUCCESS |
| Vercel Flutter Web validation and health | 32258426659 | SUCCESS |
| Vercel Flutter Web validation and health | 32258785997 | SUCCESS |

Only this final Todo-list checkpoint was waited on and inspected. Intermediate hosted runs were not treated as checkpoints.

### 4.3 Final Vercel runtime

The final deployment identity is:

| Field | Result |
|---|---|
| Vercel project | `samo-iptv-player` (`prj_jMUCikOT9Y5ybBPNfzfljt0xCydY`) |
| Team | `SamoTech's projects` (`team_ANIj6VuKVOFW91ObGKAr5HIZ`) |
| Deployment | `dpl_3SXFrjNWjHDcBktn94GB3QLpjwmD` |
| Commit | `d65a70f3eb8d273cafc1b804ebdacbb8bf4e500a` |
| Deployment URL | `https://samo-iptv-player-3eerjhfp4-samotechs-projects.vercel.app` |
| Stable development URL | `https://samo-iptv-player.vercel.app` |
| State | `READY`; development/test runtime only |

The final public health checker returned `PASS`. Root HTML, Flutter bootstrap, `main.dart.js`, `sqlite3.wasm`, and `drift_worker.js` returned HTTP 200. WASM MIME and required COOP/COEP/nosniff/referrer/frame headers passed. SPA probes for Live TV, Movies, Series, EPG, Favorites, History, Provider Management, Smart Import, and Player returned HTTP 200 HTML. The machine-readable result is `docs/evidence/web-deployment/d65a70f3eb8d273cafc1b804ebdacbb8bf4e500a.json`.

The final browser check showed the initial blank bootstrap viewport followed by the visible Live TV shell, search field, navigation rail, and truthful no-provider message. The detailed Settings/Diagnostics/Provider Manager/Smart Import rendering evidence is preserved in `docs/evidence/web-deployment/116f65ac436949522805470c9fbf61e5ab709913-browser.md`; final d65 startup evidence is in `docs/evidence/web-deployment/d65a70f3eb8d273cafc1b804ebdacbb8bf4e500a-browser.md`.

### 4.4 HLS and playback status

| Stage | Result | Meaning |
|---|---|---|
| M3U/M3U8 discovery/parser | PASS | Deterministic parser and URL-resolution coverage; not playback proof |
| MIME/transport/error/header tests | PASS | Manifest/TS/fMP4 classification, bounded transport, 3xx/5xx classification, and explicit User-Agent/Referer metadata mapping |
| Synthetic HLS fixture generation | PASS | Six-second local H.264/AAC VOD playlist, three MPEG-TS segments, ffprobe-valid streams |
| Synthetic HLS HTTP transport | PASS | Playlist MIME, segment MIME, controlled CORS, manifest references, and non-empty bytes |
| Samo Web MP4 | PASS | Prior controlled decoded-frame baseline |
| Samo Web HLS decoded frame | NOT VERIFIED | No application HLS decoded frame observed |
| Native HLS decoded frame | NOT VERIFIED | No Android, iOS, Windows, macOS, or Linux runtime/device evidence |
| iptv-org HLS samples | EXTERNAL/UNRESOLVED | 403/geo-blocking/buffering observations are not global Samo HLS failure evidence |
| Fallback backend | NOT JUSTIFIED | No demonstrated media_kit compatibility gap from an authorized application fixture |

The root-cause investigation remains split across manifest classification, variant selection, URL resolution, HTTP headers, CORS, redirects/TLS, MIME, codecs/demux, segment delivery, authentication/session headers, signed URLs/cookies, geo/provider availability, browser capability/MSE, and media_kit Web/native behavior. No generic proxy, credential-forwarding service, or unsupported fallback was introduced.

### 4.5 Platform status

| Platform | Build | Runtime | Device | Release |
|---|---|---|---|---|
| Android | Final hosted matrix PASS | NOT TESTED | NOT TESTED | No; unsigned/unpublished |
| iOS | Final unsigned hosted validation PASS | NOT TESTED | NOT TESTED; signing unavailable | No |
| Windows | Final hosted build PASS | NOT TESTED | NOT TESTED; Windows host unavailable | No |
| macOS | Final hosted build PASS | NOT TESTED | NOT TESTED; macOS/Xcode unavailable | No |
| Linux | Final hosted build PASS with dependency hardening | NOT TESTED locally | NOT TESTED | No |
| Web | Final hosted build and HTTP health PASS | Shell/Settings/Diagnostics/Provider Manager/Smart Import rendering observed; Drift reload and HLS not verified | Phone-browser loop not completed | Development/test URL only; no production release |

## 5. Exact blockers and remaining actions

| Blocker | Exact reason | Required next action |
|---|---|---|
| Drift Web persistence | No provider create/load/reload cycle was completed; no authorized provider credential was available and the available browser text-editing bridge did not update Flutter application state with the synthetic fixture. | Run a real phone browser or Flutter-compatible input harness with a synthetic/authorized fixture, then verify create, reload, and persistence without logging secrets. |
| Smart Import runtime input | Dialog rendering passed, but source detection and `Validate and add` were not submitted because the input bridge did not deliver text to Flutter and no real credentialed source may be used. | Use a controlled browser input path or an authorized fixture; record detection/classification and add behavior separately. |
| Application HLS decode | Local fixture generation and HTTP transport passed, but the Samo media backend did not produce an HLS decoded frame. | Connect the controlled fixture through a verified application input path and evidence provider resolution, manifest, variant, segments, demux/decode, and decoded frame. |
| Public HLS root cause | No authorized public HLS fixture was available to isolate CORS, headers, MIME, redirects, codec, MSE/media_kit, authentication, geo, or provider stages. | Use authorized fixtures and the safe diagnostic taxonomy; do not add a generic proxy or claim unsupported fallback. |
| Native runtime/device evidence | The sandbox cannot provide Android/iOS/Windows/macOS devices or all target-native prerequisites. Hosted builds are not runtime/device evidence. | Execute target-specific runtime, device, playback, lifecycle, surface, subtitle, recovery, and performance tests on authorized runners/devices. |
| Phone-browser loop | Public Web deployment is verified, but a real physical-phone test was not executed in this environment. | Open the stable Vercel development URL on a phone and record startup, responsive layout, Settings, Smart Import, persistence, and playback observations. |
| Release/signing | No commercial production release, store publication, signing, notarization, or distribution acceptance was requested or evidenced. | Configure owner-controlled signing and distribution gates only when explicitly authorized; keep the current URL development/test-only. |
| Earlier migration parity | Existing prior Todo rows still carry broader native UX, device, release, and parity boundaries. | Continue the dependency-ordered Todo List; do not mark the migration complete from this Web/HLS continuation. |

## 6. Final status

The final hosted checkpoint is **GREEN for the verified CI/build/security/Vercel HTTP/static contract**. The public development URL is real and may be used for further testing:

> [`https://samo-iptv-player.vercel.app`](https://samo-iptv-player.vercel.app)

The overall migration is **IN PROGRESS**. The repository does not claim provider persistence, phone-browser completion, native runtime support, decoded HLS playback, universal HLS compatibility, signing, store publication, or a commercial production release. The exact evidence and limitations are recorded in the attached deployment, browser, HLS, status, and manifest artifacts.

## References

[1]: https://vercel.com/docs/git/vercel-for-github "Vercel for GitHub"
[2]: https://vercel.com/docs/project-configuration/vercel-json "Vercel project configuration"
[3]: https://vercel.com/kb/guide/why-is-my-deployed-project-giving-404 "Vercel SPA rewrite guidance"
[4]: https://ffmpeg.org/ffmpeg-formats.html "FFmpeg formats and HLS muxer"
[5]: https://datatracker.ietf.org/doc/html/rfc8216 "RFC 8216 — HTTP Live Streaming"
[6]: https://github.com/media-kit/media-kit "media_kit repository and usage"
[7]: https://docs.flutter.dev/platform-integration/web/wasm "Flutter WebAssembly guidance"
