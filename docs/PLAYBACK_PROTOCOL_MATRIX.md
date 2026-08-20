

## Wave 4 native fixture addendum

The available Linux desktop now provides bounded native video evidence through the existing media_kit/libmpv backend and rendered media_kit_video surface. These rows are synthetic local fixtures and do not establish provider or universal platform support.

| Provider/media path | Platform | Backend | Fixture | Codec/container | Result | Decoded frame | Audio | Limitation |
|---|---|---|---|---|---|---:|---|---|
| Local progressive media | Linux | media_kit/libmpv | synthetic H.264/AAC MP4 | H.264/AAC in MP4 | PASS for open/play/control/disposal | 33 at 320×180 | NOT_VERIFIED; no audio device | Synthetic fixture only |
| Direct media transport | Linux | media_kit/libmpv | synthetic H.264/AAC MPEG-TS | H.264/AAC in MPEG-TS | PASS for open/play/control/disposal | 39 at 320×180 | NOT_VERIFIED; no audio device | Synthetic fixture only; direct TS remains distinct from HLS |
| Local HTTP HLS | Linux | media_kit/libmpv | controlled local HLS VOD | H.264/AAC with MPEG-TS segments | PASS for manifest/segment/open/play/control/disposal | 44 at 320×180 | NOT_VERIFIED; no audio device | Local static fixture server only |
| Controlled Web HLS | Web | hls.js 1.7.0/MSE | existing bounded fixture | H.264/AAC | PASS within prior evidence | 19 at 320×180 | Prior Web evidence boundary | No universal/provider HLS claim |
| IPTV-org public lists | External HTTP | no application backend claim | bounded nine-list validation | playlist/manifest metadata only | Transport/list validation only | None claimed | None claimed | Availability/geo/provider outcomes vary; no credentials used |

The raw native observations are stored under `docs/evidence/runtime/`, with interpretation in `docs/evidence/wave4-native-runtime.md`. No Web MPEG-TS, RTSP, RTMP, RTP/UDP, or SRT backend was introduced; these remain explicit unsupported or target-dependent outcomes.
