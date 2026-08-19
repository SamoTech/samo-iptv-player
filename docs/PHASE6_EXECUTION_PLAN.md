# Phase 6 Execution Plan

## Authority and baseline

This plan is derived from the attached **AI Engineering Team — Phase 6: Return to Last Green State → Runtime Product Execution** specification. The authoritative last fully green code state is `dcb438e`. Commit `8f0b790` is retained as a cancelled-run record and is not treated as a full-green release gate.

The execution model is strictly sequential at the task level: **inspect → implement → verify → mark complete**. Every push pauses feature work until Flutter CI, Security, Build Matrix, and any additional triggered workflows are inspected and green. Build, runtime, device, and release verification remain separate states.

## Dependency-ordered Todo List

| ID | Dependency | Task | Acceptance evidence | Initial status |
|---:|---|---|---|---|
| 1 | None | Fetch and inspect the actual `origin/main`; confirm current HEAD, working tree, and remote state. | Git status, remote SHA, branch comparison record. | NOT STARTED |
| 2 | 1 | Verify that `dcb438e` remains the last fully green code state and inspect all commits after it, including the cancelled `8f0b790` evidence. | Git log and hosted-run records; no historical evidence rewritten. | NOT STARTED |
| 3 | 2 | Reconcile repository governance artifacts with the Phase 6 authority, preserving the cancelled-run record and modern action versions. | Valid JSON, immutable evidence addendum, governance diff. | NOT STARTED |
| 4 | 1–3 | Investigate the Linux hosted stall as an independent DevOps task. | Exact dependency command, runner image, package-manager/network behavior, timeout behavior, and deterministic mitigation record. | NOT STARTED |
| 5 | 4 | Implement Linux workflow hardening without removing Linux from the matrix. | Noninteractive dependency installation, bounded timeout, diagnostics, justified retry/cache policy, and local workflow validation. | NOT STARTED |
| 6 | 5 | Commit and push the Linux workflow fix; execute the permanent hosted gate. | New commit evidence file with Flutter CI, Security, Build Matrix, artifacts, failures, fixes, and final state. | NOT STARTED |
| 7 | 3 | Audit Smart Import against the required detect → classify → review → validate → add → health → ready path for M3U, M3U8, Xtream, and MAG/Stalker. | Unit, widget, and integration evidence; no fake provider creation or validation. | BASELINE PARTIAL |
| 8 | 7 | Close Smart Import edge cases and provider-setup gaps, including malformed input, unsupported protocols, cancel/retry/removal, and capability-aware configuration. | Deterministic tests and UI evidence. | BASELINE PARTIAL |
| 9 | 8 | Complete provider lifecycle: add, edit, delete, select, switch, refresh, health, capabilities, logout/session cleanup, and stale-request isolation. | Application/controller tests plus UI evidence. | BASELINE PARTIAL |
| 10 | 9 | Build the provider manager UI and connect it only through application use cases. | Widget/integration tests for list, select, switch, deactivate, remove, edit, refresh, and health states. | NOT STARTED |
| 11 | 9 | Implement real Live TV catalogue flow: categories, groups, channels, search, favorites, EPG context, loading/error/retry, provider health, channel switching, and playback dispatch. | Synthetic-provider integration tests and performance measurements for large catalogues. | NOT STARTED |
| 12 | 11 | Implement persistence-backed favorites for Live, VOD, and Series with provider-scoped IDs. | Add/remove/duplicate/switch/delete tests and Drift evidence. | NOT STARTED |
| 13 | 11 | Implement persistence-backed history/resume with content type, position, duration, completion, timestamp, and live-stream exclusion. | Persistence and eligibility tests. | NOT STARTED |
| 14 | 9–11 | Implement the real PlaybackController path from provider stream resolution through PlaybackEngine, backend, and video surface. | Controlled authorized deterministic media environment; open/load/buffer/play/pause/resume/seek/volume/fullscreen/error/retry/stop/dispose/lifecycle evidence. | NOT STARTED |
| 15 | 14 | Implement and verify the real player UI: surface, controls, buffering/loading, retry/error, subtitles where supported, content information, and navigation lifecycle. | Widget/integration tests against PlaybackController; no placeholder claims. | NOT STARTED |
| 16 | 14–15 | Verify playback separately on Android, iOS, Windows, macOS, Linux, and Web. | Per-platform BUILD VERIFIED / RUNTIME VERIFIED / DEVICE VERIFIED / RELEASE VERIFIED matrix. | COMPILE BASELINE ONLY |
| 17 | 3 | Close Web persistence with actual browser execution: sqlite3.wasm, Drift worker, asset loading, initialization, migrations, CRUD, and reload behavior. | Browser-run evidence, not compilation-only evidence. | BLOCKED/NOT STARTED |
| 18 | 11 | Implement real VOD: categories, movies, details, artwork, metadata, search, favorites, history, resume, and playback using provider capabilities. | Synthetic-provider integration and UI evidence; no fake catalogue data. | NOT STARTED |
| 19 | 11 | Implement real Series: series, details, seasons, episodes, search, favorites, history, resume, and playback. | Synthetic-provider integration and UI evidence. | NOT STARTED |
| 20 | 11 | Complete XMLTV/EPG repository, provider/channel mapping, current/next programme, schedule, refresh, cache, timezone-safe rendering, and Live TV integration. | XMLTV fixture tests and Live TV integration evidence. | BASELINE PARTIAL |
| 21 | 12–15, 18–20 | Complete platform-specific Web verification: browser playback, HLS, CORS, autoplay, codecs, fullscreen, lifecycle, and persistence limitations. | Browser evidence and honest limitations. | NOT STARTED |
| 22 | 14–16 | Complete mobile lifecycle verification: foreground/background, orientation, navigation, player lifecycle, back behavior, and resource cleanup. | Android/iOS device or emulator evidence; otherwise explicit BUILD VERIFIED / RUNTIME NOT VERIFIED. | NOT STARTED |
| 23 | 14–16 | Complete desktop lifecycle verification: launch, resize, fullscreen, keyboard, mouse, navigation, player, shutdown, and restart. | Windows/macOS/Linux runtime evidence where environments permit. | NOT STARTED |
| 24 | 16–23 | Maintain `docs/evidence/DEVICE_SMOKE_MATRIX.md` for all six platforms and never mark PASS without evidence. | Platform, OS, architecture, build, launch, provider, protocol, features, result, evidence, limitations. | BASELINE PARTIAL |
| 25 | 11–23 | Run realistic performance tests for 1K/5K/10K channels, large EPG/VOD, startup, parsing, search, database, memory, scrolling, provider switching, and playback startup. | Actual measurements and stored results. | NOT STARTED |
| 26 | 4–25 | Preserve the security pipeline and verify modern action versions after every workflow change. | CodeQL v4, Gitleaks v3, checkout v7, artifact v7/v8, and hosted green evidence. | BASELINE VERIFIED AT dcb438e |
| 27 | 7–25 | Update governance documents after each meaningful milestone without rewriting historical evidence. | README, status JSON, TODO, parity matrix, task board, handoffs, ADRs, manifest, and milestone evidence. | ONGOING |
| 28 | 7–25 | Perform final parity closure: classify every item VERIFIED, PARTIAL, BLOCKED, NOT IMPLEMENTED, or NOT APPLICABLE with evidence. | Full parity audit against the original Python/PySide6 reference and Phase 6 authority. | NOT STARTED |
| 29 | 28 | Perform release decision audit; do not publish a production release without runtime parity, device smoke, security, performance, signing, and store validation. | One-file final audit report and explicit release status. | NOT STARTED |

## Verification policy

A local pass is not hosted verification. A successful build is not runtime verification. Runtime verification is not device verification. Device verification is not release verification. These states must remain separate in all governance records.

No real IPTV credentials, unauthorized services, fake provider data, or fabricated playback evidence may be used. IPTV protocol tests must use synthetic fixtures or authorized deterministic evidence. The original Python/PySide6 application remains the behavioral reference until the parity gate is accepted.

## Current execution decision

The AI Team will execute the Linux stall investigation and workflow hardening as an independent DevOps task first because it is explicitly required by the authority and affects the permanent push gate. Product-runtime tasks may proceed only after the repository baseline is reconciled and each push gate is green or an exact external blocker is documented.


## Execution record — Linux workflow hardening

Task 1–3 inspection is complete: `origin/main` is `8f0b790`, `dcb438e` remains the last fully green code state, and the post-dcb changes are governance/evidence-only action-modernization commits. The cancelled `8f0b790` run was verified as non-green because Linux stalled in dependency installation and artifact validation was cancelled.

Task 4 investigation is complete at the repository evidence boundary. The affected command was an unbounded `sudo apt-get update` followed by `sudo apt-get install -y` on `ubuntu-latest`; the hosted record establishes the package-install step as the stall boundary, while runner/package/network internals are not recoverable from the empty job-log endpoint. This uncertainty is addressed by diagnostics emitted before and on failure, bounded network and lock waits, retries, and an outer workflow step timeout.

Task 5 implementation and local verification are complete. `.github/workflows/flutter-build.yml` now uses `timeout-minutes: 15`, noninteractive apt behavior, `Acquire::Retries=3`, 30-second HTTP(S) timeouts, a 60-second dpkg-lock timeout, `--no-install-recommends`, runner/package/apt diagnostics, and `dpkg-query` verification. The repository workflow validator, extracted shell syntax check, artifact-script syntax, JSON validation, and diff check passed. Task 6 remains **HOSTED VERIFICATION PENDING** and must not be marked complete until the next pushed Build Matrix reaches green, including Linux and dependent artifact validation.


## Repair record — 059acb6 hosted failure

The first hardened hosted attempt failed deterministically rather than hanging. Flutter CI `32220328073` and Security `32220328112` passed. Build Matrix `32220328077` failed only in Linux job `95969471625`; the step completed in approximately 48 seconds, apt installation succeeded, and the final package-verification loop returned exit code 1. The downloaded job log showed the verification command used `dpkg-query -W -f='${Status}\\n'`, which emitted a literal escaped newline and caused `grep -Fxq 'install ok installed'` to reject an installed package. The repair changes the format string to `dpkg-query -W -f='${Status}\n'`, and the corrected command passed against the local installed `bash` package plus all local workflow/JSON/diff gates. The required next step is a repair commit and a complete hosted re-verification; 059acb6 remains a failed milestone and must not be treated as green.


## Execution record — external IPTV references

After the eb86386 hosted gate became fully green, the external reference task was executed. Official GitHub pages, issue pages, repository metadata, and temporary read-only public archives were inspected for Kiddac EStalker, Kiddac XStreamity, and IPTVnator. All archive files were inventoried; focused source review covered provider protocols, portal/session flows, catalogues, EPG, playback backends, persistence, lifecycle, tests, security, dependencies, licensing, and known limitations. No external code was executed or copied. The report is `docs/EXTERNAL_PROJECT_RESEARCH.md`, browser/issue evidence is `docs/evidence/external-reference-browser-findings.md`, and README acknowledgements are complete. Todo entries 45–46 are DONE; Smart Import edge cases and provider-manager UI remain the next open product tasks.
