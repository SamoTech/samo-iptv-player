# Wave 3 — Full IPTV Media Player Evidence

**Project:** SamoTech IPTV Player  
**Specification:** `/home/ubuntu/upload/pasted_content.txt`, read in full  
**Wave 2 baseline:** `98302571724fa636074c3848dcbb4c08eafc26dd`

**Wave 3 implementation commit:** `4426f9cb39b1bf8ace524333a71af542af56ca4b`

**Final hosted gate:** all required workflows and dependent artifact/Vercel validations succeeded

**Status:** **Wave 3 feasibility slice is locally and hosted-build verified; full real-media acceptance remains open because native target runtime and authorized provider evidence are unavailable.**

## Scope and acceptance boundary

The Wave 3 specification requires the complete chain `SERVER → DATA → CATALOGUE → STREAM → MEDIA ENGINE → DEMUX → CODEC → DECODE → VIDEO/AUDIO → PLAYBACK`. This checkpoint extends the existing Wave 2 architecture rather than replacing it. The implementation adds typed server/account/expiration data, separate provider and media capability models, codec metadata schemas, an explicit platform/protocol/container/codec/backend evidence registry, application-state propagation, and a provider dashboard card.

The checkpoint does **not** claim that compilation, manifest parsing, backend opening, transport bytes, or track metadata constitute decoded playback. The existing controlled Web HLS result remains the only bounded Web HLS runtime result: 19 decoded frames at 320×180 through the preserved hls.js/MSE path. Native HLS, direct MPEG-TS decode, target audio initialization, subtitles, device runtime, performance, signing, and release remain separately classified.

## Implementation completed in this checkpoint

| Area | Implementation | Verification |
|---|---|---|
| Typed account state | Added `AccountStatus`, `SubscriptionStatus`, `ExpirationInfo`, typed remaining days/hours, trial flag, creation timestamp, connection counts, and explicit unknown/not-available state | `test/wave3_capability_registry_test.dart`, enriched `test/xtream_test.dart` |
| Xtream server information | Added optional server URL, hostname, port, HTTPS availability, timezone, server timestamp, version, message, status, connection counts, and capability labels | Synthetic Xtream authentication fixture and assertions |
| Provider application boundary | Added optional `ProviderInformationSource`, `ProviderApplicationSnapshot`, and Riverpod state fields for server/account/capability data | `test/provider_application_test.dart` snapshot assertions |
| Provider capability model | Extended provider flags with server information, account information, expiration, multiple connections, archive, and radio; added typed getters to existing `ProviderCapabilities` | Analyzer and deterministic tests |
| Media capability registry | Added five-way `documented`, `verified`, `notVerified`, `unsupported`, and `blockedExternal` classification by platform, provider type, protocol, container, codec, backend, and security classification | `test/wave3_capability_registry_test.dart` |
| Codec metadata | Added typed video/audio codec metadata for profile, level, bit depth, pixel format, decoder mode, language, channels, sample rate, bitrate, and supported status | Deterministic codec metadata test |
| Backend integration | `PlaybackBackendSelection` now carries the media capability result alongside the existing backend decision; existing status behavior remains intact | Existing protocol-aware tests plus Wave 3 registry tests |
| Provider dashboard | Added a protocol-agnostic dashboard card showing real server/account/expiration/capability data and `NOT_AVAILABLE` when the adapter has not supplied a field | Analyzer, full Flutter test suite; UI remains data-driven |
| Web HLS preservation | No changes made to `WebHlsPlaybackEngine`; hls.js/MSE controlled runtime evidence remains intact | Historical runtime artifact and current untouched backend source |

## Server, account, and expiration status

| Requirement | Current status | Truthful interpretation |
|---|---|---|
| Provider registration and HTTP(S) connection boundary | VERIFIED at deterministic contract level | Existing Wave 1 connection manager, safe transport, and provider adapters enforce HTTP(S) and credential redaction. |
| Xtream server information | VERIFIED at synthetic response-mapping level | Typed fields are parsed only when present. Missing values remain `null` and render as `NOT_AVAILABLE`. Authorized remote server validation is pending. |
| Xtream account information | VERIFIED at synthetic response-mapping level | Raw provider status is retained and mapped to typed `AccountStatus`. No fabricated status is generated. |
| Expiration timestamp/timezone | VERIFIED at synthetic response-mapping level | Expiration is normalized to UTC for calculations and retains provider timezone text when supplied. Unavailable expiration maps to `SubscriptionStatus.unknown`. |
| Expiration warning/expired behavior | CONTRACT VERIFIED | Active, expiring-soon, expired, and unknown states are deterministic; provider lifecycle policy and authorized remote behavior remain unverified. |
| Allowed/current/max connections | VERIFIED when provider fields are present | Counts remain nullable when absent; no inferred limits are shown. |
| Server/account dashboard | IMPLEMENTED | UI consumes only application state and contains no provider or media protocol detection logic. |

## Catalogue and provider feature status

| Feature | Application/contract status | Runtime/provider status |
|---|---|---|
| Live TV | Catalogue, normalization, provider resolution, session launch, generation-safe zap contracts verified | Authorized provider decoded playback pending |
| VOD | Xtream catalogue, VOD info/simple data table, resolution and history contracts verified | Authorized VOD runtime pending |
| Series/seasons/episodes | Xtream translation and episode resolution contracts verified | Authorized episode runtime pending |
| EPG | XMLTV, Xtream, and M3U `tvg-url` application/service contracts verified | Provider-backed Live/EPG runtime pending |
| Catch-up/timeshift | Capability-gated contracts preserve `SUPPORTED`, `NOT_SUPPORTED`, and `NOT_VERIFIED`; fake archive URLs prohibited | Authorized archive playback pending |
| Persistence/history | Provider configuration, credentials/session boundaries, provider-scoped catalogue and VOD/series history contracts exist | Browser/native persistence and remote provider reload evidence remain incomplete |

## Media engine architecture

The current architecture remains:

```text
ProviderAdapter
  → ResolvedStream
  → CapabilityResolver
  → MediaCapabilityRegistry
  → BackendSelector
  → PlaybackSession
  → PlaybackBackend
  → Demux/codec/decoder owned by selected mature backend
  → Video/audio/subtitle surface
```

The native path uses media_kit/libmpv through the existing adapter. The Web HLS path uses vendored hls.js 1.7.0 and MSE. The project does not bundle proprietary codec binaries, add an FFmpeg dependency, convert MPEG-TS to HLS, or route media through a proxy. Official media_kit documentation confirms that the Player API exposes reactive state streams, media opening, track selection, screenshot, and disposal; those APIs are used as observations, not as automatic proof of every format or target runtime.[1] FFmpeg’s official documentation distinguishes demuxers, elementary-stream packets, decoders, and raw frames, while its legal guidance requires a separate license/compliance review for any redistribution.[2] [3]

## Codec matrix

The registry contains the codec inventory required by the specification. A listed codec is not automatically supported; runtime evidence is required for a `verified` result.

| Codec | Registry representation | Current evidence status |
|---|---|---|
| H.264/AVC | `VideoCodec.h264` and `VideoCodecInfo` | VERIFIED only for the controlled Web HLS tuple; native/provider tuples NOT_VERIFIED |
| H.265/HEVC | `VideoCodec.h265` | DOCUMENTED/NOT_VERIFIED; no target decoded-frame evidence |
| MPEG-2 Video | `VideoCodec.mpeg2` | DOCUMENTED/NOT_VERIFIED |
| MPEG-4 Part 2 | `VideoCodec.mpeg4` | DOCUMENTED/NOT_VERIFIED |
| VP8 | `VideoCodec.vp8` | DOCUMENTED/NOT_VERIFIED |
| VP9 | `VideoCodec.vp9` | DOCUMENTED/NOT_VERIFIED |
| AV1 | `VideoCodec.av1` | DOCUMENTED/NOT_VERIFIED |
| AAC | `AudioCodec.aac` | VERIFIED only for the controlled Web HLS tuple; actual target audio initialization remains NOT_VERIFIED |
| HE-AAC | `AudioCodec.heaac` | DOCUMENTED/NOT_VERIFIED |
| MP3 | `AudioCodec.mp3` | DOCUMENTED/NOT_VERIFIED |
| AC-3 | `AudioCodec.ac3` | DOCUMENTED/NOT_VERIFIED |
| E-AC-3 | `AudioCodec.eac3` | DOCUMENTED/NOT_VERIFIED |
| Opus | `AudioCodec.opus` | DOCUMENTED/NOT_VERIFIED |
| Vorbis | `AudioCodec.vorbis` | DOCUMENTED/NOT_VERIFIED |
| MP2 | `AudioCodec.mp2` | DOCUMENTED/NOT_VERIFIED; transport fixture metadata is not application decode evidence |
| PCM | `AudioCodec.pcm` | DOCUMENTED/NOT_VERIFIED |

`VideoCodecInfo` and `AudioCodecInfo` carry profile, level, bit depth, pixel format, decoder mode, language, channels, sample rate, bitrate, and supported status. `supported` is data supplied by a verified capability decision; it is not inferred from the enum value.

## Container and transport matrix

| Media classification | Web | Native targets | Current status |
|---|---|---|---|
| HTTP/HTTPS progressive MP4 | Browser-native candidate | media_kit candidate | Controlled Web MP4 evidence exists; other targets NOT_VERIFIED |
| HLS with MPEG-TS segments | Preserved hls.js/MSE path | media_kit candidate | Controlled Web HLS decoded frames VERIFIED; provider/native HLS NOT_VERIFIED |
| HLS with fMP4 segments | hls.js/MSE path | media_kit candidate | DOCUMENTED/NOT_VERIFIED outside the controlled fixture |
| Direct HTTP/HTTPS MPEG-TS | No selected Web backend | media_kit candidate | Transport/ffprobe fixture evidence only; decoded playback BLOCKED_EXTERNAL |
| Matroska/WebM/FLV | No universal claim | media_kit candidate | DOCUMENTED/NOT_VERIFIED by target |
| RTSP/RTMP/RTP/UDP/SRT | Explicitly unavailable without a browser backend | Native candidate only where target/backend evidence exists | Web UNSUPPORTED; native NOT_VERIFIED |
| M3U/M3U8 | Provider/container playlist input, not a media codec | Same | Must be classified per resolved entry; M3U is never equated with HLS |

## Runtime and platform matrix

| Platform | Build | Launch/connect | HLS decoded frame | MPEG-TS decoded frame | Audio | Subtitles | Device/release |
|---|---|---|---|---|---|---|---|
| Web | VERIFIED; release build and Vercel health green | Shell and controlled Web paths verified; authorized provider persistence pending | VERIFIED only for controlled hls.js/MSE fixture: 19 frames at 320×180 | UNSUPPORTED/NOT_VERIFIED; no Web MPEG-TS backend | NOT_VERIFIED | NOT_VERIFIED | Development/test deployment; no release claim |
| Android | Hosted artifact previously verified | BLOCKED_EXTERNAL; no authorized target runtime in sandbox | NOT_VERIFIED | NOT_VERIFIED | NOT_VERIFIED | NOT_VERIFIED | Signing/release pending |
| iOS | Hosted artifact previously verified | BLOCKED_EXTERNAL; macOS/device prerequisite | NOT_VERIFIED | NOT_VERIFIED | NOT_VERIFIED | NOT_VERIFIED | Signing/release pending |
| Windows | Hosted artifact previously verified | BLOCKED_EXTERNAL; no target runner/device | NOT_VERIFIED | NOT_VERIFIED | NOT_VERIFIED | NOT_VERIFIED | Signing/release pending |
| macOS | Hosted artifact previously verified | BLOCKED_EXTERNAL; macOS runner/device prerequisite | NOT_VERIFIED | NOT_VERIFIED | NOT_VERIFIED | NOT_VERIFIED | Signing/release pending |
| Linux | Hosted artifact previously verified; local native toolchain incomplete | BLOCKED_EXTERNAL; native launch not executed | NOT_VERIFIED | Transport/ffprobe only; decode NOT_VERIFIED | NOT_VERIFIED | NOT_VERIFIED | Release not verified |

Flutter’s official video-player guidance itself distinguishes platform/plugin boundaries, including network-hosted iOS device testing and the absence of Linux/Windows support for that plugin.[4] This reinforces the project rule that build, runtime, device, and release statuses remain separate.

## Performance and diagnostics

The existing diagnostics contract records provider, server, account status, expiration, content type, stream classification, protocol, container, codecs, dimensions, tracks, buffer, backend, platform, decoder, decoded frames, first-frame state, recovery count, and last sanitized error where available. Wave 3 does not add synthetic timing or CPU/memory/GPU claims. Time-to-first-frame, startup, rebuffer count, CPU, memory, GPU, network throughput, zap, decoder initialization, and audio initialization require valid target runtime frames and remain BLOCKED_EXTERNAL or NOT_VERIFIED.

## Security status

The existing boundaries remain active. Passwords, tokens, cookies, authorization headers, and credential-bearing URLs are not shown in diagnostics. Provider and stream URLs are validated; `ResolvedStream` rejects credential-bearing URI user information; redirects/headers/provider identity remain controlled by the existing transport boundary. No IPTV proxy, open CORS relay, SSRF endpoint, credential-forwarding service, MPEG-TS conversion relay, random native binary, or unauthorized IPTV credential was introduced.

## Tests and verification

The Wave 3 slice passed the following checks in the current working tree:

| Verification | Result |
|---|---|
| Dart formatting | PASS |
| Flutter analyzer | PASS; no issues |
| Full Flutter tests | PASS; **127 tests** |
| Wave 3 capability/expiration/codec tests | PASS |
| Xtream/provider application snapshot tests | PASS |
| Web release build | PASS |
| Workflow syntax/structure validation | PASS; five workflows |
| JSON validation | PASS |
| Artifact validation | PASS after packaging the actual `build/web` output as `build/samo-iptv-player-web.zip`; SHA256 manifest generated |
| Placeholder and diff checks | PASS; `docs/FINAL_AUDIT_REPORT.md` remains protected |

## Blockers and next required milestone

The minimum real-media acceptance in the specification still requires at least one target to demonstrate server connection, account data, expiration data, catalogue, real stream, media engine, demux, codec, decoded video frame, audio initialization, playback controls, and disposal. The controlled Web HLS fixture supplies bounded decoded-frame evidence, but it does not supply authorized provider/account evidence or target audio initialization.

The next milestone is **Wave 3 Runtime Closure**: run authorized or synthetic controlled fixtures on target runners; record independent Web, Android, iOS, Windows, macOS, and Linux build/runtime/device/release matrices; capture HLS, MPEG-TS, MP4, audio, subtitle, disposal, and performance evidence; and complete licensing/build review before adding any native media dependency. The historical `docs/FINAL_AUDIT_REPORT.md` must remain unmodified until the entire migration is accepted.

## References

[1]: https://github.com/media-kit/media-kit "Official media_kit repository"
[2]: https://ffmpeg.org/ffmpeg.html "Official FFmpeg documentation"
[3]: https://ffmpeg.org/legal.html "Official FFmpeg license and legal considerations"
[4]: https://docs.flutter.dev/cookbook/plugins/play-video "Flutter official video playback recipe"
[5]: https://github.com/video-dev/hls.js/blob/master/docs/API.md "Official hls.js API documentation"

## Final hosted verification — commit `4426f9cb39b1bf8ace524333a71af542af56ca4b`

| Workflow/check | Run ID | Result |
|---|---:|---|
| Flutter CI | `32330681657` | SUCCESS |
| Security | `32330681596` | SUCCESS |
| Flutter Build Matrix | `32330681610` | SUCCESS |
| Hosted artifact validation | child job of `32330681610` | SUCCESS |
| Vercel Flutter Web validation and health | `32330681629` | SUCCESS |
| Vercel callback validation | `32330870778` | SUCCESS |

All runs for the final implementation checkpoint were terminal and successful. No intermediate commit was used as a hosted-wait checkpoint.
