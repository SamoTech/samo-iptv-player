# Wave 4 Final Audit Report — Real Media Engine and IPTV Runtime Closure

**Project:** SamoTech IPTV Player
**Specification:** `/home/ubuntu/upload/pasted_content.txt`, read completely
**Wave 3 baseline:** `4426f9cb39b1bf8ace524333a71af542ca4b`
**Wave 4 implementation checkpoint:** `f63e104926cb9fc7c3ec43b7481f758b6010a3ad`
**Audit date:** 2026-08-20 UTC
**Overall status:** **Wave 4 is complete at the bounded Linux native-video, Web, deterministic-contract, local-quality, security-boundary, artifact, and hosted-build gates. The migration is not release-complete.**

## Executive conclusion

Wave 4 moved the repository beyond the earlier media-control-plane and capability-registry milestones by exercising the existing native `media_kit`/libmpv backend through a rendered `media_kit_video` surface on the available Linux desktop. Authorized synthetic fixtures produced decoded H.264 video frames for progressive MP4, direct HTTP MPEG-TS, and local HTTP HLS. The native lifecycle also exercised play, pause, resume, seek, stop, buffering observations, track inventory, and disposal. The results are deliberately bounded to the exact Linux target, backend, fixtures, and commit recorded here; they do not establish universal codec, audio, provider, or cross-platform support.

The implementation also adds an observation-only playback snapshot and a sanitized diagnostics surface. The panel now reports provider/server/account/expiration facts, media protocol/container/backend, codec metadata, resolution/FPS, tracks, buffer state, decoded-frame count, first-frame time, recovery attempts, classified error, and platform without exposing passwords, tokens, cookies, authorization headers, signed URLs, or credential-bearing URLs. The account username is populated only from the provider-returned `user_info.username` field.

The smallest legitimate engine decision remains unchanged. Wave 4 retained media_kit/libmpv for native candidates and the existing hls.js 1.7.0/MSE `WebHlsPlaybackEngine` for the already verified controlled Web HLS path. No FFmpeg/libav second backend, IPTV proxy, credential-forwarding relay, CORS relay, MPEG-TS-to-HLS conversion, or speculative special-protocol backend was added. This follows the documented distinction between an engine’s package capability and observed target runtime behavior [1] [2] [3] [4].

## 1. Completed tasks

| Task | Result | Evidence |
|---|---|---|
| Environment discovery | Completed. Linux desktop, Flutter 3.47.0/Dart 3.13.0, FFmpeg/ffprobe, libmpv, and a staged Linux native bundle became available; Android SDK/ADB/emulator, Chrome automation, Apple and Windows runtimes, usable audio output, and target signing environments remain unavailable. | [`wave4-runtime-environment.md`](evidence/wave4-runtime-environment.md) |
| Official media-engine research | Completed before dependency and code changes. Sources covered media_kit, media_kit_video, Android format boundaries, Flutter Linux setup, FFmpeg demux/licensing, hls.js/MSE, CMake staging, secure storage, and path-provider runtime behavior. | [`wave4-official-research.md`](evidence/wave4-official-research.md) |
| Backend decision | Completed. Existing media_kit/libmpv remains the native candidate; existing Web HLS engine remains unchanged; FFmpeg/libav was not added. | [`PLAYBACK_BACKEND_DECISION.md`](../PLAYBACK_BACKEND_DECISION.md), [`wave4-media-engine-capability-matrix.md`](evidence/wave4-media-engine-capability-matrix.md) |
| Runtime diagnostics | Completed. Added observation-only Riverpod playback snapshot, provider username propagation, first-frame timestamp, sanitized state/event mapping, and a dynamic Settings diagnostics panel. | `lib/application/runtime_dependencies.dart`, `lib/application/playback_contract.dart`, `lib/presentation/diagnostics_panel.dart`, `test/wave4_runtime_observability_test.dart` |
| Native MP4 runtime | Completed with bounded Linux video evidence. Synthetic H.264/AAC MP4 produced 33 decoded frames at 320×180. | [`wave4-native-runtime.md`](evidence/wave4-native-runtime.md), raw probe JSON under [`evidence/runtime/`](evidence/runtime/) |
| Native direct MPEG-TS runtime | Completed with bounded Linux video evidence. Synthetic H.264/AAC MPEG-TS produced 39 decoded frames at 320×180. Direct MPEG-TS remained separate from HLS and was not routed through the Web HLS engine. | [`wave4-native-runtime.md`](evidence/wave4-native-runtime.md), [`PLAYBACK_PROTOCOL_MATRIX.md`](../PLAYBACK_PROTOCOL_MATRIX.md) |
| Native HTTP HLS runtime | Completed with bounded Linux video evidence. Controlled local HLS with MPEG-TS segments produced 44 decoded frames at 320×180. | [`wave4-native-runtime.md`](evidence/wave4-native-runtime.md), [`wave4-media-engine-capability-matrix.md`](evidence/wave4-media-engine-capability-matrix.md) |
| Web HLS preservation | Completed as a preserved prior boundary. Existing hls.js 1.7.0/MSE application evidence remains 19 decoded frames at 320×180; `WebHlsPlaybackEngine` was not modified in Wave 4. | Existing Wave 2/3 runtime evidence and [`PLAYBACK_BACKEND_DECISION.md`](../PLAYBACK_BACKEND_DECISION.md) |
| Provider/account semantics | Completed at the typed application boundary. Provider-returned username, expiration, server information, account status, and capability snapshot remain safe and unavailable-aware. | `lib/domain/xtream_models.dart`, `lib/infrastructure/xtream.dart`, `test/xtream_test.dart` |
| Local quality and hosted gates | Completed. Local and final hosted checks passed, including artifacts and Vercel callbacks. | Hosted table below; repository scripts and evidence manifest |
| Documentation and status reconciliation | Completed before this report. README, parity, backend/protocol matrices, Todo, machine-readable status, AI-team status, evidence manifest, and Wave 4 evidence were reconciled. | `README.md`, `docs/FLUTTER_MIGRATION_TODO.md`, `MIGRATION_STATUS.json`, `AI_TEAM_STATUS.json`, `docs/evidence/EVIDENCE_MANIFEST.json` |

## 2. Verification results

### Local deterministic and build gates

The Wave 4 local acceptance gate passed with **130 Flutter tests**. Formatting, static analysis, focused runtime-observability tests, the complete Flutter suite, Web release build, Linux native release build, actual non-empty Web ZIP packaging, JSON validation, workflow and shell validation, artifact validation, public iptv-org bounded fixture validation, security/placeholder boundary scans, protected-report integrity, whitespace checks, and repository diff checks passed. The local native probe used a temporary tool under `tool/wave4_native_probe.dart` and generated only synthetic local fixtures; no real credentials or unauthorized IPTV service was used.

| Gate | Result | Boundary |
|---|---|---|
| Dart formatting | PASS | Repository source/tests formatted |
| `flutter analyze` | PASS | No analyzer issues after diagnostics/probe fixes |
| `flutter test` | PASS | 130 tests |
| Web release | PASS | Static Web bundle and required Drift assets |
| Linux release | PASS | Workspace-local CMake `DESTDIR` staged native bundle |
| Web ZIP/artifact validator | PASS | Real non-empty Web package and manifest |
| JSON validation | PASS | Migration, AI-team, evidence manifest, fixture/probe JSON |
| Workflow/automation validation | PASS | Repository automation, shell syntax, artifact script |
| Security and boundary scans | PASS | No credential-bearing logging, proxy, placeholder, or protected-report edits |
| iptv-org bounded validation | PASS | Nine official category/country/language lists; no media bodies or credentials |
| Whitespace/diff checks | PASS | Final staged diff clean |

### Native Linux decoded-frame evidence

The probe used the documented media_kit `Player` lifecycle and `media_kit_video` `VideoController`/`Video` surface. A successful open or track inventory was not treated as sufficient; each positive row required observed video dimensions and frame progression generated by the application backend.

| Fixture | Protocol/container | Codec | Observed video | Controls and disposal | Audio |
|---|---|---|---|---|---|
| Synthetic MP4 | Progressive local file / MP4 | H.264 video, AAC track present in fixture | **33 frames at 320×180** | Play, pause/resume, seek, stop, buffering observation, and disposal passed | `BLOCKED_EXTERNAL`: no usable audio device; libmpv reported no sound |
| Synthetic MPEG-TS | Direct local file / MPEG-TS | H.264 video, AAC track present in fixture | **39 frames at 320×180** | Play, pause/resume, seek, stop, buffering observation, and disposal passed | `BLOCKED_EXTERNAL`: no usable audio device |
| Controlled HTTP HLS | Local static HTTP HLS with MPEG-TS segments | H.264 video, AAC track present in fixture | **44 frames at 320×180** | Manifest/segment open, play, pause/resume, seek, stop, buffering observation, and disposal passed | `BLOCKED_EXTERNAL`: no usable audio device |

The probe’s raw observations and fixture metadata are retained under [`docs/evidence/runtime/`](evidence/runtime/). The full interpretation and limitations are in [`wave4-native-runtime.md`](evidence/wave4-native-runtime.md).

### Final hosted checkpoint

Only the final Wave 4 implementation checkpoint was awaited, in accordance with the repository policy. All top-level workflows and dependent jobs for commit `f63e104926cb9fc7c3ec43b7481f758b6010a3ad` completed successfully.

| Workflow or job | ID | Conclusion |
|---|---:|---|
| Flutter CI | `32334146882` | SUCCESS |
| Security | `32334146850` | SUCCESS |
| Flutter Build Matrix | `32334146926` | SUCCESS |
| Windows release build | `96320293700` | SUCCESS |
| macOS release build | `96320293771` | SUCCESS |
| iOS unsigned validation build | `96320293816` | SUCCESS |
| Android and Web release builds | `96320293823` | SUCCESS |
| Linux release build | `96320293845` | SUCCESS |
| Hosted artifact validation and checksums | `96321448506` | SUCCESS |
| Vercel validation and health | `32334146930` | SUCCESS |
| Vercel callback validation | `32334340255` | SUCCESS |

Hosted build and artifact success is not runtime, device, audio, performance, signing, or release evidence. The hosted Linux job proves a reproducible hosted build; it does not replace the bounded local Linux fixture record or prove another platform.

## 3. Changes made

The Wave 4 implementation extends `PlaybackState` with a sanitized first-frame timestamp populated only from actual decoded-frame runtime observations. The existing `PlaybackSession` remains the sole lifecycle owner. `PlayerScreen` publishes observation-only snapshots to a Riverpod notifier, and Settings consumes that snapshot without creating a second playback owner or adding protocol detection to presentation code.

The diagnostics panel now uses typed `ProviderApplicationState` and `PlaybackState` values. It reports server host/port, account username/status/expiration/trial/connection count, provider capabilities, media protocol/container/backend, codec/profile/level/bit depth/pixel format/decoder mode where available, resolution/FPS, audio/subtitle tracks, buffer state, decoded frames, first-frame timing, recovery attempts, sanitized error classification, and platform. Missing values are rendered as `NOT_AVAILABLE`; secrets and raw provider URLs are excluded.

The repository adds deterministic observability tests, a temporary native media probe retained as reproducible tooling, raw synthetic fixture/probe evidence, and the Wave 4 official-research, environment, native-runtime, and capability-matrix documents. It also updates the README, parity matrix, backend decision, protocol matrix, migration Todo, machine-readable status, AI-team status, and evidence manifest. No production `WebHlsPlaybackEngine` change, native MPEG-TS replacement, new backend, proxy, relay, or credential-forwarding mechanism was introduced.

## 4. Platform and capability matrix

| Platform | Build | Video runtime | Audio | Subtitle | Device/performance | Release/signing |
|---|---|---|---|---|---|---|
| Linux | **VERIFIED** locally and hosted | **RUNTIME_VERIFIED bounded** for synthetic MP4, MPEG-TS, and HTTP HLS via media_kit/libmpv; 33/39/44 frames | **BLOCKED_EXTERNAL**: no usable audio device | `NOT_VERIFIED` | Target device exists; GPU is llvmpipe; profile-mode performance not measured | Not verified |
| Web | **VERIFIED** Web bundle and Vercel health | **RUNTIME_VERIFIED bounded** for prior controlled Web MP4/HLS evidence; direct MPEG-TS has no backend | Browser audio not re-established in Wave 4 | `NOT_VERIFIED` | Chrome automation unavailable locally; Vercel shell/static health verified | Development/test deployment only |
| Android | **SUCCESS** hosted artifact build | `NOT_VERIFIED` | `NOT_VERIFIED` | `NOT_VERIFIED` | SDK/device/emulator unavailable locally; no runtime workflow | Signing/release not verified |
| iOS | **SUCCESS** hosted unsigned validation build | `NOT_VERIFIED` | `NOT_VERIFIED` | `NOT_VERIFIED` | macOS/Xcode/device unavailable | Signing/release not verified |
| macOS | **SUCCESS** hosted artifact build | `NOT_VERIFIED` | `NOT_VERIFIED` | `NOT_VERIFIED` | macOS runtime/device unavailable | Signing/release not verified |
| Windows | **SUCCESS** hosted artifact build | `NOT_VERIFIED` | `NOT_VERIFIED` | `NOT_VERIFIED` | Windows runtime/device unavailable | Signing/release not verified |
| Android TV | Scaffold/deferred | `NOT_VERIFIED` | `NOT_VERIFIED` | `NOT_VERIFIED` | No TV focus/device evidence | Not applicable |

Special protocols retain the explicit boundary: Web RTSP, RTMP, RTP/UDP, and SRT are reported as unavailable on the platform rather than as generic playback failures. Native support for those protocols remains target/backend-dependent and unverified. M3U remains a playlist/container input; Xtream and MAG/Stalker remain provider/control-plane protocols; each resolved stream is classified independently.

## 5. Exact blockers

| Blocker | Evidence | Required action |
|---|---|---|
| Audio device | All three Linux native probes report inability to initialize an audio device, and `audioInitialized` remains false. | Run the same application path on a target with a working audio device or an approved observable virtual sink. |
| Android/iOS/macOS/Windows runtime | Only Linux is locally available. Hosted jobs build and package artifacts but do not provision devices or execute playback. | Use target-specific emulators/devices/runners and capture decoded frames, audio, lifecycle, buffering, recovery, and disposal. |
| Subtitle rendering | No approved subtitle fixture and no observed rendered subtitle output. | Add an authorized local subtitle fixture and verify actual rendered output on a target surface. |
| Hardware acceleration | Linux exposes llvmpipe software rendering; no target GPU matrix exists. | Run target-specific acceleration checks and record backend/renderer evidence separately. |
| Performance | No approved profile-mode target measurement for time-to-first-frame, CPU, memory, GPU, throughput, zap, recovery, or sustained playback. | Use a profiling-capable target and store reproducible measurements by platform/backend/fixture. |
| Authorized provider chain | IPTV-org bounded list/transport probes and synthetic control-plane tests are not provider-authenticated end-to-end playback. | Supply an authorized or sanctioned synthetic provider fixture and verify server/account/catalogue/stream/demux/codec/frame/audio/control/disposal stages without logging secrets. |
| Release/signing | Hosted artifacts are unsigned or build-only for the relevant targets; no signing credentials or notarization/store evidence is configured. | Configure authorized signing/notarization credentials and execute release acceptance separately from build/runtime gates. |
| Codec/subtitle breadth | Package/platform documentation is not sufficient to claim HEVC, MPEG-2, MPEG-4 Part 2, VP8/9, AV1, AC-3, E-AC-3, MP2, Opus, Vorbis, PCM, ASS/SSA, SRT, or WebVTT runtime support. | Test each exact tuple on a target and preserve `NOT_VERIFIED` until observed. |

## 6. Remaining actions and next wave

The next wave should begin with target runtime acquisition rather than another speculative backend. The highest-value sequence is to run the existing probe and application path on Android first, because the hosted workflow already installs the Android API and produces artifacts, then repeat on macOS/iOS, Windows, and Linux hardware or approved runners. Each run must capture the same structured record: provider/media identity, protocol/container, codec/profile/level, resolution/FPS, decoded frames, audio initialization, subtitle rendering, buffer/recovery behavior, control operations, first-frame timing, resource measurements, and disposal.

After target runtime access exists, the project should add provider-authenticated or sanctioned synthetic end-to-end fixtures for Live TV, VOD, Series, EPG, catch-up, favorites, and history/resume. It should then complete subtitle/audio/performance evidence, release signing and notarization, package acceptance, and the remaining parity rows. No task should be marked complete solely because a package builds, a manifest parses, a stream returns HTTP 200, or a hosted artifact exists.

The Vercel deployment remains a development/test URL at [`https://samo-iptv-player.vercel.app`](https://samo-iptv-player.vercel.app). Its static/SPA/headers/asset and prior browser-shell evidence remain valid within their recorded boundaries; Wave 4 does not convert that deployment into a production release or a universal browser media runtime.

## 7. Commit references and protected-file status

| Reference | Meaning |
|---|---|
| `4426f9cb39b1bf8ace524333a71af542af56ca4b` | Wave 3 implementation baseline |
| `f63e104926cb9fc7c3ec43b7481f758b6010a3ad` | Wave 4 implementation/evidence checkpoint whose hosted workflows all passed |
| `docs/WAVE4_FINAL_AUDIT_REPORT.md` | This Wave 4 final report, written as the last Wave 4 report artifact before the docs-only checkpoint |
| `docs/FINAL_AUDIT_REPORT.md` | Protected historical final migration report; not modified |

## Final status

Wave 4 is **accepted at the bounded Linux native-video and hosted/local engineering gates**. The repository now has real application-generated decoded-frame evidence for three native Linux video paths, dynamic sanitized runtime diagnostics, deterministic observability tests, reconciled capability matrices, and a fully green final hosted checkpoint. It is **not accepted as a complete cross-platform IPTV migration or production release**. Audio, subtitles, GPU acceleration, performance, Android/iOS/macOS/Windows runtime, authorized provider playback, signing, notarization, and release remain `NOT_VERIFIED` or `BLOCKED_EXTERNAL` exactly as documented above.

## References

[1]: https://github.com/media-kit/media-kit "Official media_kit repository and platform documentation"
[2]: https://pub.dev/documentation/media_kit/latest/media_kit/Player-class.html "Official media_kit Player API"
[3]: https://pub.dev/packages/media_kit_video "Official media_kit_video package documentation"
[4]: https://developer.android.com/media/platform/supported-formats "Android Developers supported media formats"
[5]: https://docs.flutter.dev/platform-integration/linux/setup "Flutter official Linux desktop setup"
[6]: https://ffmpeg.org/ffmpeg.html "FFmpeg official documentation"
[7]: https://ffmpeg.org/legal.html "FFmpeg official legal and licensing guidance"
[8]: https://github.com/video-dev/hls.js/blob/master/docs/API.md "Official hls.js API documentation"
[9]: https://cmake.org/cmake/help/latest/envvar/DESTDIR.html "CMake official DESTDIR staging documentation"
[10]: https://pub.dev/packages/flutter_secure_storage "flutter_secure_storage official package documentation"
[11]: https://pub.dev/documentation/path_provider/latest/path_provider/getApplicationDocumentsDirectory.html "path_provider official API documentation"
