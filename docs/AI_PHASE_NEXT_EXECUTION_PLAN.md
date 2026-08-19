# AI Phase Next Execution Plan

## Green gate baseline

The Linux workflow repair milestone is fully verified at commit `eb86386`. Flutter CI run `32220701996`, Security run `32220701982`, and Flutter Build Matrix run `32220702034` all completed successfully. The Build Matrix passed Android/Web, Linux, Windows, macOS, unsigned iOS, and dependent hosted artifact validation. This does not close the product Todo List or migration parity.

## Execution order and assignments

| Order | Workstream | Primary owner | Dependencies | Acceptance criteria |
|---:|---|---|---|---|
| 1 | Complete Smart Import edge cases and provider-manager UI | Provider / Flutter / QA | Green hosted baseline | Real M3U/M3U8/Xtream/MAG boundary flow; malformed, duplicate, unsupported, cancel, retry, switching, and lifecycle tests; capability-aware forms; no fake validation or success. |
| 2 | Integrate real Live TV catalogue and playback dispatch | IPTV protocol / Flutter / QA | Provider manager | Categories, groups, channels, search, favorites, EPG context, loading/empty/error/retry, health, switching, large-catalogue responsiveness, and provider stream dispatch. |
| 3 | Integrate VOD, Series, and EPG | IPTV protocol / Storage / Flutter / QA | Live TV catalogue and provider capabilities | Real provider-backed categories, details, metadata/artwork boundaries, seasons/episodes, XMLTV mapping, current/next, schedules, refresh, cache, timezone-safe rendering. |
| 4 | Connect Favorites/Library and History/Resume persistence | Storage / Flutter / QA | Catalogue models and provider-scoped identities | CRUD, duplicate prevention, provider switch/deletion isolation, playback progress, completion, timestamps, resume eligibility, and live-stream exclusion. |
| 5 | Complete PlaybackController, player UI, and controlled runtime playback | Playback / Platform / QA | Stream dispatch and content surfaces | Authorized deterministic path from provider to resolver to controller to backend to video surface; open/load/buffer/play/pause/resume/seek/volume/fullscreen/subtitle/error/retry/stop/dispose evidence. |
| 6 | Verify Web persistence and browser playback/lifecycle | Platform / Playback / Storage / QA | Player and Drift integration | Actual sqlite3.wasm, worker, asset loading, database CRUD/migration/reload, browser playback/HLS/CORS/autoplay/codec/fullscreen/lifecycle evidence. |
| 7 | Verify mobile/desktop/Web lifecycle and device smoke | Platform / QA | Runtime surfaces | Android, iOS, Windows, macOS, Linux, Web matrix with build/runtime/device/release separated; launch, navigation, setup, import, Live TV, playback, EPG, favorites, history, settings, shutdown, and limitations. |
| 8 | Run performance measurements | Performance / QA | Catalogue, persistence, player | Actual startup, parsing, search, database, 1K/5K/10K catalogue, EPG, memory, provider switching, playback startup, and UI rendering measurements. |
| 9 | Inspect external IPTV projects and apply safe references | Research / Security / Documentation | Green baseline; no code copying | Full public file/code/issues/docs inspection of Kiddac estalker/xtreamity and IPTVnator without cloning; protocol, playback, architecture, compatibility, licensing, dependency, and security report. |
| 10 | Add transparent acknowledgements and final parity closure | Documentation / Migration / Acceptance | Workstreams 1–9 | README attribution distinguishes SamoTech implementation, reviewed concepts, external projects, no code reuse, no endorsement; every parity item has status, implementation, tests, runtime/platform evidence, and limitations. |

## Parallelization policy

The next work is dependency-controlled. Smart Import/provider-manager work is the first product lane. After its application contracts are stable, catalogue and storage work may proceed in separate reviewed branches only if they do not modify the protected protocol or playback contracts incompatibly. Playback runtime, Web persistence, device smoke, and performance remain gated by the surfaces they measure. External research and documentation may proceed independently after the current hosted gate, but any code or dependency decision must be reviewed for license, security, maintenance, native dependencies, and Flutter/Dart compatibility.

## Universal verification gates

Each task follows **inspect → implement → test → analyze → security review → update governance → commit → push → wait → inspect all workflows → fix → push again → wait → verify green → record evidence**. Every push must inspect Flutter CI, Security, Build Matrix, dependent artifact validation, and any additional triggered workflow. A green build is not runtime, device, or release verification.

## Runtime and security evidence

No real IPTV credentials or unauthorized streams may be used. Provider and playback validation must use synthetic fixtures or authorized deterministic evidence. The original Python/PySide6 application remains the behavioral reference. CodeQL v4, Gitleaks v3, checkout v7, artifact v7/v8, and all security jobs remain protected. No public release, signing, store claim, or full parity claim is allowed until the evidence gates are closed.

## Risks

The principal risks are provider protocol edge cases, stale asynchronous state, uncontrolled catalogue size, unavailable runtime devices, media backend differences across six platforms, Web persistence asset configuration, browser playback restrictions, external project license incompatibility, and unauthorized-provider evidence boundaries. Each risk must remain explicit in the Todo, parity matrix, status JSON, device smoke matrix, and final audit.
