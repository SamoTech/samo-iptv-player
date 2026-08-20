# Playback Protocol Matrix

This matrix is the baseline for the protocol-aware playback phase. It distinguishes provider/control-plane protocols from media protocols and does not treat playlist parsing, HTTP 200, segment fetch, buffering, or package documentation as decoded playback. A row is `VERIFIED` only when the stated bounded path has decoded-frame evidence.

| Protocol | Provider Type | Platform | Backend | Transport | Container | Video Codec | Audio Codec | Headers | Authentication | Browser Support | Native Support | Decoded Frame | Result | Evidence | Known Limitation |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| M3U (container/list) | M3U | Web and native | None; provider/parser boundary | Playlist file | Extended M3U list | N/A | N/A | Entry metadata may carry User-Agent/Referer | Provider-specific | N/A | N/A | N/A | VERIFIED | `lib/infrastructure/m3u.dart`; parser and Smart Import tests | M3U is not a media protocol; each entry requires separate classification |
| HTTP progressive media | M3U | Web | webNative browser video | HTTP | Controlled MP4 | H.264 | AAC | None in controlled fixture | No | Browser path works for the controlled fixture | Native media_kit remains a separate candidate | YES — controlled Web MP4 | VERIFIED | Prior Web MP4 decoded-frame evidence in `docs/PLAYBACK_BACKEND_DECISION.md` and Task 43 evidence | Bounded synthetic MP4 only; not IPTV-provider or MPEG-TS evidence |
| HTTPS progressive media | M3U | Web | webNative browser video | HTTPS | Controlled MP4 | H.264 | AAC | None in controlled fixture | No | Browser path works for the controlled fixture | Native media_kit remains a separate candidate | YES — controlled Web MP4 | VERIFIED | Same controlled Web MP4 acceptance boundary as HTTP | Bounded synthetic MP4 only; provider CORS/auth and other codecs remain unverified |
| HLS / M3U8 | M3U | Web | WebHlsPlaybackEngine (hls.js 1.7.0 + MSE) | HTTP(S) manifest and segments | HLS with MPEG-TS segments | H.264 | AAC | Controlled fixture has no credential-bearing headers | No | Browser/MSE path verified for the controlled fixture | Native media_kit Web path is not sufficient for this fixture | YES — 19 decoded frames at 320×180 | VERIFIED | `docs/evidence/runtime-playback/hls-web-7c58c8f-controlled-hls-clean-2026-08-19.md`; manifest → variant → segments → demux → decoded frame observed in PlayerScreen | Bounded to the local controlled fixture; production IPTV HLS, provider authentication, and arbitrary codecs remain NOT_VERIFIED |
| HTTP MPEG-TS | M3U | Web | None selected | HTTP | MPEG-TS | H.264 | AAC | Controlled fixture has no credential-bearing headers | No | Direct browser MPEG-TS path not established | No direct Web backend selected; native media_kit candidate is separate | NO — PlayerScreen remained buffering before dispatch correction; corrected resolver selects no backend | NOT_VERIFIED | `docs/evidence/runtime-playback/mpegts-web-c4487a5-controlled-mpegts.md`; transport and Smart Import/provider integration passed, no Web decoded frame | Direct MPEG-TS must not be conflated with HLS MPEG-TS segments; native target still requires runner evidence |
| HLS / M3U8 | Xtream | Web | media_kit Web candidate | HTTP(S) manifest and segments | HLS | Not observed from current Xtream resolver | Not observed | Current Xtream resolver does not attach safe stream metadata | Control plane requires credentials; no authorized catalogue/media URL | Browser/provider dependent | Package candidate only | NO | NOT_VERIFIED | `XtreamAdapter.resolveStream` currently constructs a URL and returns plain `ResolvedPlayback`; no runtime frame evidence | Xtream provider protocol is separate from actual media protocol |
| HTTP MPEG-TS | Xtream | Web | media_kit Web candidate | HTTP(S) | MPEG-TS | Not observed | Not observed | Current resolver does not attach stream headers | Control plane requires credentials; no authorized media URL | Not established | Package candidate only | NO | NOT_VERIFIED | Current Xtream resolver defaults extension to `ts`; no decoded-frame evidence | URL construction is not proof that the backend consumes MPEG-TS |
| HLS / M3U8 | MAG/Stalker | Web | None selected | Provider must resolve URL first | HLS if portal returns HLS | Not observed | Not observed | Portal-specific; not verified | Session/MAC portal flow blocked | Browser capability not reached | Native candidate only after resolution | NO | BLOCKED_EXTERNAL | `EvidenceBoundedMagTransport` intentionally rejects production portal operations; no authorized portal fixture | MAG/Stalker is a provider/control-plane protocol, not HLS |
| MPEG-TS | MAG/Stalker | Native | None selected | Provider must resolve URL first | MPEG-TS if portal returns direct TS | Not observed | Not observed | Portal-specific; not verified | Session/MAC portal flow blocked | N/A | Candidate only after resolution | NO | BLOCKED_EXTERNAL | No authorized portal/session/media URL; production compatibility explicitly unverified | No media backend may be selected before actual stream resolution |
| HTTP progressive media | Xtream | Native | media_kit native candidate | HTTP | Provider-resolved media | Not observed | Not observed | Current resolver provides no safe metadata | Authorized control-plane/media unavailable | N/A | Candidate only; target runtime unverified | NO | BLOCKED_EXTERNAL | Public Phase 25 audit records authorized Xtream control-plane HTTP 403 before media URL | No real-provider claim is valid |
| RTSP | Direct or provider-resolved | Web | None | RTSP | Provider/backend dependent | Not observed | Not observed | Not applicable | Not verified | Not natively supported in most browsers | N/A | N/A | UNSUPPORTED | MDN browser streaming guidance; current Flutter validator rejects non-HTTP(S) | UI should report protocol unavailable on this platform, not generic playback failure |
| RTSP | Direct or provider-resolved | Android/iOS/Windows/macOS/Linux | media_kit native candidate | RTSP/RTP/SDP | Backend dependent | Not observed | Not observed | Backend/provider dependent | Not verified | N/A | Candidate only; no target decoded-frame evidence | NO | NOT_VERIFIED | Original architecture classified RTSP; Android documentation lists RTSP/RTP/SDP support, but application/media_kit target evidence is absent | Must remain platform-specific and evidence-bounded |
| RTMP | Direct or provider-resolved | Web | None | RTMP | Backend dependent | Not observed | Not observed | Not applicable | Not verified | Not natively supported as a browser media path | N/A | N/A | UNSUPPORTED | MDN describes RTMP as legacy/plugin-oriented; no current Web runtime evidence | No Web proxy or parser may be added merely to force support |
| RTMP | Direct or provider-resolved | Android/iOS/Windows/macOS/Linux | media_kit native candidate | RTMP | Backend dependent | Not observed | Not observed | Backend/provider dependent | Not verified | N/A | Candidate only; no target decoded-frame evidence | NO | NOT_VERIFIED | Original architecture classifies RTMP(S) but does not provide current Flutter runtime evidence | Do not claim support from URI classification alone |
| RTP / UDP | Direct or provider-resolved | Web | None | RTP or UDP | Backend dependent | Not observed | Not observed | Not applicable | Not verified | Browser transport restriction | N/A | N/A | UNSUPPORTED | Browser security/network boundary; no secure Web transport adapter exists | No arbitrary IPTV proxy, credential relay, SSRF-prone proxy, or open CORS relay |
| RTP / UDP | Direct or provider-resolved | Android/iOS/Windows/macOS/Linux | media_kit native candidate | RTP or UDP | Backend dependent | Not observed | Not observed | Backend/provider dependent | Not verified | N/A | Candidate only; no target decoded-frame evidence | NO | NOT_VERIFIED | Original architecture classified RTP/UDP; no Flutter target evidence | Local-network permissions and platform firewall behavior require separate tests |
| SRT | Direct or provider-resolved | Web | None | SRT | Backend dependent | Not observed | Not observed | Not applicable | Not verified | Browser support not established | N/A | N/A | UNSUPPORTED | No browser SRT path or application proxy is present | Show explicit platform unavailability |
| SRT | Direct or provider-resolved | Android/iOS/Windows/macOS/Linux | media_kit native candidate | SRT | Backend dependent | Not observed | Not observed | Backend/provider dependent | Not verified | N/A | Candidate only; no target decoded-frame evidence | NO | NOT_VERIFIED | Original architecture classified SRT; no current Flutter/media_kit runtime evidence | No fake support claim; codec/transport compatibility remains open |

## Interpretation

`VERIFIED` in this document is bounded to the exact controlled Web MP4 and controlled Web HLS fixture rows and does not certify IPTV-provider playback. `PARTIAL` means transport/parser/backend evidence exists without a decoded frame for the stated path. `NOT_VERIFIED` means the path is architecturally possible or claimed by the original boundary but lacks target runtime evidence. `UNSUPPORTED` is used for explicit Web protocol boundaries. `BLOCKED_EXTERNAL` is reserved for missing authorized provider access or external runtime prerequisites.

## References

[1]: https://github.com/media-kit/media-kit "Official media_kit repository and platform/capability documentation"
[2]: https://pub.dev/documentation/media_kit/latest/ "Official media_kit API documentation"
[3]: https://developer.mozilla.org/en-US/docs/Web/Media/Guides/Audio_and_video_delivery/Live_streaming_web_audio_and_video "MDN browser live-streaming protocol guidance"
[4]: https://developer.android.com/media/platform/supported-formats "Android Developers supported formats and network protocols"
[5]: https://github.com/SamoTech/samotech-iptv-player "SamoTech original/public repository architecture and evidence"

## Native platform status matrix

The following matrix separates target availability from playback verification. The current Linux sandbox exposes only a Linux device, and its native desktop toolchain is incomplete. The prior hosted build matrix proves artifact compilation for the listed targets at the earlier final checkpoint, but it does not prove decoded media frames.

| Platform | HLS | Direct MPEG-TS | RTSP | RTMP | RTP/UDP | SRT | Build status | Runtime/device status | Release status |
|---|---|---|---|---|---|---|---|---|---|
| Android | NOT_VERIFIED | NOT_VERIFIED | NOT_VERIFIED | NOT_VERIFIED | NOT_VERIFIED | NOT_VERIFIED | Hosted artifact previously verified; local Android SDK unavailable | No Android device/emulator in current sandbox | Signing/release not verified |
| iOS | NOT_VERIFIED | NOT_VERIFIED | NOT_VERIFIED | NOT_VERIFIED | NOT_VERIFIED | NOT_VERIFIED | Hosted unsigned validation previously verified; macOS runner required for runtime | No iOS device/runner in current sandbox | Signing/release not verified |
| Windows | NOT_VERIFIED | NOT_VERIFIED | NOT_VERIFIED | NOT_VERIFIED | NOT_VERIFIED | NOT_VERIFIED | Hosted Windows artifact previously verified | No Windows device/runner in current sandbox | Signing/release not verified |
| macOS | NOT_VERIFIED | NOT_VERIFIED | NOT_VERIFIED | NOT_VERIFIED | NOT_VERIFIED | NOT_VERIFIED | Hosted macOS artifact previously verified | No macOS device/runner in current sandbox | Signing/release not verified |
| Linux | NOT_VERIFIED | PARTIAL transport only | NOT_VERIFIED | NOT_VERIFIED | NOT_VERIFIED | NOT_VERIFIED | Local native toolchain blocked by missing clang/CMake/Ninja/GTK; Web build is separate | Linux device enumerated, but native app runtime not executed | Release status not verified |

`NOT_VERIFIED` means no decoded-frame evidence exists for the exact platform/protocol row. The direct MPEG-TS Linux `PARTIAL` entry refers only to the localhost fixture’s HTTP 200, `video/mp2t`, and ffprobe/container evidence; it is not application decode evidence.

## Wave 3 capability-registry addendum

`MediaCapabilityRegistry` is now the explicit evidence layer between protocol-aware resolution and backend selection. It separates provider capabilities from media capabilities and records codec/container/backend/platform/security inputs. The registry’s deterministic rows are:

| Tuple | Registry result | Meaning |
|---|---|---|
| Web + HLS + HLS container + H.264/AAC + WebHls + local fixture | VERIFIED | Bounded to the existing 19 decoded-frame Web HLS evidence |
| Web + MPEG-TS + no backend | UNSUPPORTED | No browser MPEG-TS backend; no proxy or conversion |
| Android/native + HLS + media_kit + H.264/AAC | NOT_VERIFIED | Candidate backend without target decoded-frame/audio evidence |
| Native target + other codec/container | NOT_VERIFIED or BLOCKED_EXTERNAL | Requires target runtime, decoder, and licensing/build evidence |

The full Wave 3 matrix, server/account/expiration status, codec schemas, and blockers are recorded in `docs/evidence/wave3-full-media-player.md`.

## Wave 5 synthetic Xtream/native addendum

The Wave 5 Linux probe exercised the production Xtream adapter against a local synthetic server and resolved a live MPEG-TS stream into the native media_kit/libmpv engine. This addendum does not alter Web HLS evidence or claim Android HLS.

| Protocol | Provider type | Platform | Backend | Container | Video/audio evidence | Decoded frame | Controls/buffering/disposal | Result | Evidence | Limitation |
|---|---|---|---|---|---|---|---|---|---|---|
| HTTP MPEG-TS | Synthetic Xtream | Linux | media_kit/libmpv | MPEG-TS | H.264 320×180; audio parameters `floatp`, mono, 48 kHz; audio device diagnostic recorded | 40 observations; first-frame timestamp present | Pause, seek, resume, stop; `ended → started → ended`; disposal true | `VERIFIED` — bounded runtime | `docs/evidence/runtime/wave5-synthetic-xtream-native.json` | Synthetic local server/fixture; no authorized provider or physical-audio claim |
| HTTP HLS | Synthetic/controlled | Linux | media_kit/libmpv | HLS | Not tested by Wave 5 probe | Not observed in Wave 5 | Not observed in Wave 5 | `NOT_VERIFIED` | `docs/evidence/wave5-runtime-matrix.md` | Linux MPEG-TS result is not HLS result |
| HTTP HLS | Synthetic/controlled | Android | Target media backend | HLS | Not tested | Not observed | Not observed | `BLOCKED_EXTERNAL` | `docs/evidence/wave5-runtime-environment.md` | No Android SDK, emulator, or device; Web HLS is not Android proof |
| HTTP MPEG-TS | Synthetic/controlled | Web | None selected | MPEG-TS | Not decoded | No frame | Not available | `NOT_VERIFIED` | Existing direct Web MPEG-TS evidence | No proxy or conversion |
| RTSP/RTMP/RTP/UDP/SRT | Direct/provider-resolved | Web | None | Backend-dependent | Not applicable | Not available | Not available | `UNSUPPORTED` | Existing protocol boundary tests/matrix | UI must report platform unavailability |

The synthetic Xtream control chain is separately recorded in `docs/evidence/wave5-runtime-closure.md`. `VERIFIED` in this addendum is bounded to the exact Linux synthetic row; it does not close the Wave 5 requirement for a real target, authorized real stream, physical audio, complete recovery, or cross-platform parity.


## Wave 6 real-target addendum

Wave 6 does not change protocol detection or backend architecture. It records which protocol rows still require a legitimate target/provider runtime.

| Protocol | Provider | Platform | Backend | Decoded video | Actual audio | Recovery | Result | Limitation |
|---|---|---|---|---|---|---|---|---|
| HLS/M3U8 | Authorized/sanctioned source required | Android | media_kit/libmpv | Not observed | Not observed | Not observed | `BLOCKED_EXTERNAL` | Web HLS is not Android HLS evidence |
| MPEG-TS over HTTP/HTTPS | Authorized/sanctioned source required | Android | media_kit/libmpv | Not observed | Not observed | Not observed | `BLOCKED_EXTERNAL` | Wave 5 Linux synthetic 40-frame result is a regression baseline only |
| MPEG-TS over HTTP/HTTPS | Synthetic Xtream | Linux | media_kit/libmpv | 40 frames, 320×180 — Wave 5 baseline | Init parameters observed; physical output blocked | Buffering events only; recovery not verified | `RUNTIME_VERIFIED` — regression baseline | Not Wave 6 real-target acceptance |
| HLS/M3U8 | Controlled fixture | Web | WebHlsPlaybackEngine/hls.js | 19 frames — prior Web baseline | Not native/Android evidence | Not Wave 6 native recovery evidence | `RUNTIME_VERIFIED` — separate Web baseline | Must not be used as native proof |
| RTSP/RTMP/RTP/UDP/SRT | Any | Web | None | Not available | Not available | Not available | `UNSUPPORTED` | Show platform unavailability; no proxy/relay |
| RTSP/RTMP/RTP/UDP/SRT | Any | Native | media_kit candidate | Not observed | Not observed | Not observed | `BLOCKED_EXTERNAL` | Requires independent target/backend evidence |

The complete Wave 6 status is summarized in `docs/evidence/wave6-runtime-matrix.md`; no HTTP status, manifest parse, segment bytes, package documentation, or URL classification is promoted to decoded-frame or audio acceptance.


## Wave 7 first-real-acceptance addendum

| Protocol | Provider | Platform | Backend | Video/audio observation | Recovery/disposal | Result | Limitation |
|---|---|---|---|---|---|---|---|
| HLS/M3U8 | Authorized source required | Android | media_kit/libmpv | Not observed | Not observed | `BLOCKED_EXTERNAL` | Web HLS is not native evidence |
| HTTP/HTTPS MPEG-TS | Authorized source required | Android | media_kit/libmpv | Not observed | Not observed | `BLOCKED_EXTERNAL` | Linux synthetic row is regression-only |
| HTTP/HTTPS MPEG-TS | Synthetic Xtream | Linux | media_kit/libmpv | 40 H.264 frames; AAC init parameters; no observable output | Prior controls/disposal; recovery incomplete | `RUNTIME_VERIFIED` — regression baseline | Not Wave 7 real acceptance |
| HLS/M3U8 | Controlled fixture | Web | WebHlsPlaybackEngine/hls.js | Prior Web frames; not native audio evidence | Prior bounded lifecycle | `RUNTIME_VERIFIED` — separate Web baseline | Cannot prove Android/native HLS |
| RTSP/RTMP/RTP/UDP/SRT | Any | Web | None | Not available | Not available | `UNSUPPORTED` | Report platform unavailable; no proxy/relay |
| Any supported media protocol | Authorized real provider | Any target | media_kit/libmpv | Not observed | Not observed | `BLOCKED_EXTERNAL` | Target/provider/audio prerequisites absent |

Wave 7 acceptance requires decoded video **and observable audio** on a legitimate target through the actual application UI. HTTP status, URL resolution, manifest parsing, track metadata, `Player.open()`, build output, and `audioInitialized` alone are not acceptance.


## Wave 8 runtime-enablement addendum

| Provider/media protocol | Target | Wave 8 result | Interpretation |
|---|---|---|---|
| Xtream control plane | Actual application UI | `BLOCKED_EXTERNAL` | No authorized provider and no booted target. Wave 5 synthetic Xtream evidence remains historical regression evidence. |
| Native HLS | Android/native target | `BLOCKED_EXTERNAL` | Android emulator did not boot; Web HLS cannot prove native HLS. |
| Direct HTTP/HTTPS MPEG-TS | Linux/native target | `PARTIAL` | Existing 40-frame Linux synthetic H.264/AAC baseline is preserved; no Wave 8 real provider/target stream. |
| Local audio asset | Linux/media_kit | `PARTIAL` | Media_kit opened/played the asset and wrote non-zero PCM to a virtual null sink; not IPTV and not physical audio. |
| RTSP/RTMP/RTP/UDP/SRT | Any new target | `NOT_VERIFIED` or existing explicit unavailable boundaries | No proxy, relay, CORS service, or arbitrary fetch path added. |
| Subtitles | Target UI | `NOT_VERIFIED` | No rendered target observation. |

M3U remains a playlist/container, Xtream remains a provider/control-plane protocol, and media protocol classification remains outside the UI. No URL-prefix protocol detection was added.
