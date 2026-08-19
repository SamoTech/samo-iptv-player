# Playback Backend Decision

## Decision

Adopt **media_kit 1.2.6**, `media_kit_video` 2.0.1, and `media_kit_libs_video` 1.0.7 as the first playback backend behind the existing `PlaybackEngine` contract. The adapter is implemented in `lib/infrastructure/media_kit_playback.dart`; the composition root calls `MediaKit.ensureInitialized()` as required by the package documentation [1] [2]. Provider-resolved stream URLs remain the only input to the engine. The adapter forwards only the stream URL and explicitly modeled User-Agent/Referer metadata; it does not accept arbitrary credential-bearing headers.

The decision is based on the documented platform matrix and capability coverage. media_kit documents Android, iOS, macOS, Windows, GNU/Linux, and Web video support, hardware/GPU acceleration, broad codec support, HTTP headers, track selection, external subtitles, buffering/error/position streams, playlists, and lifecycle disposal [1] [2]. This makes it a stronger first native candidate than a platform-only player for IPTV requirements, while still requiring target-runner verification.

## Web boundary

Web remains a separate verification boundary. The controlled same-origin MP4 fixture has produced a decoded Web frame, and a local synthetic H.264/AAC HLS fixture now passes playlist/segment MIME, controlled CORS, manifest-reference, and segment-byte checks. The Samo application has not yet produced an HLS decoded frame; the sampled iptv-org HLS route remained buffering or was externally blocked, so HLS is not solved. HLS.js uses HTML5 video and MediaSource Extensions, supports adaptive live/VOD playback and recovery, and requires CORS-enabled HLS resources [3]. `video_player_web_hls` documents an hls.js-based Web integration but remains browser-codec dependent [4]. No fallback backend is introduced because no authorized controlled fixture has demonstrated a specific media_kit HLS compatibility gap that a second backend would solve.

## Platform evidence matrix

| Capability | Android | iOS | macOS | Windows | Linux | Web |
|---|---|---|---|---|---|---|
| media_kit package compatibility | Documented candidate | Documented candidate | Documented candidate | Documented candidate | Documented candidate | Documented candidate |
| Local build verified here | No Android SDK | Requires macOS | Requires macOS | Requires Windows | Missing desktop deps | Yes, Web app bundle only |
| IPTV live HLS/HTTP fixture | Pending device/runner | Pending device/runner | Pending runner | Pending runner | Pending runner | Local synthetic fixture transport only; application decoded frame pending |
| MPEG-TS / non-HLS protocol | Unclaimed | Unclaimed | Unclaimed | Unclaimed | Unclaimed | Unclaimed |
| Subtitles | Adapter maps external URI | Pending runner | Pending runner | Pending runner | Pending runner | Pending browser fixture |
| Fullscreen/surface integration | Platform shell pending | Platform shell pending | Platform shell pending | Platform shell pending | Platform shell pending | Browser/player surface pending |

## Explicit non-claims

The repository does **not** claim that media_kit has been validated with real IPTV providers, real credentials, unauthorized portals, RTSP, RTMP, UDP, RTP, SRT, arbitrary MPEG-TS, hardware decoding on each target, DRM, catch-up, timeshift, recording, background playback, Android TV focus, or Web autoplay. These require authorized controlled fixtures and target-specific tests. A successful Dart compile or Web bundle is not playback evidence.

## Required next gates

The next playback tasks are to connect the controlled local fixture to a verified provider/application input path, complete manifest/segment/demux/decoded-frame evidence, connect engine events to `PlaybackController` diagnostics, add platform-specific video-surface evidence, run native target tests, verify subtitle and recovery behavior, and record per-platform findings. The current matrix explicitly records Web MP4 VERIFIED, HLS Web UNRESOLVED, and native HLS NOT VERIFIED. No production release or store publication can pass before those gates.

## References

[1]: https://pub.dev/packages/media_kit "media_kit package installation, platform matrix, and capabilities"
[2]: https://github.com/media-kit/media-kit "media_kit repository usage, initialization, controls, tracks, and lifecycle"
[3]: https://github.com/video-dev/hls.js "HLS.js browser playback, supported features, MSE/native HLS boundaries, and CORS requirement"
[4]: https://pub.dev/packages/video_player_web_hls "Flutter Web HLS package behavior and browser limitations"

## Protocol-aware continuation decision

The phase now routes provider-resolved media through `ResolvedStream` → `StreamProtocolDetector` → `PlaybackCapabilityResolver` → `PlaybackBackendResolver`/`PlaybackBackendSelector` before the existing `PlaybackEngine`. M3U remains a playlist/container; Xtream and MAG/Stalker remain provider/control-plane protocols. The resolved entry, not the provider label, determines the media protocol and backend outcome.

The first backend remains media_kit. The resolver returns a media_kit candidate with `PARTIAL` or `NOT_VERIFIED` when only package/transport evidence exists, and returns no backend with `UNSUPPORTED` for Web RTSP, RTMP, RTP, UDP, and SRT. It does not add an IPTV proxy, credential-forwarding relay, SSRF-prone stream proxy, open CORS relay, or speculative fallback.

The controller now exposes `StreamHealthState` and `PlaybackDiagnostic` with protocol, backend, stage, retryability, platform, timestamp, commit, and app-version fields. Diagnostic URI serialization is origin-only because provider paths can contain credentials or signed-resource material.

The controlled direct MPEG-TS fixture passed FFmpeg/ffprobe and localhost `video/mp2t` transport checks but did not produce an application decoded frame. The controlled HLS fixture retains its prior manifest/variant/segment transport evidence without an application decoded frame. The Web shell and release bundle passed; native target rows remain separate and `NOT_VERIFIED` unless a target-specific decoded-frame observation exists.

See `docs/evidence/PLAYBACK_PROTOCOL_MATRIX.md`, `docs/evidence/protocol-fixtures.md`, `docs/evidence/protocol-platform-status.md`, and `build/protocol-static-boundary-scan.txt` for the current evidence boundary.
