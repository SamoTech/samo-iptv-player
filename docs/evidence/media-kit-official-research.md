# Official Playback Capability Research

## Scope

This note records the trusted documentation consulted before the protocol-aware capability matrix and resolver plan. It is evidence for architecture and classification only; a package’s documented platform list does not substitute for decoded-frame runtime evidence on a target.

## media_kit

The official `media_kit` repository and API documentation describe video/audio playback across Android, iOS, macOS, Windows, GNU/Linux, and Web, with broad format/codec support, hardware/GPU acceleration, HTTP headers, track selection, buffering/error/position streams, and lifecycle disposal [1] [2]. The API exposes a `Media` source and an optional `httpHeaders` map, but the documentation does not establish that every IPTV protocol or every platform/backend combination is verified for this application. The application therefore keeps media_kit as the first backend while routing through evidence-backed capability selection.

The documented event streams include playing, completed, position, duration, buffering, buffer, audio/video parameters, tracks, and error. These events are useful for connecting health stages, but a decoded-frame acceptance claim still requires observing a video frame or equivalent target-specific frame evidence.

## Browser boundary

MDN describes HTTP as broadly supported for browser media delivery and states that RTSP/RTP are not natively supported in most browsers [3]. MDN describes HLS as an HTTP-based adaptive format using an extended M3U8 playlist and notes that browser support varies, with JavaScript/MSE players such as hls.js as one route [3]. This supports explicit Web `UNSUPPORTED` or `NOT_VERIFIED` outcomes for native-only transports and prevents an arbitrary proxy or CORS relay from being introduced.

## Native format boundary

Android’s official supported-formats documentation lists HTTP/HTTPS progressive streaming, HTTP/HTTPS HLS, and RTSP/RTP/SDP network playback, while also qualifying codec/container and device-version limits [4]. This is platform documentation, not media_kit proof for this application; Android rows therefore remain separate from other native targets and require runtime evidence before being marked verified.

## Classification rules applied

| Evidence type | Permitted conclusion |
|---|---|
| Package documentation or API surface | Documented candidate/capability input; not decoded-frame acceptance |
| HTTP 200, manifest parse, segment fetch, or buffering | Transport/parser partial evidence only |
| Controlled Web MP4 decoded frame | Bounded Web HTTP progressive playback verification for that fixture/codec path |
| Controlled HLS fixture transport without app frame | `PARTIAL` / transport-only; no HLS playback success claim |
| Browser lacks native transport support | Web `UNSUPPORTED` for that protocol, with a user-facing platform-capability outcome |
| No target runner/device or no authorized media | `NOT_VERIFIED` or `BLOCKED_EXTERNAL`, never `VERIFIED` |

## References

[1]: https://github.com/media-kit/media-kit "Official media_kit repository and platform/capability documentation"
[2]: https://pub.dev/documentation/media_kit/latest/ "Official media_kit API documentation for Media, headers, events, tracks, and lifecycle"
[3]: https://developer.mozilla.org/en-US/docs/Web/Media/Guides/Audio_and_video_delivery/Live_streaming_web_audio_and_video "MDN live streaming and browser protocol guidance"
[4]: https://developer.android.com/media/platform/supported-formats "Android Developers supported media formats and network protocols"
