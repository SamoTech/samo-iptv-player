# Wave 4 Runtime Environment Discovery

**Project:** SamoTech IPTV Player
**Wave 4 specification:** `/home/ubuntu/upload/pasted_content.txt`, read completely
**Wave 3 baseline:** `4426f9cb39b1bf8ace524333a71af542af56ca4b`
**Discovery timestamp:** 2026-08-20 UTC
**Status:** **Local Linux runtime is partially available; Android, iOS, macOS, Windows, and hosted device runtimes are externally blocked by the current environment.**

## Discovery method

The environment was inspected before changing media code using `flutter doctor -v`, `flutter devices`, `adb devices -l`, executable/path checks, GPU and device-node checks, the repository’s hosted-runner API, workflow inspection, and integration-test inventory. The raw command output is preserved in the terminal evidence for this task.

## Local environment

| Capability | Result | Evidence and interpretation |
|---|---|---|
| Operating system | AVAILABLE | Ubuntu 24.04.4 LTS, Linux kernel `6.1.102`, x86_64 |
| Flutter | AVAILABLE | Flutter 3.47.0 stable at `/home/ubuntu/flutter`, framework revision `4cf2416426`, Dart 3.13.0 |
| Dart | AVAILABLE through Flutter SDK | `/home/ubuntu/flutter/bin/dart`; not on the default PATH |
| Linux desktop device | AVAILABLE | `flutter devices` lists one connected `Linux (desktop)` device |
| Linux native build toolchain | PARTIALLY_AVAILABLE | Flutter doctor reports missing `clang++`, CMake, Ninja, and GTK 3 development libraries; OpenGL falls back to llvmpipe |
| Android SDK | BLOCKED_EXTERNAL | `ANDROID_HOME` and `ANDROID_SDK_ROOT` are unset; Flutter doctor cannot locate the Android SDK |
| Android ADB | BLOCKED_EXTERNAL | `adb` is not installed; no Android device or emulator is visible |
| Android emulator | BLOCKED_EXTERNAL | No emulator executable or AVD is available; `flutter emulators` reports no usable local runtime |
| iOS simulator/device | BLOCKED_EXTERNAL | Current host is Linux and has no Xcode/macOS runtime |
| macOS runtime | BLOCKED_EXTERNAL | Current host is Linux; no local macOS runner/device |
| Windows runtime | BLOCKED_EXTERNAL | Current host is Linux; no local Windows runner/device |
| Chrome browser automation | BLOCKED_EXTERNAL locally | Flutter doctor cannot find a `google-chrome` executable, although Web release builds and Vercel validation are available |
| Web build | AVAILABLE | Wave 3 Web release build passed; this is build/static validation, not a browser device runtime claim |
| GPU acceleration | PARTIALLY_AVAILABLE | X11 OpenGL reports llvmpipe software rendering; no hardware acceleration evidence was found |
| `/dev/kvm` and `/dev/dri` | NOT_AVAILABLE in discovery | No usable KVM/DRI device evidence was returned by the inspection command |
| FFmpeg/ffprobe | AVAILABLE for fixture inspection | `/usr/bin/ffmpeg` and `/usr/bin/ffprobe` are installed; this does not prove Flutter/media_kit runtime capability |

## Platform classification

| Platform | Classification | Build status | Runtime/device status | Release status |
|---|---|---|---|---|
| Web | PARTIALLY_AVAILABLE | Wave 3 release build and Vercel health are verified | Controlled Web HLS remains verified with 19 decoded frames; Chrome automation and provider persistence are not currently available in this local environment | Development/test deployment only |
| Linux | PARTIALLY_AVAILABLE | Web build verified; native Linux build is blocked by missing CMake/Ninja/GTK/clang++ | One Linux desktop device is enumerated, but native application launch and decoded media runtime are not verified | Not verified |
| Android | BLOCKED_EXTERNAL | Hosted Android artifact build previously verified | No SDK, ADB, emulator, or physical device locally | Signing/release not verified |
| iOS | BLOCKED_EXTERNAL | Hosted unsigned iOS build previously verified | Requires macOS/Xcode and an iOS simulator/device | Signing/release not verified |
| macOS | BLOCKED_EXTERNAL | Hosted macOS artifact build previously verified | Requires macOS runner/device | Signing/release not verified |
| Windows | BLOCKED_EXTERNAL | Hosted Windows artifact build previously verified | Requires Windows runner/device | Signing/release not verified |

## Hosted environment evaluation

The GitHub Actions API reports `total_count: 0` repository self-hosted runners. Therefore, no persistent Android, iOS, macOS, Windows, or Linux device runner is attached to the repository.

The current `.github/workflows/flutter-build.yml` uses GitHub-hosted `ubuntu-latest`, `windows-latest`, and `macos-latest` runners for release **builds** and unsigned validation. The workflow contains no Android emulator/AVD creation, `adb` setup, `flutter drive`, `integration_test`, Patrol, Maestro, or device-install/runtime step. Its artifact-validation job depends on the platform build jobs and validates packages/checksums; it cannot establish decoded frames, audio initialization, or device playback.

Consequently, GitHub-hosted runners provide a legitimate path for target-specific build and toolchain checks, but the current repository workflow does not provide a legitimate runtime/device acceptance path. A future runtime workflow may be added only if it provisions a documented emulator/simulator and captures non-fabricated observations; it must not reinterpret existing Build Matrix success as runtime evidence.

## Exact external prerequisites

The Wave 4 runtime chain requires one of the following legitimate environments:

| Requirement | Needed for |
|---|---|
| Android SDK, platform tools, ADB, emulator or authorized physical Android device | Android-first HLS, MPEG-TS, MP4, audio, controls, and disposal acceptance |
| macOS runner with Xcode and simulator/device | iOS and macOS runtime acceptance |
| Windows runner/device with native dependencies | Windows runtime acceptance |
| Linux native dependencies and a launchable Linux desktop | Linux media_kit/libmpv runtime acceptance |
| Browser with controlled fixture server or a legitimate Web test harness | Web HLS/MP4 re-run, buffer/recovery/disposal and browser UI path |
| Authorized or sanctioned provider fixture | Real server/account/expiration/catalogue/stream chain |
| Profiling-capable target | Time-to-first-frame, CPU, memory, GPU, throughput, zap, audio startup, and sustained playback |

## Classification rule

`AVAILABLE` means the target can be launched or inspected in the current environment. `PARTIALLY_AVAILABLE` means only a bounded subset such as build, Web, or a single device surface is available. `BLOCKED_EXTERNAL` means the missing target, runner, device, credential, or platform prerequisite cannot be honestly replaced by a code workaround.

This document intentionally does not claim native playback, audio, subtitles, performance, or release readiness. The next phase is the official media_kit/libmpv capability audit, followed by the smallest evidence-supported runtime implementation.

## References

[1]: https://docs.flutter.dev/get-started/install "Flutter official installation and platform setup documentation"
[2]: https://docs.flutter.dev/platform-integration/linux/setup "Flutter official Linux desktop setup documentation"
[3]: https://docs.github.com/en/actions/using-github-hosted-runners/about-github-hosted-runners "GitHub official hosted runner documentation"
[4]: https://docs.github.com/en/actions/hosting-your-own-runners/about-self-hosted-runners "GitHub official self-hosted runner documentation"
[5]: https://developer.android.com/studio/run/emulator "Android official emulator documentation"
