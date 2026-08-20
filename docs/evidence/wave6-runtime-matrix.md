# Wave 6 Runtime Matrix

This matrix records Wave 6 evidence without promoting Wave 5 synthetic results to real-target acceptance. Build, runtime, device, and release statuses remain independent. Result values use only `RUNTIME_VERIFIED`, `NOT_VERIFIED`, `UNSUPPORTED`, or `BLOCKED_EXTERNAL`.

| Platform | Provider | Protocol | Container | Video codec | Audio codec | Backend | Decoded video | Audio output | Subtitles | Buffering | Recovery | Controls | Dispose | Result |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Linux | Synthetic Xtream | MPEG-TS | MPEG-TS | H.264, 320×180, 40 frames | AAC parameters and initialization event; no physical output | media_kit/libmpv | Yes — Wave 5 baseline | `BLOCKED_EXTERNAL` | `NOT_VERIFIED` | Events only: `ended → started → ended` | `NOT_VERIFIED` | Pause/seek/resume/stop | Yes | `RUNTIME_VERIFIED` — regression baseline only |
| Linux | Synthetic local fixture | MP4 | MP4 | H.264 | AAC | media_kit/libmpv | Yes — Wave 4 baseline | `BLOCKED_EXTERNAL` | `NOT_VERIFIED` | Bounded Wave 4 observation | `NOT_VERIFIED` | Bounded Wave 4 controls | Yes | `RUNTIME_VERIFIED` — regression baseline only |
| Linux | Synthetic local fixture | HLS | HLS | H.264 | AAC | media_kit/libmpv | Yes — Wave 4 baseline | `BLOCKED_EXTERNAL` | `NOT_VERIFIED` | Bounded Wave 4 observation | `NOT_VERIFIED` | Bounded Wave 4 controls | Yes | `RUNTIME_VERIFIED` — regression baseline only |
| Web | Controlled fixture | HLS | HLS | H.264 | AAC | WebHlsPlaybackEngine/hls.js | Yes — 19 frames prior evidence | Not native/Android evidence | `NOT_VERIFIED` | Prior Web evidence | Not Wave 6 native recovery evidence | Prior bounded controls | Prior bounded disposal | `RUNTIME_VERIFIED` — separate Web baseline |
| Android | Authorized/sanctioned target required | HLS | HLS | H.264 | AAC | media_kit/libmpv | Not available | Not available | Not available | Not available | Not available | Not available | Not available | `BLOCKED_EXTERNAL` |
| Android | Authorized/sanctioned target required | MPEG-TS | MPEG-TS | H.264 | AAC | media_kit/libmpv | Not available | Not available | Not available | Not available | Not available | Not available | Not available | `BLOCKED_EXTERNAL` |
| Android | Authorized/sanctioned target required | MP4 | MP4 | H.264 | AAC | media_kit/libmpv | Not available | Not available | Not available | Not available | Not available | Not available | Not available | `BLOCKED_EXTERNAL` |
| Linux audio-capable target | Authorized/sanctioned target required | HLS/MPEG-TS | Target-dependent | H.264 | AAC | media_kit/libmpv | Not available | Not available | Not available | Not available | Not available | Not available | Not available | `BLOCKED_EXTERNAL` |
| Windows | Authorized/sanctioned target required | HLS/MPEG-TS | Target-dependent | Not tested | Not tested | Native target unavailable | Not available | Not available | Not available | Not available | Not available | Not available | Not available | `BLOCKED_EXTERNAL` |
| macOS | Authorized/sanctioned target required | HLS/MPEG-TS | Target-dependent | Not tested | Not tested | Native target unavailable | Not available | Not available | Not available | Not available | Not available | Not available | Not available | `BLOCKED_EXTERNAL` |
| iOS | Authorized/sanctioned target required | HLS/MPEG-TS | Target-dependent | Not tested | Not tested | Native target unavailable | Not available | Not available | Not available | Not available | Not available | Not available | Not available | `BLOCKED_EXTERNAL` |
| Any | Authorized/sanctioned target required | RTSP/RTMP/RTP/UDP/SRT | Target-dependent | Not tested | Not tested | Web explicitly unavailable; native target not verified | Not available | Not available | Not available | Not available | Not available | Not available | Not available | `UNSUPPORTED` or `BLOCKED_EXTERNAL` by target/backend |

## Wave 6 interpretation

The first three rows are preserved prior-runtime baselines, not Wave 6 real-target acceptance. Wave 6 remains open until a legitimate target demonstrates a real or authorized server/account/expiration/catalogue/EPG/stream chain through demux, codec, decoded video, physical or observable audio, controls, buffering, recovery, and disposal, with at least one real UI path through Live TV, VOD, or Series.
