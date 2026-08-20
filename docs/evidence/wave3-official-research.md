# Wave 3 Official Research Notes

**Research date:** 2026-08-20  
**Scope:** official media playback, Flutter platform, browser HLS, and native media-library boundaries for Wave 3.

## Sources reviewed

| Source | Findings relevant to implementation |
|---|---|
| [media_kit repository][1] | The official repository describes media_kit as a cross-platform Flutter/Dart video and audio player covering Android, iOS, macOS, Windows, GNU/Linux, and Web. The repository contains separate package/library areas and platform-specific implementations; this supports using it as the mature native integration rather than duplicating a decoder. Platform support is not decoded-runtime proof for this application. |
| [media_kit Player API][2] | The official API exposes instantaneous `state`, reactive `stream` observations, `open`, `play`, `pause`, `seek`, `screenshot`, `setAudioTrack`, `setSubtitleTrack`, `setVideoTrack`, and `dispose`. The existing adapter already uses these boundaries. A successful `open` or a track inventory must not be promoted to decoded-frame or audio-initialization evidence. |
| [hls.js API][3] | The existing Web HLS path must remain hls.js/MSE based. Its event-driven manifest, level, fragment, buffer, error, and media-element integration provide runtime observations, but browser-compatible support must be classified separately from native media_kit support. |
| [Flutter video playback recipe][4] | Flutter's official recipe presents plugin-backed video playback with explicit platform limitations; platform build support does not remove the need for target runtime verification. |
| [FFmpeg documentation][5] | FFmpeg separates transport/input, demuxing, decoding, and output concepts. Any future FFmpeg/native dependency would require licensing, ABI, architecture, package integration, and runtime verification; no random or proprietary binaries should be added. |

## Safe implementation decisions

The repository will extend typed capability and diagnostics contracts, provider/account/expiration models, and deterministic negative tests before attempting any runtime claim. The verified `WebHlsPlaybackEngine` will not be rewritten. No proxy, open CORS relay, credential-forwarding service, URL-based codec claim, or native MPEG-TS backend will be added without an authorized target runtime and a separate licensing/build review.

The current media_kit adapter maps the official `Tracks` API and observes video parameters, audio parameters, buffering, position, completion, backend errors, and screenshot-based decoded-frame signals. It does not yet provide a codec/container capability registry or complete provider/account/expiration application state. Those are the first feasible Wave 3 implementation gaps.

[1]: https://github.com/media-kit/media-kit "Official media_kit repository"
[2]: https://pub.dev/documentation/media_kit/latest/media_kit/Player-class.html "Official media_kit Player API"
[3]: https://github.com/video-dev/hls.js/blob/master/docs/API.md "Official hls.js API documentation"
[4]: https://docs.flutter.dev/cookbook/plugins/play-video "Flutter official video playback recipe"
[5]: https://ffmpeg.org/ffmpeg.html "Official FFmpeg documentation"

## Additional browser-verified findings

The official hls.js API documents a single error event carrying error type, details, and fatality. It distinguishes network, media, key-system, mux, and other errors, and documents bounded fatal media recovery through `recoverMediaError()`, while warning against indiscriminate recovery loops. This supports the existing categorized recovery policy and argues for preserving the Web HLS implementation rather than adding an unbounded retry path.

Flutter’s official `video_player` recipe states that the plugin uses AVPlayer on iOS and ExoPlayer on Android, does not work on Linux and Windows, requires physical iOS-device testing for network-hosted videos, and has Web-specific `dart:io` limitations. This confirms that Flutter plugin/API support and hosted compilation cannot be treated as target runtime proof, and that media_kit remains the project’s cross-platform native candidate with independent platform classification.

The official FFmpeg documentation models demuxing as reading a file/network source and producing packets for elementary streams, while decoders consume packets and produce raw frames. The official legal page states that FFmpeg is LGPLv2.1-or-later with optional GPL components, and provides a compliance checklist for redistribution. Therefore Wave 3 can safely add classification/metadata contracts now, but it must not add bundled native FFmpeg binaries or new decoder dependencies without a separate license, architecture, ABI, checksum, build, and runtime review.

[6]: https://ffmpeg.org/legal.html "Official FFmpeg license and legal considerations"
