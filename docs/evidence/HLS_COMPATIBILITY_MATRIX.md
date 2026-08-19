# HLS Compatibility Matrix

## Scope and interpretation

This matrix separates **manifest/parser behavior**, **HTTP request behavior**, **backend opening**, and **decoded-frame playback**. A parsed playlist, an HTTP 200 response, a player route, or a buffering state is not a decoded-frame success. The iptv-org lists remain external opt-in test samples only; their 403 and geo-blocked responses are not evidence that SamoTech’s HLS implementation is broken.

The HLS protocol distinguishes a master playlist, which points to variant media playlists, from a media playlist, which lists media segments.[1] The application’s `HlsParser` is tested against deterministic in-memory fixtures; no credentials or unauthorized IPTV service is used by those tests.

## Fixture matrix

| Fixture / capability | Manifest | HTTP | CORS | Codec | Segments | Decoded frame | Result | Evidence | Known limitation |
|---|---|---|---|---|---|---|---|---|---|
| Deterministic master playlist | PASS | NOT TESTED | NOT TESTED | Metadata parsed (`CODECS`) | Variant URIs parsed | NOT TESTED | PASS — parser | `test/hls_test.dart` | Does not prove backend playback |
| Deterministic media playlist | PASS | NOT TESTED | NOT TESTED | Not decoded | Segment URIs parsed | NOT TESTED | PASS — parser | `test/hls_test.dart` | Does not download segments |
| Relative segment URLs | PASS | NOT TESTED | NOT TESTED | Not decoded | Relative URLs resolved against base URI | NOT TESTED | PASS — parser | `test/hls_test.dart` | No server request |
| Absolute segment URLs | PASS | NOT TESTED | NOT TESTED | Not decoded | Absolute URLs retained | NOT TESTED | PASS — parser | `test/hls_test.dart` | No server request |
| Multiple variants/resolutions/bitrate metadata | PASS | NOT TESTED | NOT TESTED | Metadata retained | Variant media URLs parsed | NOT TESTED | PASS — parser | `test/hls_test.dart` | Selection policy is not yet a playback acceptance result |
| Query-parameter URI | PASS — parser preserves query shape | NOT TESTED | NOT TESTED | Not decoded | URI parser preserves query shape | NOT TESTED | PASS — parser boundary | `test/hls_test.dart` and domain URL tests | Signed/authenticated URL behavior is not tested |
| Redirect/error response behavior | NOT TESTED at runtime | PASS — deterministic 3xx/5xx responses classify as provider network failures | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | PASS — transport error boundary only | `test/network_transports_test.dart` | No authorized redirect-following or decoded HLS fixture |
| HTTPS manifest and segments | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | Controlled fixture is HTTP localhost only; HTTPS and public HLS remain open |
| HTTP fixture where permitted | PASS — local synthetic `fixture.m3u8` | PASS — HTTP 200, HLS MIME, segment bytes | PASS — controlled localhost CORS | PASS — ffprobe H.264/AAC metadata | PASS — three MPEG-TS segments fetched | NOT TESTED in Samo application | PARTIAL — fixture/transport only | `docs/evidence/hls-fixture-116f65a.md`, `docs/evidence/hls-transport-116f65a.md` | No Samo Web/native demux/decode/frame evidence |
| Required User-Agent/Referer/Origin headers | PASS — User-Agent/Referer metadata mapped | NOT TESTED for HLS runtime | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | PASS — safe header-map boundary only | `test/provider_and_m3u_test.dart`, `lib/application/provider_architecture.dart` | Playback/header policy still needs an authorized fixture; Origin is not forwarded by default |
| HLS content-type handling | PASS — manifest/TS/fMP4/unknown MIME classification | PASS — loader accepts bounded body and preserves content | NOT TESTED | Metadata only | NOT TESTED | NOT TESTED | PASS — deterministic classification/transport boundary | `test/hls_diagnostics_test.dart`, `test/network_transports_test.dart` | No runtime decode; content type alone is not acceptance |
| Common AVC/AAC fixture | PASS — local synthetic HLS media playlist | PASS — local fixture transport | PASS — controlled localhost CORS | PASS — H.264/AAC ffprobe | PASS — three MPEG-TS segments | NOT TESTED in Samo application | PARTIAL — fixture/transport only | `docs/evidence/hls-fixture-116f65a.md`, `docs/evidence/hls-transport-116f65a.md` | Application decoded frame and native runtime remain unverified |
| HEVC/alternate codec fixture | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | Native/Web HLS decode not verified | Browser/platform support varies |
| Subtitles/audio renditions | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | No authorized controlled fixture completed | Requires fixture with declared renditions |
| iptv-org public-category HLS sample | REACHED PLAYBACK ROUTE | Some 200, some 403 | Endpoint-dependent | NOT TESTED | Buffering/no decoded frame at one browser checkpoint | FAIL — no decoded frame in sampled checkpoint | BLOCKED — external provider/geo or unresolved backend path | `docs/evidence/task43-browser-findings.md`, `docs/evidence/iptv-org-public-validation.json` | Must not be generalized; 403/geo is provider-side evidence |
| Same-origin controlled MP4 baseline | N/A | PASS | N/A | PASS | PASS | PASS | PASS — Web MP4 baseline | `docs/evidence/task43-browser-findings.md` | MP4 success does not prove HLS |

## Safe diagnostic stages

When an authorized HLS runtime fixture is added, evidence must identify the last successful stage: provider resolution, HTTP request, manifest response, manifest parsing, variant selection, segment request, demux, decode, video frame, audio frame, and playback state. Diagnostics must omit passwords, tokens, cookies, authorization headers, signed URLs, and raw private provider URLs.

## References

[1]: https://datatracker.ietf.org/doc/html/rfc8216 "RFC 8216 — HTTP Live Streaming"
[2]: https://developer.apple.com/streaming/examples/ "Apple HLS developer examples"
