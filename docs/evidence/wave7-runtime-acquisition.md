# Wave 7 External Runtime Acquisition

**Inspection date:** 2026-08-20

## Priority investigation

Wave 7 required investigation in this order: Android physical device, Android emulator, Firebase Test Lab, authorized self-hosted runner, audio-capable Linux, Windows, and macOS/iOS. The inspection was performed before modifying application code.

| Option | Result | Exact evidence |
|---|---|---|
| Android physical device | `BLOCKED_EXTERNAL` | `flutter devices -v` lists only Linux desktop; no USB device |
| Android emulator | `BLOCKED_EXTERNAL` | No Android SDK/ADB/emulator tools; `flutter emulators` reports no emulator sources |
| Firebase Test Lab | `BLOCKED_EXTERNAL` | No `gcloud`, Firebase CLI, Google Cloud/Firebase project, authenticated account, or authorized paid-test instruction |
| Authorized self-hosted runner | `BLOCKED_EXTERNAL` | GitHub API reports `total_count: 0` and no runners |
| Audio-capable Linux | `BLOCKED_EXTERNAL` | `/dev/snd` absent; PulseAudio connection refused; `pw-cli`, `aplay`, and `arecord` absent |
| Windows runtime | `BLOCKED_EXTERNAL` | No attached Windows target or self-hosted runner; hosted builds are not runtime evidence |
| macOS/iOS runtime | `BLOCKED_EXTERNAL` | No attached Apple target or self-hosted runner; hosted builds are not runtime evidence |
| Linux build target | Available, not Wave 7 acceptance target | Flutter 3.47.0, clang 18.1.3, CMake 3.28.3, Ninja 1.11.1; audio prerequisite absent |
| Web | Prior separate baseline only | Chrome executable unavailable locally; prior Web HLS evidence is not native or Android evidence |

## Toolchain

Flutter stable 3.47.0 and Dart 3.13.0 are installed. The Android toolchain fails with `Unable to locate Android SDK`. The only connected Flutter device is Ubuntu Linux desktop. The host is Ubuntu 24.04.4 LTS, kernel `6.1.102`, x86_64.

## Firebase Test Lab decision

Firebase Test Lab is a legitimate route, but official setup requires a Google Cloud/Firebase project, authenticated `gcloud`, a built Android APK, an instrumentation/integration test, a supported model/test matrix, and result retrieval. Those prerequisites are unavailable. No external paid service was created or used without authorization. The exact research is in [`wave7-official-research.md`](wave7-official-research.md).

## Classification

W7-02 and W7-03 are complete as an investigation with exact `BLOCKED_EXTERNAL` results. The next real milestone requires a user-authorized target/runtime or authorized hosted project. APK/build output cannot be promoted to runtime acceptance.

Raw command output is preserved at `build/wave7-runtime/runtime-acquisition-raw.txt`.
