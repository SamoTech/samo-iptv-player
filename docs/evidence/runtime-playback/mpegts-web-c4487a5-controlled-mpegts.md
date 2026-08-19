# Direct MPEG-TS application integration evidence

- Date: 2026-08-19
- Implementation checkpoint: `c4487a562c7d358b3067b6c1f783d9d74c8f8fe2`
- Platform under test: Web / Chromium
- Provider seam: Smart Import → M3U provider
- Playlist endpoint: `http://127.0.0.1:8091/synthetic-mpegts.m3u`
- Media endpoint: `http://127.0.0.1:8091/fixture.ts`
- Fixture: deterministic 6-second MPEG-TS, H.264 video 320×180, AAC audio 48 kHz
- Fixture bytes: 154,912
- Response MIME: `video/mp2t`
- Response CORS: local fixture server emits `Access-Control-Allow-Origin: *`
- ffprobe result: container `mpegts`; H.264 video 320×180; AAC audio; duration approximately 6.02 seconds

## Application integration observation

The rebuilt application was opened at `http://127.0.0.1:8080` with the persisted controlled HLS provider present. Settings → Smart Import accepted the local direct-MPEG-TS M3U URL. Source detection reported `M3U playlist` with provider identity `m3u:127.0.0.1:8091`; validation and add completed with the message that the M3U playlist was added and provider health was checked. The shell then reported two providers registered and the active provider identity `m3u:127.0.0.1:8091`.

This proves provider resolution/import integration for the direct MPEG-TS playlist. It does not yet prove Web playback, demux, decoder initialization, or a decoded frame. The Web HLS backend is intentionally HLS-specific; direct MPEG-TS is a separate media path.

## Official guidance used before diagnostic

The official [media_kit repository](https://github.com/media-kit/media-kit) and [media_kit package documentation](https://pub.dev/packages/media_kit) document broad cross-platform format support and native `Player` event streams, but package documentation is not target runtime evidence. MDN’s [HTML video element reference](https://developer.mozilla.org/en-US/docs/Web/HTML/Reference/Elements/video) documents browser media events and notes that browser support varies by format; the [Web video codec guide](https://developer.mozilla.org/en-US/docs/Web/Media/Guides/Formats/Video_codecs) lists common Web container/codec combinations and does not make direct MPEG-TS a generally supported HTML-video path.

## Runtime status

Status at this checkpoint: **application provider integration verified; Web direct MPEG-TS decoded-frame verification pending/not verified**. No credentials, credential forwarding, proxy, relay, or unauthorized service was used.

## Web PlayerScreen attempt

After returning to Live TV under provider `m3u:127.0.0.1:8091`, the catalogue displayed `Controlled MPEG-TS Fixture` with hint `Controlled MPEG-TS Fixture\nRuntime Closure`. Opening the row navigated to the actual PlayerScreen and displayed `m3u:127.0.0.1:8091_controlled-mpegts` with `State: buffering · frames: 0` and Play/Stop controls. No decoded frame or video dimensions were observed. This is **NOT_VERIFIED** for Web direct MPEG-TS and supports the bounded decision that the Web HLS backend does not constitute a direct MPEG-TS backend.

## Reload boundary

After rebuilding and reloading the Web bundle, the original persisted controlled HLS provider hydrated and displayed its HLS channel. The direct MPEG-TS provider added in the prior interactive session was not present after reload, so the current re-verification page shows only the persisted HLS provider. The direct MPEG-TS application integration and buffering observation above remain valid for the session in which the provider was added; provider persistence for this second local provider is not promoted as verified.

Post-fix reload re-opened Settings and Smart Import. The session reported two providers registered, although the active persisted provider remained the original HLS source; the direct MPEG-TS source is being re-added solely for post-fix UX verification.

The post-fix Smart Import repeat again detected `M3U playlist` and provider identity `m3u:127.0.0.1:8091`, confirming provider classification is independent of the later media-protocol/backend outcome.

The post-fix import correctly detected the direct provider as already registered and did not duplicate it. Returning to Live TV kept the original HLS provider active; the direct provider remains registered in the current session but requires Provider Manager selection for a post-fix channel-opening check.

Provider Manager showed both `m3u:127.0.0.1:8090` and `m3u:127.0.0.1:8091`. The second provider’s visible radio target resolved to Flutter semantic node `flt-semantic-node-60`, which was activated through the DOM-backed semantics element; active-provider state is checked next.

Provider Manager remained visually selected on `m3u:127.0.0.1:8090` after the attempted DOM-backed activation of the second row. The second row target exposed no standard `aria-checked` attribute and did not change active state under synthetic click dispatch. No post-fix direct-MPEG-TS PlayerScreen result is claimed from this incomplete selection attempt; the earlier pre-fix buffering observation and the resolver unit tests remain the evidence basis.
