# Playback Backend Decision

## Decision

Adopt **media_kit 1.2.6**, `media_kit_video` 2.0.1, and `media_kit_libs_video` 1.0.7 as the first playback backend behind the existing `PlaybackEngine` contract. The adapter is implemented in `lib/infrastructure/media_kit_playback.dart`; the composition root calls `MediaKit.ensureInitialized()` as required by the package documentation [1] [2]. Provider-resolved stream URLs remain the only input to the engine. The adapter forwards only the stream URL and explicitly modeled User-Agent/Referer metadata; it does not accept arbitrary credential-bearing headers.

The decision is based on the documented platform matrix and capability coverage. media_kit documents Android, iOS, macOS, Windows, GNU/Linux, and Web video support, hardware/GPU acceleration, broad codec support, HTTP headers, track selection, external subtitles, buffering/error/position streams, playlists, and lifecycle disposal [1] [2]. This makes it a stronger first native candidate than a platform-only player for IPTV requirements, while still requiring target-runner verification.

## Web boundary

Web remains a separate verification boundary. The controlled same-origin MP4 fixture has produced a decoded Web frame. The controlled H.264/AAC HLS fixture first demonstrated a media_kit Web failure before segment fetch, while an isolated hls.js/MSE probe and then the actual Flutter application path produced decoded frames. The rebuilt application observed `State: playing · frames: 19 · 320×180` with no displayed error, so `WebHlsPlaybackEngine` is now the evidence-justified Web HLS backend for the controlled fixture. HLS.js uses HTML5 video and MediaSource Extensions, supports adaptive live/VOD playback and recovery, and requires CORS-enabled HLS resources [3]. `video_player_web_hls` documents an hls.js-based Web integration but remains browser-codec dependent [4]. This does not certify production IPTV HLS, provider authentication, or arbitrary codecs. Direct Web MPEG-TS is separately routed to no backend and remains NOT_VERIFIED because the browser path has no direct-TS MSE/transmux evidence.

## Platform evidence matrix

| Capability | Android | iOS | macOS | Windows | Linux | Web |
|---|---|---|---|---|---|---|
| media_kit package compatibility | Documented candidate | Documented candidate | Documented candidate | Documented candidate | Documented candidate | Documented candidate |
| Local build verified here | No Android SDK | Requires macOS | Requires macOS | Requires Windows | Missing desktop deps | Yes, Web app bundle only |
| IPTV live HLS/HTTP fixture | Pending device/runner | Pending device/runner | Pending runner | Pending runner | Pending runner | Controlled Web HLS fixture VERIFIED through WebHlsPlaybackEngine; production/provider-backed HLS and native targets remain unverified |
| MPEG-TS / non-HLS protocol | Unclaimed | Unclaimed | Unclaimed | Unclaimed | Unclaimed | Direct Web MPEG-TS explicitly NOT_VERIFIED/no browser backend; native media_kit remains a candidate pending target runtime |
| Subtitles | Adapter maps external URI | Pending runner | Pending runner | Pending runner | Pending runner | Pending browser fixture |
| Fullscreen/surface integration | Platform shell pending | Platform shell pending | Platform shell pending | Platform shell pending | Platform shell pending | Browser/player surface pending |

## Explicit non-claims

The repository does **not** claim that media_kit has been validated with real IPTV providers, real credentials, unauthorized portals, RTSP, RTMP, UDP, RTP, SRT, arbitrary MPEG-TS, hardware decoding on each target, DRM, catch-up, timeshift, recording, background playback, Android TV focus, or Web autoplay. These require authorized controlled fixtures and target-specific tests. A successful Dart compile or Web bundle is not playback evidence.

## Required next gates

The next playback tasks are to complete target-specific native runtime tests, verify subtitle/audio/recovery behavior on authorized fixtures, add platform-specific video-surface evidence, and record per-platform findings. The current matrix records Web MP4 VERIFIED, controlled Web HLS VERIFIED through `WebHlsPlaybackEngine`, production/provider-backed HLS NOT_VERIFIED, direct Web MPEG-TS NOT_VERIFIED, and native HLS NOT_VERIFIED. No production release or store publication can pass before those gates.

## References

[1]: https://pub.dev/packages/media_kit "media_kit package installation, platform matrix, and capabilities"
[2]: https://github.com/media-kit/media-kit "media_kit repository usage, initialization, controls, tracks, and lifecycle"
[3]: https://github.com/video-dev/hls.js "HLS.js browser playback, supported features, MSE/native HLS boundaries, and CORS requirement"
[4]: https://pub.dev/packages/video_player_web_hls "Flutter Web HLS package behavior and browser limitations"

## Protocol-aware continuation decision

The phase now routes provider-resolved media through `ResolvedStream` → `StreamProtocolDetector` → `PlaybackCapabilityResolver` → `PlaybackBackendResolver`/`PlaybackBackendSelector` before the existing `PlaybackEngine`. M3U remains a playlist/container; Xtream and MAG/Stalker remain provider/control-plane protocols. The resolved entry, not the provider label, determines the media protocol and backend outcome.

The first native backend remains media_kit. On Web, the resolver selects `webHls` for HLS, `webNative` for progressive MP4 candidates, and no backend for direct MPEG-TS or browser-incompatible RTSP, RTMP, RTP, UDP, and SRT. It does not add an IPTV proxy, credential-forwarding relay, SSRF-prone stream proxy, open CORS relay, or speculative fallback.

The controller now exposes `StreamHealthState` and `PlaybackDiagnostic` with protocol, backend, stage, retryability, platform, timestamp, commit, and app-version fields. Diagnostic URI serialization is origin-only because provider paths can contain credentials or signed-resource material.

The controlled direct MPEG-TS fixture passed FFmpeg/ffprobe and localhost `video/mp2t` transport checks, and Smart Import/provider resolution loaded it into the application. The Web application produced no decoded frame for direct MPEG-TS; after backend-dispatch correction, direct Web MPEG-TS selects no backend rather than entering the HLS engine. The controlled HLS fixture produced 19 application decoded frames at 320×180 through WebHlsPlaybackEngine. The Web shell and release bundle passed; native target rows remain separate and `NOT_VERIFIED` unless a target-specific decoded-frame observation exists.

See `docs/evidence/PLAYBACK_PROTOCOL_MATRIX.md`, `docs/evidence/protocol-fixtures.md`, `docs/evidence/protocol-platform-status.md`, and `build/protocol-static-boundary-scan.txt` for the current evidence boundary.

## Wave 3 media capability registry addendum

Backend selection now carries a `MediaCapabilityResult` from `MediaCapabilityRegistry` in addition to the established `PlaybackCapabilities` decision. The registry uses explicit `documented`, `verified`, `notVerified`, `unsupported`, and `blockedExternal` outcomes and accepts platform, provider type, stream protocol, container, codec, backend, and security classification. It never treats a URL suffix as codec evidence.

The registry returns `verified` only for the existing controlled Web HLS tuple with known H.264/AAC metadata and local-fixture security classification. Native media_kit remains the documented candidate for native targets but returns `notVerified` until target decoded-frame and audio evidence exists. Direct Web MPEG-TS remains `unsupported` because no browser backend is selected; no proxy or HLS conversion was introduced. See `docs/evidence/wave3-full-media-player.md` and `docs/evidence/wave3-official-research.md`.


## Wave 4 native runtime addendum

Wave 4 did not add FFmpeg/libav or a second native backend. The existing media_kit/libmpv path was made runnable on the available Linux environment by installing the official Flutter/Linux, Libsecret, and libmpv prerequisites and staging the CMake install into a workspace-local `DESTDIR`. The rendered production-style `VideoController`/`Video` surface then produced bounded H.264 video evidence for synthetic MP4, direct MPEG-TS, and local HTTP HLS fixtures.

| Backend/path | Evidence | Decision |
|---|---|---|
| Native media_kit/libmpv on Linux | MP4 33 frames, MPEG-TS 39 frames, HLS 44 frames at 320×180; controls, buffering observations, and disposal passed | Retain as the native candidate; video status is bounded `RUNTIME_VERIFIED` on Linux fixtures |
| Native audio | libmpv reported `Could not open/initialize audio device -> no sound`; no audio initialization event | Keep `NOT_VERIFIED/BLOCKED_EXTERNAL`; do not claim audio support |
| Native subtitles/GPU/performance | No approved fixture/device/measurement evidence | Keep `NOT_VERIFIED/BLOCKED_EXTERNAL` |
| Web HLS | Existing hls.js 1.7.0/MSE controlled fixture remains 19 decoded frames at 320×180 | Preserve existing WebHlsPlaybackEngine; no modification in Wave 4 |
| FFmpeg/libav second backend | No proven media_kit gap after Linux video runtime was enabled; licensing/ABI/provenance plan would be required | Not added |
| Web MPEG-TS / RTSP / RTMP / RTP/UDP / SRT | No legitimate browser backend selected | Preserve explicit unsupported capability outcome; no proxy/relay |

The complete runtime record is [`docs/evidence/wave4-native-runtime.md`](evidence/wave4-native-runtime.md), and the tuple-level status is [`docs/evidence/wave4-media-engine-capability-matrix.md`](evidence/wave4-media-engine-capability-matrix.md).

## Wave 5 native runtime addendum

Wave 5 retains media_kit/libmpv as the native backend. The corrected Linux probe uses the production Xtream adapter and a local synthetic MPEG-TS fixture; it opened and played the stream, exposed 320×180 H.264 video, observed 40 decoded frames, exposed AAC audio parameters, completed pause/seek/resume/stop, observed buffering events, and disposed the player. This is a bounded Linux synthetic result, not a universal or real-provider backend claim.

| Decision area | Wave 5 result | Boundary |
|---|---|---|
| Native backend | Retain `media_kit/libmpv` | No second backend or proxy was added |
| Xtream → media path | Synthetic Xtream control chain resolved a live MPEG-TS stream into the native engine | Real provider credentials were not available |
| Video acceptance | Linux synthetic MPEG-TS: 40 decoded-frame observations at 320×180 | Fixture/platform-specific |
| Audio | `audioInitialized: true` and audio parameters were exposed, but no usable device existed | Physical audio acceptance remains `BLOCKED_EXTERNAL`; diagnostic was recorded |
| Buffering/recovery | Buffering events observed; complete runtime recovery transition not established | Do not promote to full recovery acceptance |
| Web HLS | Preserve the existing hls.js/MSE `WebHlsPlaybackEngine` evidence | Web HLS is not Android HLS evidence |
| Special protocols | Web RTSP/RTMP/RTP/UDP/SRT remain explicit unavailable outcomes | No proxy, relay, or speculative backend |

Supporting records: [`docs/evidence/wave5-runtime-closure.md`](evidence/wave5-runtime-closure.md), [`docs/evidence/runtime/wave5-synthetic-xtream-native.json`](evidence/runtime/wave5-synthetic-xtream-native.json), and [`docs/evidence/wave5-runtime-matrix.md`](evidence/wave5-runtime-matrix.md).


## Wave 6 real-target addendum

Wave 6 confirms the architectural decision to keep `media_kit/libmpv` as the first native backend. The specification explicitly rejects adding another architecture layer, replacing media_kit/libmpv without evidence, or adding FFmpeg merely because Android has not been tested.

| Path | Wave 6 result | Decision |
|---|---|---|
| Native HLS | No Android or other real target available | Retain media_kit/libmpv; `BLOCKED_EXTERNAL` until target/provider evidence |
| Direct MPEG-TS | Wave 5 synthetic Linux baseline remains 40 decoded frames | Retain media_kit/libmpv; reproduce on a real target/provider; do not convert/proxy/transcode |
| Audio | No physical or observable audio output | Keep audio `BLOCKED_EXTERNAL`; metadata/init event is not output acceptance |
| Subtitles | No rendered target fixture | Keep `NOT_VERIFIED`; do not claim track support from API presence |
| Recovery | Existing typed recovery policy and deterministic refusal tests remain | Runtime `PLAYING → BUFFERING → RECOVERING → PLAYING` still required |
| Additional codecs | No runtime gap evidence requiring implementation | Do not add codec/backend code; classify each codec only after runtime evidence |

Wave 6 records the exact environment and provider blockers in `docs/evidence/wave6-runtime-environment.md`, `docs/evidence/wave6-provider-runtime.md`, `docs/evidence/wave6-audio.md`, and `docs/evidence/wave6-recovery.md`.


## Wave 7 first-real-acceptance addendum

Wave 7 confirms that `media_kit/libmpv` remains the native backend. The specification prohibits adding architecture or codecs without a real runtime gap. The missing Android/audio/provider prerequisites are external blockers, not evidence for replacing the backend.

| Path | Wave 7 decision | Status |
|---|---|---|
| Actual Android application | Use existing production application and media_kit/libmpv when a legitimate target exists | `BLOCKED_EXTERNAL` |
| Native HLS | Verify on target only; do not use Web HLS as native proof | `BLOCKED_EXTERNAL` |
| Direct MPEG-TS | Retain first-class direct path; no HLS conversion/proxy/relay/transcoding | `BLOCKED_EXTERNAL` for real target; prior synthetic baseline retained |
| Observable audio | Require actual output; do not promote initialization metadata | `BLOCKED_EXTERNAL` |
| Recovery | Verify runtime state transition on target; no synthetic-only rerun | `NOT_VERIFIED` |
| Additional codecs | No implementation added; classify only after actual target evidence | `NOT_VERIFIED` / `BLOCKED_EXTERNAL` |

No FFmpeg replacement, arbitrary media relay, IPTV proxy, CORS relay, SSRF endpoint, or credential-forwarding service was introduced.


## Wave 8 runtime-enablement addendum

The backend decision remains **media_kit/libmpv for native targets** and the existing Web HLS backend for the separately verified Web fixture. Wave 8 did not produce evidence of a backend gap: the Android APK now builds, but the AVD cannot boot because `/dev/kvm` is unavailable; no authorized IPTV source is present; and physical audio is unavailable.

A local Linux media_kit probe successfully opened an existing audio asset and wrote non-zero PCM to an explicitly configured PulseAudio null sink. This verifies a virtual output route only. It does not establish physical speaker output or real IPTV acceptance. The prior Linux synthetic MPEG-TS result remains regression evidence and the Web HLS result remains Web-only evidence.

No FFmpeg replacement, proxy, relay, CORS service, credential-forwarding mechanism, arbitrary stream fetcher, or speculative codec support was added. The correct next step is to obtain an authorized target/provider runtime, not to add another backend.
