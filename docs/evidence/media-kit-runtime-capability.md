# media_kit Runtime Capability Audit

**Baseline:** `46cde4d`  
**Package:** `media_kit ^1.2.6`, `media_kit_video ^2.0.1`, `media_kit_libs_video ^1.0.7`  
**Rule:** API presence and build success do not establish runtime support. A video claim requires application-generated decoded-frame evidence; an audio claim requires actual audio initialization evidence.

## Evidence basis

The official [media_kit repository](https://github.com/media-kit/media-kit) describes the project as a cross-platform Flutter/Dart audio and video player and lists platform integrations. The official [Player API](https://pub.dev/documentation/media_kit/latest/media_kit/Player-class.html) exposes lifecycle, playback, seek, screenshot, stream, track, and disposal APIs. The local resolved package source confirms `PlayerStream` exposes `track`, `tracks`, `width`, `height`, `position`, `duration`, `buffering`, `playing`, `audioParams`, and related streams; its track models expose identifiers, language, codec, dimensions, frame rate, bitrate, and channel metadata. These sources support implementation and observation, not universal support claims.

## Capability matrix

| Capability | Classification | Evidence | Limitation |
|---|---|---|---|
| Native backend candidate | SUPPORTED_BY_DOCUMENTATION | Official media_kit repository/API; existing `MediaKitPlaybackEngine` | Target runtime and decoded-frame evidence remain platform-specific |
| Web media_kit candidate | NOT_VERIFIED | Existing adapter composes a media_kit candidate only where resolver selects it | Verified Web HLS uses `WebHlsPlaybackEngine`/hls.js; media_kit Web failure was recorded historically and is not reopened without regression evidence |
| HTTP/HTTPS source open | SUPPORTED_BY_DOCUMENTATION | `Player.open(Media(...))` and existing adapter | Open completion is not playback acceptance |
| HLS manifest/variant/segment | NOT_VERIFIED for media_kit native in this repository | Adapter can open URI; no current native decoded-frame record | Controlled Web HLS is verified through hls.js/MSE, not media_kit |
| Direct MPEG-TS | NOT_VERIFIED / BLOCKED_EXTERNAL | Existing controlled fixture transport and resolver evidence; no direct Web backend | Native runner/device required for demux, codec, and decoded-frame evidence; no proxy or HLS conversion |
| MP4/progressive video | VERIFIED only for controlled Web local fixture through browser-native backend | Existing bounded Web MP4 evidence | Not a universal media_kit or platform claim |
| Video track inventory | SUPPORTED_BY_DOCUMENTATION; runtime NOT_VERIFIED | Local media_kit `Tracks.video`; Wave 2 adapter mapping | No target stream runtime record yet |
| Audio track inventory | SUPPORTED_BY_DOCUMENTATION; runtime NOT_VERIFIED | Local media_kit `Tracks.audio`; Wave 2 adapter mapping | Actual audio initialization must be observed |
| Subtitle inventory/selection | SUPPORTED_BY_DOCUMENTATION; runtime NOT_VERIFIED | Local media_kit subtitle model and selection API; Wave 2 adapter mapping | Format/backend evidence is target-specific |
| Codec metadata | SUPPORTED_BY_DOCUMENTATION; runtime NOT_VERIFIED | media_kit track `codec` field and domain codec enums | No universal H.264/H.265/VP8/VP9/AV1 or AAC/MP3/AC3/EAC3/Opus/Vorbis claim |
| Dimensions/frame rate/bitrate | SUPPORTED_BY_DOCUMENTATION; runtime PARTIAL | media_kit track fields and existing width/height runtime events | Only application-observed values are reportable |
| Buffering state | PARTIAL | Existing media_kit buffering stream maps to explicit buffering runtime events and `PlaybackBufferState` | Buffer duration/stall reason requires target runtime observations |
| Seek | SUPPORTED_BY_DOCUMENTATION; runtime NOT_VERIFIED by platform | Existing engine forwards `Player.seek` | Live seek and per-platform support remain unverified |
| Volume/mute | SUPPORTED_BY_DOCUMENTATION | Existing engine set-volume mapping and Wave 2 controller mute contract | Runtime audio output evidence remains pending |
| Hardware acceleration | NOT_VERIFIED | Capability resolver marks native as candidate | No target-specific acceleration measurement is present |
| Lifecycle/disposal | PARTIAL | Existing adapter subscribes/cancels player streams and disposes player; session has terminal disposal | Target lifecycle smoke remains external |
| Error categories/recovery | PARTIAL | Sanitized application diagnostics, bounded recovery policy, existing engine error events | Native decoder/codec/manifest/segment recovery outcomes require runtime evidence |
| Android | BLOCKED_EXTERNAL | Hosted Android release build only | SDK/emulator/device decoded-frame and audio evidence required |
| iOS | BLOCKED_EXTERNAL | Hosted unsigned validation build only | macOS runner/device/signing/runtime prerequisites required |
| Windows | BLOCKED_EXTERNAL | Hosted Windows release build only | Native launch, surface, controls, and decoded-frame evidence required |
| macOS | BLOCKED_EXTERNAL | Hosted macOS release build only | Separate from iOS; native runtime evidence required |
| Linux | BLOCKED_EXTERNAL | Hosted Linux release build only | Approved runner lacks required native runtime prerequisites |

## Implementation audit result

`MediaKitPlaybackEngine` remains the primary native backend candidate and now maps backend-reported media_kit track inventories into backend-neutral `PlaybackTrack` values and exposes selection only through `PlaybackTrackEngine`. It still refuses to promote `open()` or metadata into decoded-frame acceptance. The existing screenshot probe remains the application-generated native decoded-frame observation mechanism when a target provides a usable media_kit surface.

The verified Web HLS path is not changed by this audit. Direct Web RTSP, RTMP, RTP, UDP, SRT, and MPEG-TS remain explicitly unavailable or not verified. No IPTV proxy, CORS relay, credential-forwarding proxy, or speculative codec/platform claim is introduced.

## References

[1]: https://github.com/media-kit/media-kit "Official media_kit repository"
[2]: https://pub.dev/documentation/media_kit/latest/media_kit/Player-class.html "Official media_kit Player API reference"
[3]: https://github.com/media-kit/media-kit/blob/main/media_kit/lib/src/models/player_stream.dart "Official PlayerStream source"
[4]: https://docs.flutter.dev/install/archive "Official Flutter SDK archive"
[5]: https://docs.flutter.dev/install/manual "Official Flutter manual installation"
