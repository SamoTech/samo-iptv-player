# Wave 4 Official Media-Engine Research

**Scope:** media_kit/libmpv capability audit, Android format boundaries, Web HLS boundary, and FFmpeg decision gate.
**Rule:** Package/documentation claims are not runtime verification. Every target codec/container/audio/subtitle claim remains evidence-gated until a target produces decoded frames and actual audio/subtitle observations.

## media_kit and libmpv

The official media_kit package page for version 1.2.6 describes a cross-platform Flutter/Dart video and audio player and lists Android, iOS, macOS, Windows, GNU/Linux, and Web as package platforms. It documents native video dependencies through `media_kit_libs_video`, a `Player` abstraction, `VideoController`, queue operations, HTTP headers, track selection, external subtitle/audio loading, audio-device selection, screenshots, and disposal. The same page distinguishes Web as a separate platform implementation and documents the need for explicit `MediaKit.ensureInitialized()` before player use.[1]

The official Player API documentation states that the Player exposes high-level playback control, state and event streams, media opening, play/pause, seek, volume, audio-device selection, track selection, screenshots, and disposal. These APIs establish the integration boundary and observability surface; the presence of a `Track`, `Media`, `PlayerState`, or `open()` method does not prove that a particular IPTV stream demuxed, decoded, initialized audio, or rendered a frame.[2]

The official media_kit repository identifies libmpv-backed native playback and a distinct Web implementation. The repository’s supported-platform and README claims are therefore treated as documented capability, not as target runtime evidence. Wave 4 must verify the exact stream path on each target separately.

## Android format boundary

Android’s official supported-media-formats page distinguishes codec, container, extractor, and network/container details. Relevant documented examples include H.264 in MPEG-4 and MPEG-TS with constraints, H.265/HEVC in MPEG-4 and Matroska, MPEG-4 Part 2 in MPEG-4, VP8 in WebM, VP9 in WebM/Matroska/MPEG-4, AV1 on newer Android versions, AAC LC in MPEG-4/ADTS/MPEG-TS, MP3 in MP3/MPEG-4/Matroska on documented versions, Opus in Ogg/MPEG-4/Matroska/WebM, and PCM/WAVE. Android’s page also warns that device support can vary and that platform tables describe Android platform support rather than the application’s actual media_kit/libmpv runtime.[3]

The Android table is useful for fixture selection and expected platform prerequisites, but it cannot mark a SamoTech row `VERIFIED`. Wave 4 requires an actual Android launch, provider/catalogue/stream path, demux, codec, decoded frame, audio initialization, controls, recovery, and disposal observation.

## Web HLS boundary

The existing Wave 3 controlled Web HLS evidence remains preserved and must not be rewritten: 19 decoded frames at 320×180 through the existing hls.js/MSE path. Wave 4 explicitly forbids modifying `WebHlsPlaybackEngine` unless a regression is proven. Direct Web MPEG-TS remains unsupported in the current architecture.

## FFmpeg and native dependency gate

FFmpeg is not added merely because it is broad. Before adding any native media dependency, the project must prove the exact media_kit/libmpv gap, then perform license/LGPL/GPL review, ABI and architecture review, platform integration review, Web applicability review, binary-size review, reproducible-build review, checksum/provenance review, and a runtime verification plan. The official FFmpeg documentation describes the demux/decode pipeline; the official legal page requires project-specific licensing review before redistribution.[4] [5]

## Decision for the next implementation phase

The smallest legitimate next path is to audit and exercise the existing media_kit/libmpv adapter and controlled fixtures first. No FFmpeg dependency, custom decoder, MPEG-TS proxy, HLS conversion, or proprietary codec binary is justified by the current evidence. If the local environment remains blocked, the repository must document the exact stage and use an authorized target runner or sanctioned fixture rather than claiming runtime success.

## References

[1]: https://pub.dev/packages/media_kit "Official media_kit package page and README"
[2]: https://pub.dev/documentation/media_kit/latest/media_kit/Player-class.html "Official media_kit Player API documentation"
[3]: https://developer.android.com/media/platform/supported-formats "Android official supported media formats"
[4]: https://ffmpeg.org/ffmpeg.html "FFmpeg official documentation"
[5]: https://ffmpeg.org/legal.html "FFmpeg official legal and licensing guidance"
[6]: https://github.com/video-dev/hls.js/blob/master/docs/API.md "Official hls.js API documentation"
[7]: https://github.com/media-kit/media-kit "Official media_kit repository"

## Additional official findings

FFmpeg’s official documentation describes demuxers as components that read input sources, expose metadata and elementary streams, and send encoded packets to decoders or muxers. It describes decoders as components that receive compressed packets and produce raw video frames or PCM audio. This confirms the Wave 4 acceptance distinction between transport/open, demux, codec/decoder, decoded frame, and audio initialization.[4]

The official hls.js API documents bounded fatal-error handling: media errors may be recovered with `recoverMediaError()` only in the appropriate media-error state, fatal network errors require policy handling rather than an immediate restart loop, and unrecoverable errors should destroy the Hls instance. This supports the project’s existing categorized and bounded recovery policy; it does not make HLS.js a Web MPEG-TS backend.[6]

## Linux setup and licensing findings

Flutter’s official Linux setup page lists `clang`, `cmake`, `ninja-build`, `pkg-config`, `libgtk-3-dev`, and `libstdc++-12-dev` as prerequisites for running and building Linux desktop applications. This matches the current `flutter doctor -v` failures for clang++, CMake, Ninja, and GTK development libraries.[8]

FFmpeg’s official legal page states that FFmpeg is LGPL 2.1-or-later with optional GPL components, and that enabling GPL/nonfree components changes the licensing obligations. Its checklist includes build configuration, source/binary correspondence, modification disclosure, and redistribution requirements. No FFmpeg dependency is justified until a verified media_kit/libmpv capability gap and a complete license/provenance/build plan exist.[5]

[8]: https://docs.flutter.dev/platform-integration/linux/setup "Flutter official Linux desktop setup"

## Secure-storage Linux prerequisite

The official `flutter_secure_storage` 11.0.0 package documentation states that the plugin supports Android, iOS, macOS, Windows, Linux, and Web using platform-specific secure mechanisms, and its Linux implementation links against Libsecret. The current Linux native build failure explicitly requested `libsecret-1>=0.18.4`, so installing the development package is an official prerequisite repair rather than a media-engine change. The documentation also states that Web secure storage requires HTTPS or localhost and that Android secure storage has platform-specific backup/encryption considerations.[9]

[9]: https://pub.dev/packages/flutter_secure_storage "Official flutter_secure_storage package documentation"

## media_kit Linux native library prerequisite

The official media_kit API documentation’s GNU/Linux installation guidance says to install `libmpv-dev` and `mpv` on Ubuntu/Debian systems. It also states that the package’s format list is a list of formats rather than containers, that one container may contain different formats, and that Web format support depends on the browser and is more limited than native support.[1]

## Linux staging diagnosis

The Linux build now finds Flutter’s Linux prerequisites and the system `libmpv` dependency, but the Flutter/CMake install step defaults to `/usr/local` and fails under the unprivileged sandbox. Official CMake documentation defines `DESTDIR` as a Unix staging mechanism that prepends a writable staging directory to the configured install prefix. The next retry will use a workspace-local `DESTDIR`, not `sudo` installation or a project-code workaround.[10]

[10]: https://cmake.org/cmake/help/latest/envvar/DESTDIR.html "CMake official DESTDIR documentation"

## Linux application-directory runtime failure

The official path_provider API documentation defines `getApplicationDocumentsDirectory()` as the location for user-generated or non-recreatable data and explicitly states that it throws `MissingPlatformDirectoryException` when the platform cannot provide that directory. The Linux release smoke launch reached the Flutter application and media_kit plugin registration, but Drift initialization failed at this documented path-provider boundary because the sandbox did not provide an application documents directory.[11]

[11]: https://pub.dev/documentation/path_provider/latest/path_provider/getApplicationDocumentsDirectory.html "Official path_provider API documentation"

## Runtime observation API corrections

The official media_kit 1.2.6 `VideoParams` API exposes width/height (`w`/`h`), rotation, aspect, pixel format, color, and related video-output properties; it does not expose `fps` or `codec` on `VideoParams`. The official `AudioParams` API exposes `format`, `sampleRate`, `channels`, `channelCount`, and `hrChannels`; it does not expose a `codec` field. The temporary native probe was corrected to match these documented APIs rather than infer fields from other track models.[12] [13]

[12]: https://pub.dev/documentation/media_kit/latest/media_kit/VideoParams-class.html "Official media_kit VideoParams API"
[13]: https://pub.dev/documentation/media_kit/latest/media_kit/AudioParams-class.html "Official media_kit AudioParams API"

## Native video surface requirement

The official `media_kit_video` documentation states that `VideoController` initializes video output for an existing `Player`, and passing that controller to the `Video` widget causes the video output to be displayed. The native probe initially used `Player` without a `VideoController`/`Video` surface, so its zero screenshot/frame result cannot be used to conclude that H.264 decoding is unavailable. The probe will be updated to exercise the documented rendering path.[14] [15]

[14]: https://pub.dev/packages/media_kit_video "Official media_kit_video package"
[15]: https://pub.dev/documentation/media_kit_video/latest/media_kit_video/VideoController-class.html "Official media_kit_video VideoController API"
