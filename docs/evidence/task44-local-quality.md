# Task 44 Lifecycle, Device Smoke, and Performance Evidence

## Scope and official guidance

Task 44 records lifecycle behavior, device smoke availability, and performance measurements without conflating build success with runtime or device verification. Flutter’s official [`AppLifecycleListener` API](https://api.flutter.dev/flutter/widgets/AppLifecycleListener-class.html) defines platform-dependent lifecycle transitions and callbacks. The player surface now pauses through `PlaybackController` on inactive, hidden, paused, and detached callbacks, disposes the lifecycle listener, and does not auto-resume on foreground. Route disposal also disposes the media_kit playback controller asynchronously, preserving the Task 42 history sink boundary.

Flutter’s official [performance guidance](https://docs.flutter.dev/perf/ui-performance) recommends physical devices and profile mode for representative frame measurements. The current Linux sandbox has no Android SDK, no Chrome executable recognized by `flutter doctor`, no Linux desktop toolchain, and no macOS/Windows host. Accordingly, no 60-FPS, jank, GPU, memory, battery, or native startup claim is made.

## Capability audit

| Target | `flutter devices` / toolchain result | Runtime/device status |
|---|---|---|
| Android | No connected device; Android SDK unavailable | NOT TESTED |
| iOS | No macOS/Xcode host | NOT TESTED |
| Windows | No Windows host/device | NOT TESTED |
| macOS | No macOS host/device | NOT TESTED |
| Linux | Linux desktop enumerated, but clang++, CMake, Ninja, and GTK 3 development libraries are missing | NOT TESTED |
| Web | Local Web release served and browser runtime exercised in Chromium | Web runtime tested; physical/browser matrix not exhaustive |

The available Linux device entry is only an enumeration result. It is not treated as a successful desktop smoke test because the required Linux toolchain is absent and no Flutter desktop executable was launched.

## Lifecycle implementation boundary

`PlayerScreen` owns `Player`, `VideoController`, `MediaKitPlaybackEngine`, `PlaybackController`, and `AppLifecycleListener`. When the application becomes inactive, hidden, paused, or detached, it issues an awaited-through-controller pause request; subsequent foreground events do not automatically resume playback. On route disposal, the listener is disposed and the playback controller is disposed asynchronously, allowing its stop/dispose history persistence hooks to run. The lifecycle code is analyzer- and test-verified, but native lifecycle callbacks were not exercised on physical devices.

## Reproducible local measurements

| Measurement | Result | Interpretation |
|---|---:|---|
| Web bundle disk footprint | 57,472,538 bytes across 45 files | Local release artifact size only; not download-size or compressed CDN size |
| `flutter_bootstrap.js` | 13,176 bytes | Non-empty Web bootstrap asset |
| `sqlite3.wasm` | 748,424 bytes | Non-empty Drift Web WASM asset |
| `drift_worker.js` | 354,758 bytes | Non-empty Drift Web worker asset |
| Local HTTP `/` transfer | 200; ~1.0 ms total | Loopback server timing, not user network startup |
| Local HTTP `/main.dart.js` transfer | 200; 3,221,373 bytes; ~2.7 ms total | Loopback transfer only |
| Local HTTP `/sqlite3.wasm` transfer | 200; 748,424 bytes; ~1.4 ms total | Loopback transfer only |
| Full Flutter test suite | 72 tests; 11.568 s wall time | Host regression timing, not device performance |

These measurements are useful regression baselines for the sandbox but are not a substitute for Flutter profile-mode DevTools measurements on representative physical devices.

## Task 44 status

Task 44 implementation and evidence are complete at the documented boundary: lifecycle handling is implemented, explicit NOT TESTED platform statuses are maintained, and available local Web/host measurements are recorded. Native device smoke, profile-mode frame performance, secure-storage canaries on each platform, and release/signing validation remain open for final parity closure and must not be inferred from this document.
