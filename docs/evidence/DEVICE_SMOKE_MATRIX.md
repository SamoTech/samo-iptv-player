# Device Smoke Matrix

This matrix is maintained as evidence for the Flutter migration. **Build verification does not imply runtime, device, or release verification.** No real IPTV credentials or unauthorized services are used in this matrix.

| Platform | Build verified | Runtime verified | Device verified | Release verified | Current evidence | Required next action |
|---|---|---|---|---|---|---|
| Android | **YES** — hosted Build Matrix APK/AAB jobs passed on prior verified commits | **NOT TESTED** — no controlled playback or provider runtime fixture | **NOT TESTED** — no physical/emulator smoke evidence | **NO** — unsigned/unsigned-or-unpublished artifacts only; signing pending | Hosted artifact compilation and validation only | Run authorized fixture smoke on emulator/device; validate lifecycle, playback surface, storage, and secure storage |
| iOS | **YES** — hosted unsigned iOS validation passed on prior verified commits | **NOT TESTED** — no iOS playback fixture | **NOT TESTED** — macOS device/simulator evidence unavailable | **NO** — signing/notarization/store distribution not configured | Unsigned build validation only | Run on macOS simulator/device with controlled media fixture and signing prerequisites |
| Windows | **YES** — hosted Windows build passed on prior verified commits | **NOT TESTED** — no Windows playback fixture | **NOT TESTED** — no Windows device smoke evidence | **NO** — release signing and packaging acceptance pending | Hosted build/artifact validation only | Run desktop lifecycle, resize/fullscreen, keyboard, playback, and persistence smoke |
| macOS | **YES** — hosted macOS build passed on prior verified commits | **NOT TESTED** — no macOS playback fixture | **NOT TESTED** — no macOS device smoke evidence | **NO** — signing/notarization pending | Hosted build/artifact validation only | Run native playback, secure storage, lifecycle, and notarization checks |
| Linux | **YES** — hosted Linux build passed with media_kit development dependencies | **NOT TESTED** — no Linux playback fixture | **NOT TESTED** — no Linux desktop smoke evidence | **NO** — package/signing/release acceptance pending | Hosted build/artifact validation only | Run Linux media playback, windowing, persistence, and package smoke |
| Web | **YES** — local and hosted Web release bundles are non-empty and validated | **NOT TESTED** — browser playback and Web persistence runtime not exercised | **NOT TESTED** — no browser matrix evidence | **NO** — production publication and runtime acceptance pending | Compilation and artifact validation only; sqlite3.wasm/drift_worker.js runtime evidence remains open | Add documented Drift Web assets, run browser persistence/playback smoke, and record browser versions |

## Evidence boundary

The current repository therefore has **BUILD VERIFIED** status for the listed targets where recorded above, but **RUNTIME VERIFIED**, **DEVICE VERIFIED**, and **RELEASE VERIFIED** remain **NO/NOT TESTED**. The matrix must be updated only with reproducible commands, hosted run identifiers, device/browser details, controlled fixture identifiers, and sanitized logs.
