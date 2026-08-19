# Device Smoke Matrix

This matrix is maintained as evidence for the Flutter migration. **Build verification does not imply runtime, device, or release verification.** No real IPTV credentials or unauthorized services are used in this matrix.

| Platform | Build verified | Runtime verified | Device verified | Release verified | Current evidence | Required next action |
|---|---|---|---|---|---|---|
| Android | **YES** — hosted Build Matrix APK/AAB jobs passed on prior verified commits | **NOT TESTED** — no controlled playback or provider runtime fixture | **NOT TESTED** — no physical/emulator smoke evidence | **NO** — unsigned/unsigned-or-unpublished artifacts only; signing pending | Hosted artifact compilation and validation only | Run authorized fixture smoke on emulator/device; validate lifecycle, playback surface, storage, and secure storage |
| iOS | **YES** — hosted unsigned iOS validation passed on prior verified commits | **NOT TESTED** — no iOS playback fixture | **NOT TESTED** — macOS device/simulator evidence unavailable | **NO** — signing/notarization/store distribution not configured | Unsigned build validation only | Run on macOS simulator/device with controlled media fixture and signing prerequisites |
| Windows | **YES** — hosted Windows build passed on prior verified commits | **NOT TESTED** — no Windows playback fixture | **NOT TESTED** — no Windows device smoke evidence | **NO** — release signing and packaging acceptance pending | Hosted build/artifact validation only | Run desktop lifecycle, resize/fullscreen, keyboard, playback, and persistence smoke |
| macOS | **YES** — hosted macOS build passed on prior verified commits | **NOT TESTED** — no macOS playback fixture | **NOT TESTED** — no macOS device smoke evidence | **NO** — signing/notarization pending | Hosted build/artifact validation only | Run native playback, secure storage, lifecycle, and notarization checks |
| Linux | **YES** — hosted Linux build passed with media_kit development dependencies | **NOT TESTED** — no Linux playback fixture | **NOT TESTED** — no Linux desktop smoke evidence | **NO** — package/signing/release acceptance pending | Hosted build/artifact validation only | Run Linux media playback, windowing, persistence, and package smoke |
| Web | **YES** — local and hosted Web release bundles are non-empty and validated | **YES, bounded** — Chromium local browser verified Drift persistence/reload and same-origin media_kit MP4 playback; iptv-org HLS attempt remained buffering | **PARTIAL** — Chromium stable sandbox only; no cross-browser or physical-device matrix | **NO** — production publication and runtime acceptance pending | `docs/evidence/task43-browser-findings.md` and `task43-local-quality.md`; Drift selected OPFS locks and loaded WASM/worker assets | Expand browser/version matrix and repeat controlled playback on deployment infrastructure |

## Evidence boundary

The current repository therefore has **BUILD VERIFIED** status for the listed targets where recorded above. Web has **bounded RUNTIME VERIFIED** status for the documented local Chromium fixtures, while native **RUNTIME VERIFIED** and **DEVICE VERIFIED** statuses remain **NOT TESTED**; **RELEASE VERIFIED** remains **NO** for every target. The matrix must be updated only with reproducible commands, hosted run identifiers, device/browser details, controlled fixture identifiers, and sanitized logs.

## Protocol-aware playback continuation

The following protocol-specific results refine the platform rows above without promoting build status to decoded-frame status.

| Platform/protocol | Build | Transport/parse | Application decoded frame | Classification | Evidence or blocker |
|---|---|---|---|---|---|
| Web / HTTP(S) progressive MP4 | PASS | PASS | Prior bounded local fixture frame evidence | VERIFIED only for the controlled evidence path | Existing task43 browser evidence; resolver now limits VERIFIED to local MP4 fixture metadata |
| Web / HLS | PASS | Manifest/segment transport evidence | Not observed in the application for the controlled HLS fixture | PARTIAL | `docs/evidence/PLAYBACK_PROTOCOL_MATRIX.md`; no universal HLS claim |
| Web / direct MPEG-TS | PASS | Local `video/mp2t` HTTP 200 and bytes | Not observed | NOT_VERIFIED | `docs/evidence/protocol-fixtures.md`; application decode pending |
| Web / RTSP, RTMP, RTP, UDP, SRT | PASS | Not applicable | Not applicable | UNSUPPORTED | Browser transport boundary; resolver selects no backend and does not create a proxy |
| Android, iOS, Windows, macOS, Linux / HLS, MPEG-TS, RTSP, RTMP, RTP, UDP, SRT | Target-specific artifact status is recorded separately above | No target-specific protocol runtime in current sandbox | No target-specific decoded frame | NOT_VERIFIED | `docs/evidence/protocol-platform-status.md`; missing SDKs/runners/devices and native Linux dependencies are recorded |
