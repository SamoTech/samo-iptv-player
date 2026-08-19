# SamoTech IPTV Player Flutter Migration
## Final One-File Audit Report — Protocol-Aware Playback Phase

**Repository:** [`SamoTech/samo-iptv-player`](https://github.com/SamoTech/samo-iptv-player)

**Authoritative specification:** `/home/ubuntu/upload/pasted_content.txt`, re-read in full before this phase.

**Implementation checkpoint:** `0760ad5` (`feat(playback): add protocol-aware stream resolution and evidence`). The final audit commit is the Git commit that adds this report; Git history is authoritative for its exact SHA.

**Audit date:** 2026-08-19 UTC

**Active Web architecture:** Vercel Git integration with repository-owned Flutter build and health validation.

**Verified development URL:** [`https://samo-iptv-player.vercel.app`](https://samo-iptv-player.vercel.app)

**Overall status:** **IN PROGRESS — protocol-aware architecture implemented and locally verified; decoded-frame acceptance, native runtime/device evidence, performance, signing, release, and universal HLS support remain unverified.**

## Executive conclusion

The repository now contains a protocol-aware playback architecture that preserves the existing IPTV core while separating provider/control-plane protocols from actual media protocols. The implemented flow is:

> **ProviderAdapter → StreamResolver → ResolvedStream → StreamProtocolDetector → PlaybackCapabilityResolver → PlaybackBackendSelector → PlaybackEngine → PlaybackController → VideoSurface/AudioOutput**

M3U is treated as a playlist/container, not as HLS. Xtream and MAG/Stalker remain provider/control-plane protocols; the actual resolved stream is classified independently. M3U, Xtream, and bounded MAG/Stalker flows now attach canonical `ResolvedStream` metadata before the existing media_kit playback boundary. User-Agent and Referer metadata remain limited to safe transport fields. Raw passwords, tokens, MAC identities, cookies, signed URLs, and credential-bearing URI user-info are not stored in `ResolvedStream` or emitted by its diagnostic representation.

The implementation is evidence-bounded. The capability resolver selects media_kit as the primary candidate where it is an evidence-backed candidate, returns `PARTIAL` or `NOT_VERIFIED` where runtime proof is incomplete, and returns no backend for Web RTSP, RTMP, RTP, UDP, and SRT. The Web result for those protocols is an explicit unavailable-platform outcome, not a generic playback failure. No IPTV proxy, credential-forwarding proxy, SSRF-prone stream proxy, open CORS relay, or speculative fallback backend was added.

The new deterministic local MPEG-TS fixture passed FFmpeg/ffprobe and localhost `video/mp2t` transport checks. The controlled HLS fixture retains its prior manifest/segment transport evidence. Neither path produced a new application decoded-frame observation in this sandbox. A prior controlled Web MP4 fixture remains the bounded `VERIFIED` baseline. Therefore the project does not claim universal HLS, MPEG-TS application playback, native protocol playback, or commercial release readiness.

> **BUILD VERIFIED ≠ RUNTIME VERIFIED ≠ DEVICE VERIFIED ≠ DECODED-FRAME VERIFIED ≠ RELEASE VERIFIED.**

## 1. Required workflow and specification interpretation

The requested workflow was followed for this continuation: **READ → PLAN → EXECUTE → VERIFY → FIX → RE-VERIFY → AUDIT → 1 FILE REPORT**. The full authoritative specification and its closing first-execution constraints were re-read. The original Python/PySide6/libVLC implementation and the restored Flutter checkout were audited before code changes. The repository was restored from GitHub at the prior authoritative checkpoint `29bf7fe` before implementation began.

The implementation preserved the existing IPTV core: M3U/M3U8 parsing, Xtream mappings and resolution, bounded MAG/Stalker handling, XMLTV/EPG, Live TV, VOD, Series, Favorites, History, provider management, Smart Import, and the existing `PlaybackEngine` abstraction. The external Kiddac EStalker, Kiddac XStreamity, and IPTVnator projects remain read-only references acknowledged in the README; no code was copied.

The specification’s security boundaries were retained. No real IPTV credentials or unauthorized services were used. External IPTV lists were not treated as universal playback proof. The project remains a development/test application and no public production release was created.

## 2. Ordered protocol-aware task audit

| Task | Status | Evidence-backed result |
|---|---|---|
| P01 | DONE | Original Python/PySide6/libVLC and current Flutter provider/media paths were audited. Findings are in `build/PROTOCOL_AUDIT_FINDINGS.md`; the required matrix is `docs/evidence/PLAYBACK_PROTOCOL_MATRIX.md`. |
| P02 | DONE | Canonical `ResolvedStream` was added to `lib/domain/models.dart` with URI, media protocol/container, stream type, provider/content identity, safe transport metadata, optional track/auth/capability fields, and security classification. Credential-bearing URI rejection and redaction tests pass. |
| P03 | DONE | `StreamProtocol` and `StreamProtocolDetector` classify HTTP, HTTPS, HLS/M3U8, MPEG-TS, RTSP, RTMP, RTP, UDP, SRT, and M3U list/container semantics. Common progressive containers are classified from trusted URI hints. |
| P04 | DONE | `PlaybackCapabilities` records protocol/platform/backend/status and media capability fields. Statuses are evidence-backed and do not infer runtime support from method existence. Official research is saved in `docs/evidence/media-kit-official-research.md`. |
| P05 | DONE | `PlaybackBackendResolver` and `PlaybackBackendSelector` return typed backend selections. Web special transports return `UNSUPPORTED` with no backend; native special transports remain `NOT_VERIFIED`; HLS is `PARTIAL` until an application frame is observed; only the controlled Web MP4 path is `VERIFIED`. |
| P06 | IN PROGRESS | media_kit remains the primary candidate. Official package/browser/platform research and API inspection are complete, but target-specific decoded-frame evidence is incomplete for the new protocol rows. |
| P07 | NOT VERIFIED | HLS parser, manifest, variant, segment, MIME, and local transport evidence exist. A new application HLS decoded frame was not observed, so end-to-end HLS acceptance remains open. |
| P08 | PARTIAL | Direct MPEG-TS generation, ffprobe validation, localhost HTTP transport, `video/mp2t`, status 200, and non-empty bytes pass. Flutter/media_kit application decoded-frame evidence is absent. |
| P09 | DONE WITH LIMITATION | RTSP is detected and routed to an explicit Web `UNSUPPORTED` outcome. Native platforms are `NOT_VERIFIED` in the available environment. |
| P10 | DONE WITH LIMITATION | RTMP is detected; Web is `UNSUPPORTED`, native support is `NOT_VERIFIED`, and no speculative parser/backend was added. |
| P11 | DONE WITH LIMITATION | RTP/UDP boundaries, browser restrictions, local-network considerations, and no-proxy security posture are documented. Web is `UNSUPPORTED`; native support is `NOT_VERIFIED`. |
| P12 | DONE WITH LIMITATION | SRT is detected and classified without a fake backend. Web is `UNSUPPORTED`; native support is `NOT_VERIFIED`. |
| P13 | DONE | Xtream resolution now produces a canonical `ResolvedStream` for the actual constructed media URL, including MPEG-TS classification for the synthetic `ts` path. Credentials are not exposed by the canonical diagnostic representation. |
| P14 | DONE WITH LIMITATION | Bounded MAG/Stalker resolution now attaches canonical media metadata after the validated portal transport returns. Production portal compatibility remains explicitly unverified. |
| P15 | DONE | M3U provider resolution classifies each entry independently and forwards safe parsed User-Agent/Referer metadata. M3U is not classified as HLS merely because it is a playlist. |
| P16 | DONE WITH LIMITATION | Web protocol/platform rows, browser transport boundaries, Web build status, local shell startup, HLS partial status, and special-transport unavailability are documented in the protocol matrix. |
| P17 | DONE WITH LIMITATION | Android, iOS, Windows, macOS, and Linux rows separate build, runtime, device, decoded-frame, and release status. Missing SDKs/runners/devices are recorded rather than inferred away. |
| P18 | DONE | `StreamHealthState` includes the required resolving, manifest, variant, segment, buffering, demuxing, decoding, playing, no-frame, network/auth/CORS/codec/protocol/backend/provider/geo/timeout states. `PlaybackDiagnostic` carries protocol, backend, stage, retryability, platform, timestamp, commit, app version, and safe message fields. Controller transitions and failure classification are tested. |
| P19 | IN PROGRESS | Existing HLS fixture, MIME/CORS/redirect/header/error tests and new MPEG-TS fixture generator are deterministic and authorized. Application codec-mismatch and target runtime fixtures remain incomplete. |
| P20 | IN PROGRESS | Detector, model, resolver, provider integration, health, diagnostic, credential-redaction, and unsupported-Web tests pass. Decoded-frame acceptance tests remain runtime-bound. |
| P21 | DONE WITH LIMITATION | Web local browser shell startup passed. Flutter doctor/device evidence records one Linux device, no Android SDK, no iOS/Windows/macOS runner, and incomplete Linux native dependencies. Native runtime/device smoke remains unverified. |
| P22 | IN PROGRESS | Fixture ffprobe and localhost transport timing were recorded only as fixture/tool observations. Application playback latency, CPU/GPU/memory, buffering, and battery metrics remain blocked by missing target decoded-frame runtime evidence. |
| P23 | DONE | README, feature parity, backend decision, Todo, migration status, AI-team status, evidence manifest, device smoke matrix, protocol matrix, fixture evidence, and platform evidence were reconciled. |
| P24 | DONE | This report is the final protocol-phase one-file audit. It records completed tasks, verification, changes, blockers, remaining actions, and final status. |

## 3. Changes made

| Area | Changes |
|---|---|
| Canonical media model | Added `ResolvedStream`, safe transport/auth metadata, stream capabilities, media container/codec models, provider protocol separation, security classifications, credential-bearing URI rejection, and origin-only diagnostic URI redaction. |
| Protocol detection | Added `StreamProtocol`, `StreamProtocolDetector`, M3U-vs-HLS distinction, actual M3U entry classification, HLS/MPEG-TS MIME/extension recognition, and special transport scheme detection. |
| Capability/backend resolution | Added `PlaybackCapabilities`, `PlaybackBackendSelection`, `PlaybackBackendSelector`, `PlaybackCapabilityResolver`, and `PlaybackBackendResolver`. The resolver is explicit about `VERIFIED`, `PARTIAL`, `NOT_VERIFIED`, and `UNSUPPORTED` outcomes. |
| Provider integration | M3U, Xtream, and bounded MAG/Stalker adapters now attach canonical stream metadata. M3U safe User-Agent/Referer metadata is forwarded to the resolved stream. media_kit consumes the canonical URI/headers when present and preserves legacy fallback behavior. |
| Playback diagnostics | Added the full stream-health taxonomy and `PlaybackDiagnostic`; extended `PlaybackState` and `PlaybackController` with health/diagnostic transitions and safe failure classification. |
| Fixtures | Added `scripts/generate_mpegts_fixture.sh` for a synthetic H.264/AAC direct MPEG-TS fixture. The existing HLS fixture and localhost server remain controlled and repository-owned. |
| Tests | Added protocol detector, credential redaction, provider/media separation, capability/backend, provider integration, health, diagnostics, Web unsupported, native unverified, and Web evidence-boundary tests. |
| Documentation | Added `docs/evidence/PLAYBACK_PROTOCOL_MATRIX.md`, official media_kit research, protocol fixture/platform/performance evidence, updated device smoke matrix, backend decision, README, feature parity matrix, Todo, migration status, AI-team status, and evidence manifest. |
| Security posture | No proxy, relay, credential forwarding, arbitrary IPTV fetch endpoint, or raw credential logging was introduced. A static scan found no widget-level URL protocol branches. |

## 4. Verification results

### 4.1 Final local gate

The final local gate passed after the protocol-aware implementation and documentation reconciliation:

```text
dart format lib test                         PASS; 59 files, 0 changed
flutter analyze                              PASS; no issues
flutter test                                 PASS; 91 tests
flutter build web --release                  PASS
repository automation validation              PASS; 5 workflow files valid
MIGRATION_STATUS.json                        PASS; jq validation
AI_TEAM_STATUS.json                          PASS; jq validation
EVIDENCE_MANIFEST.json                       PASS; jq validation
MPEG-TS fixture script syntax                PASS; bash -n
git diff --check                             PASS
```

The Web build is an artifact result, not a decoded-frame result. The local Web browser smoke subsequently rendered the Samo IPTV Player shell, Live TV navigation, catalogue search, provider-registration prompt, and the expected navigation destinations. No provider credentials or external playback action was attempted.

### 4.2 Protocol and fixture verification

| Evidence | Result | Exact boundary |
|---|---|---|
| Protocol model/detector/backend tests | PASS | Pure deterministic logic and safe metadata behavior; not media decode proof |
| M3U provider resolution | PASS | Per-entry HLS/MPEG-TS classification and safe transport metadata; no universal provider availability claim |
| Xtream provider resolution | PASS | Synthetic control-plane resolution to actual MPEG-TS media URL; no real credentials |
| MAG/Stalker provider resolution | PASS WITH LIMITATION | Synthetic bounded lab resolution; production portal compatibility remains false/unverified |
| HLS fixture | PASS | H.264/AAC playlist, segments, MIME, controlled CORS, parser and transport evidence; no new application frame |
| Direct MPEG-TS fixture | PASS | H.264/AAC MPEG-TS file, ffprobe validation, local `video/mp2t`, HTTP 200, 154,912 bytes; no application frame |
| Web MP4 baseline | VERIFIED BOUNDED | Prior controlled Web MP4 decoded-frame evidence remains limited to that exact fixture path |
| Web HLS | PARTIAL | Manifest/segment/transport evidence; application decoded frame not observed |
| Web RTSP/RTMP/RTP/UDP/SRT | UNSUPPORTED | Browser/platform transport boundary; no proxy or relay |
| Native HLS/MPEG-TS/special transports | NOT VERIFIED | No target-specific decoded-frame/device evidence in this environment |

### 4.3 Platform status

| Platform | Build | Runtime/startup | Protocol decoded frame | Device/runner | Release |
|---|---|---|---|---|---|
| Web | PASS; local Web release bundle | PASS; local shell startup | Controlled MP4 baseline only; HLS/MPEG-TS not verified; special transports unsupported | Chromium sandbox only | Development/test only |
| Android | Prior hosted artifact build PASS | NOT VERIFIED | No protocol-specific frame | Android SDK/device absent locally | Signing/release not verified |
| iOS | Prior hosted unsigned validation PASS | NOT VERIFIED | No protocol-specific frame | macOS runner/device unavailable locally | Signing/release not verified |
| Windows | Prior hosted artifact build PASS | NOT VERIFIED | No protocol-specific frame | Windows runner/device unavailable locally | Signing/release not verified |
| macOS | Prior hosted artifact build PASS | NOT VERIFIED | No protocol-specific frame | macOS runner/device unavailable locally | Signing/release not verified |
| Linux | Local native toolchain blocked; prior hosted build evidence preserved | Device enumerated, application not executed | MPEG-TS transport only; no application frame | clang/CMake/Ninja/GTK unavailable locally | Release not verified |

### 4.4 Final hosted deployment evidence
Only the final audit/Todo commit `71290127841d4adbd92de5eee78927a3faa3d257` was waited on and inspected for hosted feedback. Intermediate protocol pushes were not treated as workflow checkpoints.

| Workflow | Run ID | Result |
|---|---:|---|
| Flutter CI | [32270001222](https://github.com/SamoTech/samo-iptv-player/actions/runs/32270001222) | SUCCESS |
| Security | [32270001298](https://github.com/SamoTech/samo-iptv-player/actions/runs/32270001298) | SUCCESS |
| Flutter Build Matrix | [32270001318](https://github.com/SamoTech/samo-iptv-player/actions/runs/32270001318) | SUCCESS; Android APK/AAB, Web, Linux, Windows, macOS, unsigned iOS, hosted artifact/checksum validation |
| Vercel Flutter Web validation and health | [32270001323](https://github.com/SamoTech/samo-iptv-player/actions/runs/32270001323) | SUCCESS |
| Vercel deployment callback validation and health | [32270310552](https://github.com/SamoTech/samo-iptv-player/actions/runs/32270310552) | SUCCESS |

The prior final hosted checkpoint `d65a70f3eb8d273cafc1b804ebdacbb8bf4e500a` remains preserved as historical pre-protocol deployment evidence. The final protocol commit’s hosted green result verifies CI/build/security/Vercel contracts only; it does not promote application playback, decoded-frame, device, signing, or release status.


## 5. Exact blockers and remaining actions

| Blocker | Exact reason | Required next action |
|---|---|---|
| Application HLS decoded frame | HLS manifest, variant, segment, MIME, and transport evidence do not prove that the Samo application demuxed, decoded, and rendered a frame. | Run the actual application against an authorized controlled HLS fixture and capture provider resolution, manifest, variant, segments, demux, decoder initialization, and decoded-frame evidence. |
| Application MPEG-TS decoded frame | Direct MPEG-TS fixture and localhost transport passed, but no Flutter/media_kit application decoded frame was observed. | Run the application against the controlled MPEG-TS fixture on an available target and record a decoded frame before marking the row VERIFIED. |
| Native runtime/device evidence | The current sandbox lacks Android SDK, iOS/macOS/Windows runners/devices, and required Linux native development packages. | Execute target-specific runtime, device, lifecycle, video-surface, subtitle, recovery, and protocol smoke on authorized runners/devices. |
| media_kit per-protocol capability proof | Package/API evidence identifies the backend candidate, but target-specific runtime proof is incomplete for HLS, MPEG-TS, RTSP, RTMP, RTP, UDP, and SRT. | Produce target-specific decoded-frame or explicit unsupported evidence for each matrix row; do not promote package availability to support. |
| Protocol fixture completeness | HLS and MPEG-TS transport fixtures exist; codec-mismatch and full target-runtime fixture cases remain incomplete. | Add only deterministic authorized negative fixtures needed by the matrix, with sanitized logs and no generic proxy. |
| Application performance | Fixture/tool transport timing exists, but no application playback latency/resource measurement is valid without an observed frame. | Measure startup-to-frame, buffering, CPU/GPU/memory, and resource behavior per target after runtime access exists. |
| Existing migration parity | Prior migration rows still include native UX, storage reload, signing, release, and other boundaries. | Continue the dependency-ordered Todo list after this protocol phase; do not mark the overall migration complete. |

## 6. Final status

The protocol-aware playback architecture is **implemented and locally verified** through the model, detector, capability/backend, provider integration, diagnostics, deterministic fixture, test, documentation, and Web build gates. The overall migration remains **IN PROGRESS** because application decoded-frame evidence is not established for controlled HLS or direct MPEG-TS, native runtime/device evidence is unavailable, protocol-specific media_kit support is not fully verified, application performance is not measured, and signing/release acceptance is not complete.

The project makes the following explicit claims only:

1. Provider/control-plane protocols are separated from media protocols before backend selection.
2. M3U is not treated as HLS, and each resolved M3U entry is classified independently.
3. Web RTSP, RTMP, RTP, UDP, and SRT are explicit unsupported-platform outcomes, not generic playback failures.
4. The controlled Web MP4 baseline is bounded to the documented fixture evidence.
5. HLS and MPEG-TS transport/parser/fixture evidence is not promoted to decoded-frame success.
6. No real credentials, unauthorized services, arbitrary IPTV proxy, or open CORS relay was used.
7. No public production release or universal platform-support claim was made.

## References

[1]: https://github.com/media-kit/media-kit "media_kit repository and usage guidance"
[2]: https://developer.mozilla.org/en-US/docs/Web/Media/Guides/Formats "MDN media container and codec guidance"
[3]: https://developer.mozilla.org/en-US/docs/Web/HTTP/Guides/CORS "MDN CORS guidance"
[4]: https://developer.mozilla.org/en-US/docs/Web/Media/Guides/Formats/Containers "MDN media container guidance"
[5]: https://docs.flutter.dev/install/archive "Flutter SDK archive and release metadata"
[6]: https://docs.flutter.dev/install/manual "Flutter manual installation guidance"
[7]: https://docs.flutter.dev/platform-integration/linux/setup "Flutter Linux toolchain guidance"
[8]: https://ffmpeg.org/ffmpeg-formats.html "FFmpeg formats and MPEG-TS/HLS muxing guidance"
[9]: https://datatracker.ietf.org/doc/html/rfc8216 "RFC 8216 — HTTP Live Streaming"
[10]: https://github.com/SamoTech/samo-iptv-player "SamoTech IPTV Player repository"
