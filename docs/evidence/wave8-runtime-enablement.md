# Wave 8 Runtime Enablement Evidence

**Date:** 2026-08-20

## Local enablement attempts

Wave 8 required active enablement attempts before classifying an external blocker. The sandbox initially lacked the Flutter SDK, Android SDK, ADB, emulator, Java compiler, Linux Flutter dependencies, libmpv development files, PulseAudio daemon, and usable physical audio. Public official downloads and standard Ubuntu packages were available without credentials or paid services, so the following local enablement was performed.

| Component | Action | Result |
|---|---|---|
| Flutter | Restored Flutter 3.47.0 stable from official Flutter release storage. | `flutter --version` reports Flutter 3.47.0, Dart 3.13.0. |
| Android command-line tools | Installed official command-line tools `15859902` under `/home/ubuntu/Android/Sdk/cmdline-tools/latest`. | `sdkmanager --version` reports 22.0. |
| Android SDK | Installed platform-tools 37.0.1, build-tools 36.0.0 and 37.0.0, API 36 and API 37.0 platforms, emulator 37.1.11, API 36 Google APIs x86_64 system image, and accepted licenses. | `flutter doctor` reports Android toolchain green. |
| Java | Installed OpenJDK 21 JDK headless because the original image had Java without `javac`. | `java -version` and `javac -version` report 21.0.11. |
| Linux Flutter toolchain | Installed clang, CMake, Ninja, pkg-config, GTK development files, libsecret development files, and libmpv/mpv. | `flutter doctor` reports Linux toolchain green; `pkg-config --modversion mpv` reports 2.2.0. |
| Web browser | Existing Chromium was used through `CHROME_EXECUTABLE=/usr/bin/chromium`. | `flutter doctor` reports Chrome/Web green. |
| Android build | Retried with a reversible low-memory Gradle override because project Gradle settings request 8 GiB on a 3.8 GiB host. The repository file was restored byte-for-byte afterward. | `build/app/outputs/flutter-apk/app-release.apk` built successfully at 102,741,325 bytes. This is build evidence, not runtime evidence. |
| Linux native build | Used the repository’s DESTDIR staging pattern after the CMake install prefix otherwise targeted `/usr/local`. | The staged audio probe bundle built successfully. |

## Remaining runtime boundaries

The kernel exposes no `/dev/kvm`; `emulator -accel-check` reports `/dev/kvm is not found: VT disabled in BIOS or KVM kernel module not loaded`. An AVD named `wave8_api36` was nevertheless created from the official system image. A single bounded no-acceleration boot attempt produced emulator startup logs but no ADB device within the allotted window and was stopped. `flutter devices` therefore lists Linux and Chrome only.

Docker is not installed, Firebase/gcloud CLI is not installed, the GitHub repository reports zero self-hosted runners, and no Google Cloud/Firebase project or authentication is available. No paid external Test Lab job, billing configuration, runner registration, or privileged infrastructure was created.

## Source evidence

Raw local outputs are under `build/wave8-runtime/` during the session. The condensed artifacts are `flutter-doctor-enabled.txt`, `emulator-accel-check.txt`, `flutter-emulators-enabled.txt`, `flutter-devices-enabled.txt`, `android-build-lowmem.log`, and `audio-sink-probe.json`. Official installation guidance and hosted-route prerequisites are in `docs/evidence/wave8-official-research.md`.

## Classification

Local build enablement is **DONE**. Android application runtime remains **BLOCKED_EXTERNAL** because the host lacks KVM and no physical/hosted authorized Android runtime is available. The Linux synthetic/native regression route is restored but does not satisfy first-real-IPTV acceptance.
