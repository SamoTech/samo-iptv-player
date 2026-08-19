# Playback Backend Decision

## Decision

Adopt **media_kit 1.2.6**, `media_kit_video` 2.0.1, and `media_kit_libs_video` 1.0.7 as the first playback backend behind the existing `PlaybackEngine` contract. The adapter is implemented in `lib/infrastructure/media_kit_playback.dart`; the composition root calls `MediaKit.ensureInitialized()` as required by the package documentation [1] [2]. Provider-resolved stream URLs remain the only input to the engine. The adapter forwards only the stream URL and explicitly modeled User-Agent/Referer metadata; it does not accept arbitrary credential-bearing headers.

The decision is based on the documented platform matrix and capability coverage. media_kit documents Android, iOS, macOS, Windows, GNU/Linux, and Web video support, hardware/GPU acceleration, broad codec support, HTTP headers, track selection, external subtitles, buffering/error/position streams, playlists, and lifecycle disposal [1] [2]. This makes it a stronger first native candidate than a platform-only player for IPTV requirements, while still requiring target-runner verification.

## Web boundary

Web remains a separate verification boundary. HLS.js uses HTML5 video and MediaSource Extensions, supports adaptive live/VOD playback and recovery, and requires CORS-enabled HLS resources [3]. `video_player_web_hls` documents an hls.js-based Web integration but does not support `dart:io` file playback and remains browser-codec dependent [4]. The current repository does not claim a fully verified Web playback implementation; a browser-specific adapter and Web fixture gate remain outstanding.

## Platform evidence matrix

| Capability | Android | iOS | macOS | Windows | Linux | Web |
|---|---|---|---|---|---|---|
| media_kit package compatibility | Documented candidate | Documented candidate | Documented candidate | Documented candidate | Documented candidate | Documented candidate |
| Local build verified here | No Android SDK | Requires macOS | Requires macOS | Requires Windows | Missing desktop deps | Yes, Web app bundle only |
| IPTV live HLS/HTTP fixture | Pending device/runner | Pending device/runner | Pending runner | Pending runner | Pending runner | Pending browser fixture |
| MPEG-TS / non-HLS protocol | Unclaimed | Unclaimed | Unclaimed | Unclaimed | Unclaimed | Unclaimed |
| Subtitles | Adapter maps external URI | Pending runner | Pending runner | Pending runner | Pending runner | Pending browser fixture |
| Fullscreen/surface integration | Platform shell pending | Platform shell pending | Platform shell pending | Platform shell pending | Platform shell pending | Browser/player surface pending |

## Explicit non-claims

The repository does **not** claim that media_kit has been validated with real IPTV providers, real credentials, unauthorized portals, RTSP, RTMP, UDP, RTP, SRT, arbitrary MPEG-TS, hardware decoding on each target, DRM, catch-up, timeshift, recording, background playback, Android TV focus, or Web autoplay. These require authorized controlled fixtures and target-specific tests. A successful Dart compile or Web bundle is not playback evidence.

## Required next gates

The next playback tasks are to add a controlled local HLS fixture, connect engine events to `PlaybackController` state, add platform-specific video surfaces, run native hosted-runner builds, run Web browser playback with CORS-enabled fixture assets, verify subtitle and recovery behavior, and record per-platform evidence. No production release or store publication can pass before those gates.

## References

[1]: https://pub.dev/packages/media_kit "media_kit package installation, platform matrix, and capabilities"
[2]: https://github.com/media-kit/media-kit "media_kit repository usage, initialization, controls, tracks, and lifecycle"
[3]: https://github.com/video-dev/hls.js "HLS.js browser playback, supported features, MSE/native HLS boundaries, and CORS requirement"
[4]: https://pub.dev/packages/video_player_web_hls "Flutter Web HLS package behavior and browser limitations"
