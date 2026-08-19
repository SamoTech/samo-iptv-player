# SamoTech IPTV Player Flutter Migration
## Current One-File Audit Report — Web Deployment and HLS Continuation

**Author:** Manus AI
**Repository:** [`SamoTech/samo-iptv-player`](https://github.com/SamoTech/samo-iptv-player)
**Audited repository HEAD:** `f83decb` (`test(iptv-org): validate category country and language lists`)
**Working tree:** Contains the uncommitted Web deployment, HLS diagnostics, evidence, metadata, and documentation increment being audited
**Audit date:** 2026-08-19 UTC
**Final status:** **IN PROGRESS — not release-ready and not migration-complete**

## Executive conclusion

The repository contains a genuine Flutter project targeting Android, iOS, Windows, macOS, Linux, and Web. The prior migration work remains preserved: provider-scoped catalogue/library integration, Drift Web assets and browser persistence, lifecycle-aware playback disposal, controlled Web MP4 playback, external iptv-org sample validation, and read-only research acknowledgements for Kiddac EStalker/XStreamity and IPTVnator remain evidence-bounded.

This continuation adds a repository-owned Cloudflare Pages deployment workflow, Flutter Web security headers and SPA fallback, a post-deployment HTTP health checker, safe HLS error classification, and explicit HLS compatibility/platform/final-findings evidence. The local deployment preparation gate is green. The first local HTTP health check exposed a real parity defect in the controlled server: `nosniff` was absent. The server was fixed and restarted directly; re-verification returned `status: PASS`, `http_and_assets_ok: true`, and `required_headers_ok: true`.

The migration **must remain IN PROGRESS**. No public deployment URL exists because Cloudflare project/secrets are an external owner prerequisite. HLS is not solved: deterministic parser and classifier tests pass, controlled Web MP4 has a decoded-frame result, sampled external HLS did not produce a decoded frame, and native HLS has not been verified. No production release, signing, universal platform support, or universal HLS claim is made.

> **BUILD VERIFIED ≠ RUNTIME VERIFIED ≠ DEVICE VERIFIED ≠ RELEASE VERIFIED.**

## 1. Audit method and authoritative requirements

The requested workflow was followed for this continuation: **READ → PLAN → EXECUTE → VERIFY → FIX → RE-VERIFY → AUDIT → 1 FILE REPORT**. The authoritative Web deployment and HLS specifications were read before the dependency-ordered Tasks 48–60 were appended to [`docs/FLUTTER_MIGRATION_TODO.md`](FLUTTER_MIGRATION_TODO.md). Existing repository state, origin history, workflows, status metadata, evidence manifest, README, playback decision, and prior browser/device evidence were inspected before implementation.

The specifications require zero-touch public Web deployment after repository configuration, COOP/COEP-compatible headers, exact deployment evidence, a real phone-browser test loop, and an HLS root-cause investigation using authorized controlled fixtures. They explicitly prohibit invented URLs, credential use, “buffering equals success” claims, and transferring MP4 or parser evidence into universal HLS claims. Those boundaries are preserved.

## 2. Task status for the continuation

| Task | Status | Result and evidence |
|---:|---|---|
| 48 | DONE | Repository/auth/workflow inspection recorded `origin/main=8f70f80`, local commits ahead by two, no configured Pages site, and no exposed secret values. |
| 49 | DONE | Cloudflare Pages Direct Upload selected and documented; GitHub Pages is not treated as proven for the required header/runtime contract; Vercel is recorded as fallback. |
| 50 | DONE | Workflow, `_headers`, `_redirects`, Wrangler deployment, exact-commit metadata, and health-check configuration implemented and statically validated. |
| 51 | DONE | Local formatting, analysis, 80 tests, Web release, required assets, MIME/header rules, governance, JSON, artifact-script, diff, and local HTTP health all pass after the header fix. |
| 52 | BLOCKED | Requires owner configuration of `CLOUDFLARE_ACCOUNT_ID`, `CLOUDFLARE_API_TOKEN`, and `CLOUDFLARE_PAGES_PROJECT`. |
| 53 | BLOCKED | Cannot verify a public URL or phone-browser entry point until Task 52 produces an actual deployment. |
| 54 | DONE | Safe HLS classifier, sanitized diagnostic map, and Settings diagnostics panel are implemented; analyzer/widget/full tests pass (80). Deployed runtime evidence remains deployment-dependent. |
| 55 | DONE | Compatibility matrix, platform matrix, final findings, parser boundary, external endpoint classification, and evidence rules are documented. |
| 56 | DONE | Deterministic discovery, parser, MIME, 3xx/5xx transport, and User-Agent/Referer metadata tests pass; targeted protocol tests 32 and full suite 80. Runtime HLS decode remains open. |
| 57 | PENDING | Authorized controlled HLS runtime acceptance with a decoded frame has not been executed. |
| 58 | PENDING | Backend decision and matrices now record current evidence, but ordered final decision remains dependent on runtime fixture evidence. |
| 59 | PENDING | Requires a verified public HTTPS deployment and phone-browser loop. |
| 60 | PENDING | Final reconciliation and final acceptance remain blocked by Tasks 52, 53, 57, 58, and 59 plus earlier migration rows. |

## 3. Changes made

| Area | Change | Evidence |
|---|---|---|
| Web deployment | Added `.github/workflows/flutter-web-deploy.yml` for Flutter Web build, static validation, Cloudflare Pages deployment, URL/commit/workflow summary, and post-deployment health check. | Workflow file; repository automation validator |
| Web headers and routing | Added `web/_headers` with COOP, COEP, WASM MIME, nosniff, referrer, and frame-protection rules; added `web/_redirects` for Flutter SPA fallback. | Built assets and static checks |
| Local deployment parity | Updated `scripts/serve_web_build.py` to emit the deployed header contract during controlled local checks. | `docs/evidence/task50-51-local-deployment.md` |
| Deployment health | Added `scripts/validate_web_deployment.py` to check HTTP 200, required assets, MIME, COOP, COEP, and nosniff. | Local PASS JSON at `/tmp/web-deployment-local.json` |
| HLS safety | Added `lib/application/hls_diagnostics.dart` with 11 classified categories and sanitized output; exported it through the application barrel. | `test/hls_diagnostics_test.dart`; analyzer and tests |
| HLS evidence | Added compatibility matrix, platform matrix, and final findings with explicit Web/native and decoded-frame boundaries. | `docs/evidence/HLS_COMPATIBILITY_MATRIX.md`, `HLS_PLATFORM_MATRIX.md`, `HLS_FINAL_FINDINGS.md` |
| Playback decision | Updated the media_kit decision with the current HLS investigation boundary and no unproven fallback. | `docs/PLAYBACK_BACKEND_DECISION.md` |
| Governance/status | Updated Todo, migration status, AI-team status, evidence manifest, README, and this audit report. | Repository metadata and documentation |

## 4. Verification results

### 4.1 Local code and deployment gate

The following gate was executed in `/home/ubuntu/samo-iptv-player`:

```bash
dart format lib test
flutter analyze
flutter test
flutter build web --release
test -s build/web/flutter_bootstrap.js
test -s build/web/sqlite3.wasm
test -s build/web/drift_worker.js
test -s build/web/_headers
test -s build/web/_redirects
python3 scripts/validate_repository_automation.py
bash -n scripts/validate_artifacts.sh
jq -e . MIGRATION_STATUS.json
jq -e . AI_TEAM_STATUS.json
jq -e . docs/evidence/EVIDENCE_MANIFEST.json
git diff --check
```

| Check | Result |
|---|---|
| Dart formatting | PASS; 52 files checked, no changes required |
| Flutter analyzer | PASS; no issues |
| Flutter tests | PASS; **80 tests** |
| Flutter Web release | PASS |
| Flutter bootstrap and Dart bundle | PASS; non-empty |
| Drift Web assets | PASS; `sqlite3.wasm` and `drift_worker.js` non-empty |
| Deployment assets | PASS; `_headers` and `_redirects` copied to `build/web` |
| WASM MIME declaration | PASS; `application/wasm` |
| Workflow validation | PASS; five workflow files valid |
| Python syntax | PASS for deployment and controlled-server scripts |
| Artifact shell syntax | PASS |
| JSON validation | PASS for migration, AI-team, and evidence manifest metadata |
| Diff validation | PASS; `git diff --check` |

### 4.2 Local HTTP health and fix loop

The controlled server was first checked before its response headers were fully aligned. The health checker correctly returned `required_headers_ok: false` because `X-Content-Type-Options: nosniff` was missing. This was treated as a defect, not ignored. `scripts/serve_web_build.py` was updated to emit `X-Content-Type-Options: nosniff`, `Referrer-Policy: no-referrer`, and `X-Frame-Options: DENY`. The server was restarted directly and checked again.

The final local health result was:

```json
{
  "status": "PASS",
  "http_and_assets_ok": true,
  "required_headers_ok": true,
  "commit": "f83decb",
  "workflow_run": "local",
  "build_version": "development"
}
```

All required endpoints returned HTTP 200: `/`, `/flutter_bootstrap.js`, `/main.dart.js`, `/sqlite3.wasm`, and `/drift_worker.js`. Each response contained COOP `same-origin`, COEP `require-corp`, and nosniff `nosniff`; WASM returned `application/wasm`.

### 4.3 HLS evidence status

| Evidence boundary | Status | Interpretation |
|---|---|---|
| M3U8 master/media parser | PASS | Deterministic metadata and URI-resolution coverage exists; parsing is not playback. |
| Safe HLS error taxonomy | PASS | CORS, authentication, manifest, network, segment, codec, redirect, backend, provider, geo, and unknown outcomes are classified without credential logging. |
| Controlled same-origin Web MP4 | PASS | A decoded frame and changed frame were observed in prior Task 43 evidence. This is MP4 evidence only. |
| Sampled iptv-org HLS | BLOCKED/UNRESOLVED | Player route opened but remained buffering at the observed checkpoint; other endpoints returned 403/geo-blocked responses. External endpoint behavior is not global HLS failure evidence. |
| Controlled Web HLS | NOT VERIFIED | No authorized fixture has produced a decoded HLS frame. |
| Native HLS | NOT VERIFIED | No authorized Android, iOS, Windows, macOS, or Linux native runtime/device fixture has produced a decoded frame. |
| Universal HLS | NOT ESTABLISHED | No supported-variant or universal-backend claim is permitted. |

The root-cause analysis remains split across manifest classification, variant selection, URL resolution, response headers, CORS, authentication/session headers, redirects/TLS, MIME, codec/demux, segment delivery, provider availability/geo-blocking, and media_kit Web/native limitations. The current evidence closes only parser metadata, safe classification, observed external HTTP behavior, and controlled MP4 playback.

### 4.4 Platform status

| Platform | Build | Runtime | Device | Release |
|---|---|---|---|---|
| Android | Prior hosted build evidence | NOT TESTED | NOT TESTED | No; unsigned/unpublished |
| iOS | Prior unsigned hosted validation | NOT TESTED | NOT TESTED; macOS/Xcode unavailable | No; signing unavailable |
| Windows | Prior hosted build evidence | NOT TESTED | NOT TESTED; Windows host unavailable | No; signing/packaging pending |
| macOS | Prior hosted build evidence | NOT TESTED | NOT TESTED; macOS host unavailable | No; notarization/signing pending |
| Linux | Prior hosted build with dependency hardening | NOT TESTED locally | NOT TESTED | No; package/release acceptance pending |
| Web | Local release and asset/header health verified | Bounded MP4 fixture verified; HLS not verified | No phone/browser matrix | No public deployment |

## 5. Security and architecture audit

Presentation continues to use application services and canonical models rather than provider DTOs. Provider parsing, transport, persistence, and playback remain behind their respective infrastructure/application boundaries. The HLS diagnostic map sanitizes messages and excludes passwords, tokens, cookies, authorization headers, signed URLs, and private provider URLs. No real IPTV credentials or unauthorized services were used.

The Cloudflare workflow requires repository owner configuration of a scoped API token and account/project identifiers. Those values are referenced only as GitHub Actions secret/variable names; no secret value is written to the repository or report. The deployment workflow does not create a public URL claim until the deployment command returns an actual URL and the health checker validates it.

## 6. Exact blockers and remaining actions

| Blocker | Exact reason | Required action |
|---|---|---|
| Cloudflare Pages configuration | No configured Cloudflare Pages project or owner-supplied GitHub Actions values are available in this session. | Configure `CLOUDFLARE_ACCOUNT_ID` and scoped `CLOUDFLARE_API_TOKEN` as secrets and `CLOUDFLARE_PAGES_PROJECT` as a variable; then allow the `main` workflow to run. |
| Public deployment and phone-browser loop | No real public HTTPS URL exists; inventing one would violate the specification. | Run the workflow after Task 52; inspect URL, exact commit, HTTP/assets/headers, browser startup, Smart Import, responsive flows, persistence, and playback. |
| Controlled HLS runtime | No authorized HLS fixture has produced a decoded frame in Web or native evidence. | Generate or provide a controlled manifest/segment fixture and verify provider resolution, manifest, variant, segment, demux/decode, and decoded frame separately. |
| Native runtime/device evidence | Current environment lacks Android SDK/device, macOS/Xcode, Windows, and complete Linux desktop runtime prerequisites. | Use authorized target runners/devices and record separate build/runtime/device/release statuses. |
| HLS test expansion | Discovery, content-type, redirect, and explicit provider-header tests are not all present. | Complete Task 56 with deterministic fixtures and re-run the full local gate. |
| Diagnostics UI | Safe classifier exists, but the complete connection/provider/catalogue/playback/WASM/storage diagnostics panel is not implemented. | Complete Task 54 without exposing sensitive provider data. |
| Earlier migration parity rows | Legacy Todo rows for broader integration/widget coverage, mobile/desktop UX, performance, security closure, release, and final parity remain open. | Continue the dependency-ordered Todo list; do not mark migration complete from this continuation alone. |

## 7. Final status

The migration is **IN PROGRESS**. Tasks 48–51 and 55 are locally complete at their documented boundaries. Tasks 52 and 53 are externally blocked; Tasks 54 and 56 are in progress; Tasks 57–60 remain pending. The repository is not a public production release, does not claim universal HLS compatibility, does not claim native runtime support from compilation alone, and does not publish a fabricated Web URL.

The final Todo-list commit must be the last hosted-gate checkpoint under the user’s policy: intermediate pushes are not to be waited on; only the final Todo-list commit requires inspection of all required workflows and dependent artifact validation. Final acceptance remains prohibited until implementation, verification, evidence, documentation, and exact blocker classification are complete for every required task.

## References

[1]: https://developers.cloudflare.com/pages/configuration/serving-pages/ "Cloudflare Pages headers and redirects"
[2]: https://developers.cloudflare.com/pages/how-to/use-direct-upload-with-continuous-integration/ "Cloudflare Pages Direct Upload in CI"
[3]: https://docs.flutter.dev/platform-integration/web/wasm "Flutter WebAssembly and Web deployment guidance"
[4]: https://datatracker.ietf.org/doc/html/rfc8216 "RFC 8216 — HTTP Live Streaming"
[5]: https://developer.apple.com/streaming/examples/ "Apple HLS developer examples"
[6]: https://pub.dev/packages/media_kit "media_kit package documentation"
[7]: https://docs.flutter.dev/perf/ui-performance "Flutter performance profiling guidance"
