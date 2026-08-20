# Wave 8 Android Runtime Evidence

## What was enabled

The official Android command-line tools were installed under `/home/ubuntu/Android/Sdk`. Platform-tools, API 37.0, Build-Tools 37.0.0, the emulator, and an API 36 Google APIs x86_64 system image are installed. Flutter 3.47.0 recognizes the Android toolchain, all Android licenses are accepted, and a release APK was built successfully with a reversible low-memory Gradle override.

The built artifact is:

```text
build/app/outputs/flutter-apk/app-release.apk
size: 102,741,325 bytes
```

The first build attempt exposed two local setup issues and was repaired without application-code changes: the project requested compile SDK 37 while only API 36 was installed, and the base image contained Java without `javac`. API 37/Build-Tools 37.0.0 and OpenJDK 21 JDK headless were installed. The next build reached the Gradle daemon but was killed on the low-memory host; a temporary one-worker/1.5 GiB override then produced the APK and restored `android/gradle.properties` byte-for-byte.

## Runtime result

An AVD named `wave8_api36` was created. The host has no `/dev/kvm`; `emulator -accel-check` reports:

```text
/dev/kvm is not found: VT disabled in BIOS or KVM kernel module not loaded
```

One bounded no-acceleration boot attempt was made with software rendering and no audio. The emulator emitted startup logs but did not become an ADB device within the allotted boot window. It was terminated to avoid an unbounded process and no `flutter run`, APK installation, real UI launch, or Android integration test was claimed.

`flutter doctor -v` is green for Flutter, Android, Linux, Connected Device, and Network Resources. The only prior missing category, Chrome, was resolved by pointing Flutter to the existing Chromium binary. `flutter devices -v` still reports only Linux desktop and Chrome; no Android device is connected.

## Classification

| Layer | Result |
|---|---|
| SDK/tool installation | `RUNTIME_VERIFIED` for local build tooling |
| Release APK build | `BUILD_VERIFIED` only |
| AVD definition | Created |
| Android emulator boot | `BLOCKED_EXTERNAL` — no KVM/VT and no booted ADB device |
| Android application UI | `BLOCKED_EXTERNAL` — no booted device |
| Android media/video/audio acceptance | `BLOCKED_EXTERNAL` — no application runtime and no authorized provider |

A successful APK build is not promoted to Android runtime, video-frame, audio-output, or IPTV acceptance.
