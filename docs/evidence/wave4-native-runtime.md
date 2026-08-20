# Wave 4 Native Runtime Evidence

**Target:** Linux desktop on Ubuntu 24.04.4 LTS, x86_64
**Engine:** Existing `media_kit` 1.2.6 + `media_kit_video` 2.0.1 + system `libmpv` 0.37.0
**Probe:** `tool/wave4_native_probe.dart`, using the documented `Player` + `VideoController` + `Video` surface path
**Fixture policy:** Synthetic local fixtures generated with FFmpeg; no random IPTV service, provider credential, proxy, relay, or credential-bearing URL was used.
**Runtime timestamp:** 2026-08-20 UTC

## Environment preparation

The initial Linux build was blocked by missing Flutter desktop prerequisites, then by `libsecret-1`, then by the missing system `libmpv` development package. The official Flutter Linux setup prerequisites were installed, followed by the official `flutter_secure_storage` Libsecret prerequisite and the official media_kit GNU/Linux `libmpv-dev`/`mpv` prerequisites. Because Flutter’s CMake install phase defaulted to `/usr/local` under an unprivileged sandbox, the build was staged with a workspace-local CMake `DESTDIR`, following official CMake guidance.[1] [2] [3] [4]

After setup, `flutter doctor -v` reported the Linux toolchain as available and `flutter devices` reported one Linux desktop device. Android SDK/ADB/emulator, Chrome, iOS, macOS, Windows, and hardware GPU/audio device evidence remained unavailable.

## Synthetic fixture metadata

| Fixture | Container | Video | Audio | Duration | Source evidence |
|---|---|---|---|---:|---|
| `synthetic-h264-aac.mp4` | MP4 | H.264, 320×180, 30 fps | AAC, 48 kHz, 1 channel | 5.000 s | `build/wave4-fixtures/mp4.ffprobe.json` |
| `synthetic-h264-aac.ts` | MPEG-TS | H.264, 320×180, 30 fps | AAC, 48 kHz, 1 channel | 5.021 s | `build/wave4-fixtures/ts.ffprobe.json` |
| `fixture.m3u8` | HLS VOD with MPEG-TS segments | H.264, 320×180 | AAC, 48 kHz, 1 channel | 6 s configured | `scripts/generate_hls_fixture.sh` output and local server log |

FFprobe is used only to describe the synthetic input fixtures. It is not treated as evidence that the Flutter application decoded them.

## Native probe results

| Path | Open | Demux/track inventory | Video parameters | Decoded frames | Audio initialization | Buffer/recovery | Controls | Disposal | Classification |
|---|---|---|---|---:|---|---|---|---|---|
| Local MP4 | PASS | H.264 and AAC tracks observed | 320×180, aspect 1.7778 | **33** | **NOT_VERIFIED**; `Could not open/initialize audio device -> no sound.` | Buffer ended → started → ended; no recovery required | play, pause, resume, seek, stop all completed | PASS | Video `VERIFIED` on this Linux fixture; audio `BLOCKED_EXTERNAL` |
| Local MPEG-TS | PASS | H.264 and AAC tracks observed | 320×180, aspect 1.7778 | **39** | **NOT_VERIFIED**; no audio device | Buffer ended → started → ended; no recovery required | play, pause, resume, seek, stop all completed | PASS | MPEG-TS video `VERIFIED` on this Linux fixture; audio `BLOCKED_EXTERNAL` |
| Local HTTP HLS manifest and segments | PASS | H.264 and AAC tracks observed | 320×180, aspect 1.7778 | **44** | **NOT_VERIFIED**; no audio device | Buffer ended → started → ended; no recovery required | play, pause, resume, seek, stop all completed | PASS | Native HLS video `VERIFIED` on this Linux fixture; audio `BLOCKED_EXTERNAL` |

The probe produced `firstFrameAtUtc` values of `2026-08-20T04:38:53.220459Z` for MP4, `2026-08-20T04:39:08.829918Z` for MPEG-TS, and `2026-08-20T04:40:54.622204Z` for HLS. These timestamps come from the probe’s screenshot observation after a rendered `VideoController` surface was mounted; they are not inferred from HTTP status or metadata.

The probe also recorded `openCompleted`, `playCompleted`, `pauseCompleted`, `resumeCompleted`, `seekCompleted`, `stopCompleted`, and `disposed` as true for all three paths. The native runtime emitted a generic `Could not open codec.` message during the runs while still exposing H.264 video parameters and decoded screenshots; this is preserved as a runtime error observation and is not suppressed or reclassified as success. The audio-device error is the decisive reason audio initialization is not marked verified.

## What this proves

This is the first actual native Linux media-engine evidence beyond build success. The existing media_kit/libmpv backend can open, demux, expose H.264/AAC track inventory, render H.264 video frames through the production-style `VideoController`/`Video` surface, handle basic controls, observe buffering transitions, and dispose on the synthetic MP4, direct MPEG-TS, and local HTTP HLS paths.

It does **not** prove real-provider playback, subscription/server/account integration, audio output, subtitles, hardware acceleration, performance, Android/iOS/macOS/Windows runtime, release signing, or universal codec/container support. It also does not satisfy the Wave 4 full-chain acceptance by itself because the fixture is synthetic and audio initialization is blocked.

## Exact blockers

The Linux sandbox has no usable audio output device or configured audio server for the native application; media_kit/libmpv reports `Could not open/initialize audio device -> no sound.` Audio acceptance therefore requires an authorized target with a working audio device or an approved virtual audio sink whose output path can be observed honestly.

The environment still has no Android SDK/ADB/emulator, no iOS/macOS/Windows target, no Chrome executable for local browser automation, no attached self-hosted GitHub runner, and no authorized IPTV provider credentials or sanctioned runtime server. The existing GitHub-hosted Build Matrix performs builds and artifact validation only; it has no emulator/device/integration-runtime job.

## References

[1]: https://docs.flutter.dev/platform-integration/linux/setup "Flutter official Linux desktop setup"
[2]: https://pub.dev/packages/flutter_secure_storage "Official flutter_secure_storage package documentation"
[3]: https://pub.dev/documentation/media_kit/latest/ "Official media_kit API documentation and GNU/Linux installation guidance"
[4]: https://cmake.org/cmake/help/latest/envvar/DESTDIR.html "CMake official DESTDIR documentation"
[5]: https://pub.dev/documentation/media_kit_video/latest/media_kit_video/VideoController-class.html "Official media_kit_video VideoController API"
[6]: https://ffmpeg.org/ffmpeg.html "FFmpeg official demux/decode documentation"


## Final hosted implementation checkpoint

Implementation checkpoint: `f63e104926cb9fc7c3ec43b7481f758b6010a3ad` (`feat(wave4): verify bounded native media runtime`). Only this final Wave 4 implementation checkpoint was awaited under the repository workflow policy. Every associated hosted record completed successfully.

| Workflow/job | Run or job ID | Result |
|---|---:|---|
| Flutter CI | `32334146882` | SUCCESS |
| Security | `32334146850` | SUCCESS |
| Flutter Build Matrix | `32334146926` | SUCCESS |
| Windows release build | `96320293700` | SUCCESS |
| macOS release build | `96320293771` | SUCCESS |
| iOS unsigned validation build | `96320293816` | SUCCESS |
| Android and Web release builds | `96320293823` | SUCCESS |
| Linux release build | `96320293845` | SUCCESS |
| Hosted artifact validation and checksums | `96321448506` | SUCCESS |
| Vercel validation and health | `32334146930` | SUCCESS |
| Vercel callback validation | `32334340255` | SUCCESS |

These hosted results verify source/build/security/artifact/deployment gates only. They do not promote the Linux fixture evidence to Android, iOS, Windows, macOS, or universal provider/runtime/audio/subtitle/performance/release claims.
