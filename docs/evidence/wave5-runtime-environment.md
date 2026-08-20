# Wave 5 Runtime Environment Discovery

**Project:** SamoTech IPTV Player
**Wave 5 specification:** `/home/ubuntu/upload/pasted_content.txt`, read completely
**Wave 4 baseline:** `27c08cb3ab4a63f918368606299e004859bb4c89`
**Discovery date:** 2026-08-20 UTC

## Classification

The current sandbox exposes one Linux desktop device and a complete Linux Flutter native toolchain. It does not expose an Android SDK, ADB, emulator, physical Android device, macOS/iOS/Windows runtime, self-hosted runner, usable audio sink, GPU device nodes, or Chrome executable. Chromium is installed as a system binary, but no browser automation or target-device runtime was established by this discovery. GitHub-hosted workflows provide build and artifact jobs; inspection found no runtime-device steps.

> Build Matrix success is build/artifact evidence only. It is not runtime, device, audio, performance, signing, or release evidence.

## Local discovery matrix

| Capability | Result | Exact observation |
|---|---|---|
| Flutter/Dart | AVAILABLE | Flutter 3.47.0 stable, Dart 3.13.0 at `/home/ubuntu/flutter` |
| Linux desktop device | AVAILABLE | `flutter devices` lists one Ubuntu 24.04.4 LTS Linux desktop |
| Linux toolchain | AVAILABLE | clang++ 18.1.3, CMake 3.28.3, Ninja 1.11.1, pkg-config 1.8.1 |
| Linux renderer | PARTIALLY_AVAILABLE | OpenGL uses llvmpipe software rendering; no `/dev/dri` device node |
| Native media tools | AVAILABLE | `/usr/bin/mpv`, `ffmpeg`, and `ffprobe` |
| Android SDK | BLOCKED_EXTERNAL | `ANDROID_HOME` and `ANDROID_SDK_ROOT` unset; Flutter doctor cannot locate SDK |
| ADB/emulator/physical Android | BLOCKED_EXTERNAL | `adb` absent; no emulator sources; no connected Android device |
| macOS/iOS | BLOCKED_EXTERNAL | Linux host; no Xcode, macOS runner, or simulator/device |
| Windows | BLOCKED_EXTERNAL | Linux host; no Windows runtime/runner/device |
| Browser | PARTIALLY_AVAILABLE | `/usr/bin/chromium` exists; `google-chrome` is absent and no browser automation runtime was established |
| Audio | BLOCKED_EXTERNAL | PulseAudio connection refused; `/dev/snd` absent |
| KVM/GPU device | BLOCKED_EXTERNAL/PARTIAL | `/dev/kvm` and `/dev/dri` absent; software llvmpipe renderer only |
| GitHub self-hosted runners | BLOCKED_EXTERNAL | API reports `total_count: 0` |
| Runtime workflow | BLOCKED_EXTERNAL | Existing workflow markers contain no `flutter drive`, `integration_test`, Patrol, Maestro, ADB, emulator, simctl, or device-install/runtime steps |

## Authorized and synthetic input inventory

The repository contains authorized synthetic local media fixtures from Wave 4: H.264/AAC MP4, direct H.264/AAC MPEG-TS, and local HLS with MPEG-TS segments. It also contains bounded, no-credential IPTV-org playlist metadata/probe evidence and synthetic Xtream transport fixtures. No real IPTV credential was provided with the Wave 5 attachment, and no credential-bearing provider endpoint is used.

| Input | Status | Permitted use |
|---|---|---|
| Synthetic MP4 | AVAILABLE | Native media-engine lifecycle and decoded-video fixture |
| Synthetic direct MPEG-TS | AVAILABLE | Direct TS demux/decode boundary; no conversion/proxy/transcode |
| Synthetic local HLS | AVAILABLE | Native HLS fixture; Web HLS evidence remains separate |
| Synthetic Xtream transport | AVAILABLE | Typed server/account/catalogue/application tests; not a real-provider claim |
| IPTV-org public lists | BOUNDED EXTERNAL | Playlist/category/language/country transport probes only; no credentials or media bodies |
| Authorized real provider credentials | NOT PROVIDED | Real server-to-catalogue-to-playback acceptance cannot be claimed |

## Exact external prerequisites

Wave 5 Android-first acceptance requires an Android SDK, platform tools/ADB, an emulator or authorized physical device, and an install/launch harness. Real provider acceptance requires authorized credentials or a sanctioned synthetic Xtream server that exposes the required account, expiration, catalogue, EPG, and stream-resolution behavior. Audio acceptance requires a usable output device or approved observable virtual sink. Subtitle and performance acceptance require controlled fixtures and a target capable of reporting rendered subtitles and profile-mode resource metrics. macOS/iOS, Windows, and additional Linux/Web target acceptance require their respective runtime environments.

The raw discovery command output is preserved in the terminal evidence generated during this task. No environment absence is replaced with a code workaround or an unsupported playback claim.
