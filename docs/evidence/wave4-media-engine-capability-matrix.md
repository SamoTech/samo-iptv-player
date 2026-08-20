# Wave 4 Media-Engine Capability Matrix

**Baseline:** Wave 3 implementation commit `4426f9cb39b1bf8ace524333a71af542af56ca4b`
**Selected engine:** Existing media_kit 1.2.6 + media_kit_video 2.0.1 + media_kit_libs_video 1.0.7 for native candidates; preserved hls.js 1.7.0/MSE engine for Web HLS.
**Rule:** `DOCUMENTED` is not `RUNTIME_VERIFIED`. A row becomes `RUNTIME_VERIFIED` only after a target produces the required demux, codec/decoder, decoded-frame, audio, subtitle, or disposal observation.

## Status vocabulary

| Status | Meaning |
|---|---|
| DOCUMENTED | Stated by an official platform/package/backend source or documented architecture boundary |
| IMPLEMENTED | The current application has an adapter/control path for the item |
| RUNTIME_VERIFIED | The exact target/path produced the required runtime observation |
| NOT_VERIFIED | A candidate path or API exists, but the exact target/runtime observation is absent |
| UNSUPPORTED | The current platform/backend intentionally has no legitimate path |
| BLOCKED_EXTERNAL | Verification requires an unavailable runner, device, sanctioned fixture, credential, or release prerequisite |

## Container and protocol matrix

| Input/media path | Documented | Implemented | Runtime verified | Current classification | Exact boundary |
|---|---|---|---|---|---|
| HTTP/HTTPS progressive MP4 | Yes | Yes, via `Media` open | Linux native fixture: H.264 320×180, 33 decoded frames, controls/disposal pass; audio device not initialized | Linux native video `RUNTIME_VERIFIED` bounded; audio `BLOCKED_EXTERNAL`; other targets `NOT_VERIFIED` | Open, decode, frame, audio, and disposal are measured per target |
| HLS with MPEG-TS segments | Yes for media_kit/libmpv candidate and hls.js Web path | Yes, native candidate plus preserved Web HLS backend | Web controlled fixture: 19 frames at 320×180; Linux native local HTTP fixture: 44 frames at 320×180, controls/disposal pass; audio not initialized | Web and Linux native video `RUNTIME_VERIFIED` bounded; audio `BLOCKED_EXTERNAL`; other targets `NOT_VERIFIED` | Web and native engines are independent; no universal HLS claim |
| HLS with fMP4 segments | Documented by HLS ecosystem/backend boundary | Web/native candidate paths exist | No exact Wave 4 fixture evidence | `NOT_VERIFIED` | Requires manifest, variant, segment, demux, codec, audio, frame, and recovery evidence |
| Direct HTTP/HTTPS MPEG-TS | Platform/backend documentation indicates possible native candidates | `Media` open path exists; no Web backend selected | Linux native local fixture: H.264 320×180, 39 decoded frames, controls/disposal pass; audio device unavailable | Linux native video `RUNTIME_VERIFIED` bounded; audio `BLOCKED_EXTERNAL`; other targets `NOT_VERIFIED`; Web `UNSUPPORTED` | Do not convert, proxy, transcode, or fake TS as HLS |
| WebM/Matroska/FLV | Package/backend/platform documentation is broad | Native candidate via media_kit | No exact target observation | `NOT_VERIFIED` | Codec/container tuple must be tested, not inferred |
| RTSP | media_kit API examples/documented native candidate | Resolution boundary exists | No target runtime evidence | Web `UNSUPPORTED`; native `NOT_VERIFIED` | Provider/media separation retained |
| RTMP | Original boundary/classification only | Resolution boundary exists | No target runtime evidence | Web `UNSUPPORTED`; native `NOT_VERIFIED` | No proxy or relay |
| RTP/UDP | Original boundary/classification only | Resolution boundary exists | No target runtime evidence | Web `UNSUPPORTED`; native `NOT_VERIFIED` | Local-network and target-backend prerequisites |
| SRT | Original boundary/classification only | Resolution boundary exists | No target runtime evidence | Web `UNSUPPORTED`; native `NOT_VERIFIED` | No unsupported claim from URI detection |
| M3U/M3U8 input | M3U/M3U8 are playlist/manifest inputs | Provider parser and resolver implemented | Not a media decode row | `IMPLEMENTED`, not a codec claim | Each resolved entry is classified by actual media protocol |

## Video codec matrix

| Codec | Official/documented boundary | Application representation | Runtime status |
|---|---|---|---|
| H.264/AVC | Android/platform and media backend documented | `VideoCodec.h264`, `VideoCodecInfo` | Web controlled HLS/MP4 evidence bounded; native/provider `NOT_VERIFIED` |
| H.265/HEVC | Android platform table documents HEVC in MPEG-4/Matroska; backend candidate | `VideoCodec.h265`, `VideoCodecInfo` | `NOT_VERIFIED` |
| MPEG-2 Video | Platform/backend candidate | `VideoCodec.mpeg2`, `VideoCodecInfo` | `NOT_VERIFIED`; direct TS application decode absent |
| MPEG-4 Part 2 | Android table documents MPEG-4 SP; backend candidate | `VideoCodec.mpeg4`, `VideoCodecInfo` | `NOT_VERIFIED` |
| VP8 | Android table documents VP8 in WebM | `VideoCodec.vp8`, `VideoCodecInfo` | `NOT_VERIFIED` |
| VP9 | Android table documents VP9 in WebM/Matroska/MPEG-4 | `VideoCodec.vp9`, `VideoCodecInfo` | `NOT_VERIFIED` |
| AV1 | Android table documents AV1 on version-dependent devices | `VideoCodec.av1`, `VideoCodecInfo` | `NOT_VERIFIED` |

## Audio codec matrix

| Codec | Official/documented boundary | Application representation | Runtime status |
|---|---|---|---|
| AAC / AAC LC | Android table documents AAC LC in MPEG-4, ADTS, and MPEG-TS with constraints | `AudioCodec.aac`, `AudioCodecInfo` | Web controlled HLS/MP4 tuple has bounded codec evidence; actual target audio initialization `NOT_VERIFIED` |
| HE-AAC | Android table documents version-dependent HE-AAC | `AudioCodec.heaac`, `AudioCodecInfo` | `NOT_VERIFIED` |
| MP3 | Android table documents MP3 in MP3/MPEG-4/Matroska on documented versions | `AudioCodec.mp3`, `AudioCodecInfo` | `NOT_VERIFIED` |
| AC-3 | media backend/platform candidate | `AudioCodec.ac3`, `AudioCodecInfo` | `NOT_VERIFIED` |
| E-AC-3 | media backend/platform candidate | `AudioCodec.eac3`, `AudioCodecInfo` | `NOT_VERIFIED` |
| MP2 | media backend/platform candidate; fixture transport metadata exists | `AudioCodec.mp2`, `AudioCodecInfo` | `NOT_VERIFIED` |
| Opus | Android table documents version-dependent Opus containers | `AudioCodec.opus`, `AudioCodecInfo` | `NOT_VERIFIED` |
| Vorbis | Android table documents Vorbis in Ogg/Matroska/WebM | `AudioCodec.vorbis`, `AudioCodecInfo` | `NOT_VERIFIED` |
| PCM | Android table documents PCM/WAVE | `AudioCodec.pcm`, `AudioCodecInfo` | `NOT_VERIFIED` |

## Subtitle matrix

| Subtitle type | API/application path | Runtime status |
|---|---|---|
| Embedded subtitle tracks | media_kit track inventory and selection adapter | `NOT_VERIFIED` until actual rendered subtitle evidence |
| SRT | `Subtitle.uri` path can be mapped to media_kit external subtitle selection | `NOT_VERIFIED` |
| ASS/SSA | Backend candidate | `NOT_VERIFIED` |
| WebVTT | Backend/Web candidate | `NOT_VERIFIED` |
| External subtitle URL | Existing boundary can request a typed subtitle | `NOT_VERIFIED`; credential-bearing URLs remain prohibited |

## Runtime-observation requirements

A successful `Player.open()` call, a `Tracks` object, a `videoParams` event, an HTTP 200, an FFprobe result, or a non-empty screenshot API result is not by itself sufficient for every claim. The Wave 4 runtime record must include the exact provider/media protocol, container, codec/profile/level, resolution/FPS, decoded frame count, audio track and initialization, subtitle rendering if applicable, buffering/recovery, and disposal. The current local environment now has a staged Linux native toolchain and one Linux device, producing bounded MP4, MPEG-TS, and HLS video evidence. Android SDK/device, iOS/macOS/Windows targets, usable audio output, subtitles, hardware acceleration, provider credentials, and release-signing evidence remain explicitly not verified or externally blocked.

## Engine decision

The smallest legitimate engine remains the existing mature media_kit/libmpv native candidate plus the preserved Web HLS engine. FFmpeg/libav is **not** added in this phase because the current evidence does not prove a media_kit/libmpv gap on a runnable target. A future dependency decision requires the exact failing stage and the complete license, ABI, provenance, binary-size, reproducibility, and runtime plan.

## References

[1]: https://pub.dev/packages/media_kit "Official media_kit package documentation"
[2]: https://pub.dev/documentation/media_kit/latest/media_kit/Player-class.html "Official media_kit Player API"
[3]: https://developer.android.com/media/platform/supported-formats "Android official supported media formats"
[4]: https://ffmpeg.org/ffmpeg.html "FFmpeg official documentation"
[5]: https://ffmpeg.org/legal.html "FFmpeg official legal and licensing guidance"
[6]: https://docs.flutter.dev/platform-integration/linux/setup "Flutter official Linux desktop setup"
