# HLS Final Findings

## Current conclusion

**HLS is not solved.** The current backend remains media_kit behind `PlaybackEngine`/`PlaybackController`; no second HLS backend has been introduced. The controlled same-origin Web MP4 fixture produced a decoded frame, while the sampled iptv-org HLS route either remained buffering at the observed browser checkpoint or returned external 403/geo-blocked responses. Those outcomes do not prove a SamoTech HLS implementation defect and do not prove universal HLS support.

## Answers to the required questions

| Question | Evidence-backed answer |
|---|---|
| Does the current backend support HLS? | The project contains an HLS manifest parser and a media_kit playback adapter, but end-to-end HLS decoded-frame support is **not verified**. Web MP4 playback is verified separately. |
| Which HLS variants are supported? | Parser fixtures support master playlists, media playlists, relative and absolute URIs, multiple variants, resolution, bandwidth, codec metadata, media sequence, target duration, and end-list state. Backend variant playback is not verified. |
| Which codecs are supported? | Codec strings are parsed as metadata. No target-specific HLS codec decoded-frame matrix has passed; codec support remains NOT TESTED. |
| Does Web support the required HLS path? | Not established. The Web player route opens, but the sampled external HLS path remained buffering without a decoded frame. CORS, segment, codec, and backend causes remain unresolved for a controlled HLS fixture. |
| Which native platforms support it? | Android, iOS, Windows, macOS, and Linux native HLS are NOT VERIFIED. Hosted builds are not runtime or device evidence. |
| Are HTTP headers required? | Some providers may require User-Agent, Referer, Origin, cookies, authorization, or signed URLs. No arbitrary header forwarding is enabled; an authorized header fixture is still required to identify necessity safely. |
| Are CORS restrictions involved? | They are a live hypothesis for Web HLS and are represented in the diagnostic taxonomy, but no controlled positive/negative CORS fixture has isolated the cause. |
| Are any failures provider-side? | Yes, sampled endpoints returned 403/geo-blocked responses. Those are classified as external/provider or geo-blocked observations, not application-global HLS failures. |
| Is a fallback backend required? | Not established. A fallback must be introduced only after an authorized fixture demonstrates a specific primary-backend gap and the fallback passes the corresponding acceptance path. |
| What implementation changes are required? | Complete the controlled HLS fixture, stage-by-stage HTTP/manifest/segment/demux/decode diagnostics, Web CORS/header/codec tests, native runtime tests, and final backend decision. |
| What remains blocked? | Public Vercel HTTP/static deployment and browser shell are verified; Drift reload persistence is blocked by the browser input/authorized-provider boundary, while application HLS decoded-frame evidence, public HLS root-cause isolation, and native device environments remain unavailable in the current boundary. |

## Root-cause investigation status

The specification’s possible causes are separated rather than collapsed into “unsupported”: manifest classification/parsing, variant selection, relative/absolute segment resolution, HTTP response headers, User-Agent/Referer/Origin, redirects, CORS, HTTPS/TLS, MIME/content type, browser MSE/native HLS, audio/video codecs, segment requests, authentication/session headers, signed URLs/cookies, geo-blocking, provider availability, and media_kit Web/native backend limitations. The current code and evidence close only a subset: M3U/M3U8 discovery, parser metadata, URI resolution, content-type classification, deterministic 3xx/5xx transport failures, User-Agent/Referer metadata mapping, and a locally generated H.264/AAC HLS fixture’s playlist/segment transport pass; external HTTP status behavior is observed; Web MP4 decode passes; application end-to-end HLS decode and native runtime remain open.

## Safe diagnostics

`lib/application/hls_diagnostics.dart` provides categories for manifest, network, CORS, authentication, geo-blocking, codec, segment, redirect, backend, provider availability, and unknown failures, plus deterministic manifest/TS/fMP4/unknown content-type classification. The safe map records category, operation, sanitized message, timestamp, platform, commit, and app version. It does not log passwords, tokens, cookies, authorization headers, signed URLs, or private provider URLs.

## Acceptance boundary

A fixture can be marked **PASS** only when the provider resolution, manifest response, manifest parsing, variant selection, segment loading, demux/decode, and decoded video frame are all evidenced. The current results are therefore:

- **Web MP4:** PASS / WEB PLAYBACK VERIFIED.
- **Deterministic HLS discovery/parser/diagnostics:** PASS for M3U/M3U8 discovery, master/media metadata, URI resolution, content type, redirect/error classification, and explicit User-Agent/Referer metadata mapping; this is not playback acceptance.
- **iptv-org sampled HLS:** BLOCKED/UNRESOLVED external endpoint behavior; not global HLS failure evidence.
- **Web HLS end-to-end:** NOT VERIFIED.
- **Native HLS:** NOT VERIFIED.
- **Universal HLS compatibility:** NOT ESTABLISHED.

## References

[1]: https://datatracker.ietf.org/doc/html/rfc8216 "RFC 8216 — HTTP Live Streaming"
[2]: https://developer.apple.com/streaming/examples/ "Apple HLS developer examples"
[3]: https://pub.dev/packages/media_kit "media_kit documentation"
[4]: https://api.flutter.dev/flutter/foundation/kIsWeb-constant.html "Flutter kIsWeb API"


## Controlled fixture update — 2026-08-19

A locally generated, bounded synthetic HLS fixture now exists under `scripts/generate_hls_fixture.sh`. FFmpeg generated a six-second H.264/AAC VOD playlist with three two-second MPEG-TS segments; `ffprobe` verified the video/audio streams. `scripts/serve_hls_fixture.py` served the playlist as `application/vnd.apple.mpegurl` and segments as `video/mp2t`, with controlled CORS. HTTP fetch, manifest references, and non-empty segment bytes passed; see `docs/evidence/hls-fixture-116f65a.md` and `docs/evidence/hls-transport-116f65a.md`.

This closes only the synthetic fixture and local transport stages. The Samo IPTV Player Web/native media backend was not supplied an authorized fixture through a verified provider-resolution path, and no decoded frame was observed from HLS. Therefore Web HLS remains **UNVERIFIED**, native HLS remains **UNVERIFIED**, and no universal HLS support or fallback claim is made. The public Vercel runtime’s verified Web MP4 decoded-frame result remains a separate baseline.
