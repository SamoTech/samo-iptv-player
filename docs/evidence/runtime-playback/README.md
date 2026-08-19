# Runtime Playback Evidence

This directory contains immutable runtime evidence for the runtime-closure phase. Evidence files are named with the exact implementation commit, platform, protocol, and fixture, for example `hls-web-<commit>-controlled-hls.md`, `mpegts-linux-<commit>-controlled-mpegts.md`, or `hls-android-<commit>-controlled-hls.md`. A file must not be rewritten to strengthen a historical result; corrections require a new commit-specific evidence file or an explicit addendum.

Every runtime record must state the fixture identity, implementation commit, platform and device/runner, backend, start time, resolved-stream classification without secrets, backend selection, playback-open result, manifest/variant/segment observations where applicable, buffering/demux/decoder observations, dimensions or frame/timestamp progression, audio initialization when observable, playback/error state, result classification, and limitations. It must distinguish build, startup, transport, parse, backend-open, decoder, decoded-frame, device, performance, and release evidence.

`VERIFIED` requires the application itself to open the exact stream, demux it, initialize a decoder, and produce a decoded video frame. HTTP 200, bytes, manifest parsing, buffering, package documentation, compilation, or a valid fixture alone cannot promote a row to `VERIFIED`.

Runtime records must never contain passwords, tokens, cookies, authorization headers, signed URLs, credential-bearing URLs, or raw backend exceptions. Use origin-only or otherwise sanitized URI diagnostics.

## Planned evidence set

| Runtime target | Evidence file pattern | Acceptance boundary |
|---|---|---|
| Controlled HLS Web | `hls-web-<commit>-controlled-hls.md` | Application manifest → variant → segment → demux → decoder → decoded frame |
| Controlled MPEG-TS Web | `mpegts-web-<commit>-controlled-mpegts.md` | Application open → MPEG-TS demux → decoder → decoded frame |
| Controlled HLS Linux/native | `hls-linux-<commit>-controlled-hls.md` | Target application surface and decoded frame; only if Linux runner prerequisites are available |
| Controlled MPEG-TS Linux/native | `mpegts-linux-<commit>-controlled-mpegts.md` | Target application surface and decoded frame; only if Linux runner prerequisites are available |
| Android/iOS/Windows/macOS | `<protocol>-<platform>-<commit>-<fixture>.md` | Target-specific runtime/device/frame evidence; hosted compilation is insufficient |
| Negative runtime cases | `<case>-<platform>-<commit>-<fixture>.md` | Classified controller error and safe UX; no crash or secret leakage |

## Evidence status vocabulary

Use `VERIFIED`, `PARTIAL`, `NOT_VERIFIED`, `UNSUPPORTED`, or `BLOCKED_EXTERNAL`. Preserve the distinction between application-owned failures and environment/provider-owned blockers.
