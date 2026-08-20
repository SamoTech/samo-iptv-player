# Wave 6 Performance and Platform Evidence

## Performance prerequisite

Wave 6 requires performance measurement only after functional real-target acceptance and requires profile-mode builds. Flutter’s official profiling guidance describes collecting runtime metrics through integration tests [1]. No debug-mode performance claim is made.

## Current status

| Measurement | Status | Reason |
|---|---|---|
| Startup | `BLOCKED_EXTERNAL` | No accepted target-runtime session for profile measurement |
| Server connection/authentication | `BLOCKED_EXTERNAL` | No authorized real provider |
| Catalogue load | `BLOCKED_EXTERNAL` for real provider | Synthetic/control-plane evidence is not the Wave 6 performance target |
| Time to first frame | `BLOCKED_EXTERNAL` for real target | Wave 5 synthetic Linux timestamp is a regression baseline, not profile evidence |
| Buffering/recovery | `BLOCKED_EXTERNAL` | Complete runtime recovery has not been observed |
| Channel zap | `BLOCKED_EXTERNAL` | No real UI target session |
| CPU/memory/GPU | `BLOCKED_EXTERNAL` | No profile-mode target/runtime measurement |
| Network throughput | `BLOCKED_EXTERNAL` | No authorized real-stream session |
| Audio startup | `BLOCKED_EXTERNAL` | No observable audio output |
| Sustained playback | `BLOCKED_EXTERNAL` | No real target/provider acceptance |

## Platform expansion

Only Linux desktop is attached. Its synthetic media runtime is already recorded in Wave 5. Android, Linux audio-capable runtime, Windows, macOS, iOS, and Web cannot be promoted from hosted build results or cross-platform inference. GitHub-hosted Build Matrix success remains build/artifact evidence; Flutter integration tests require a runtime device/emulator or a legitimate hosted device service [2].

## Codec expansion

No new codec implementation was added. The existing media_kit/libmpv backend remains the selected native engine. H.264/AAC MPEG-TS and prior bounded MP4/HLS fixture evidence are retained; H.265, MPEG-2, MP3, AC-3, E-AC-3, MP2, Opus, VP8, VP9, and AV1 remain `NOT_VERIFIED` until a target runtime demonstrates them or an explicit unsupported boundary is established.

## Diagnostics and persistence

Existing safe diagnostics expose server/account/expiration/provider/media protocol/container/backend/codec/resolution/FPS/tracks/buffer/decoded frames/first frame/recovery/platform fields while excluding credentials and credential-bearing URLs. Existing deterministic persistence tests cover provider-scoped state, reload-like hydration, secure cleanup contracts, favorites/history, and migrations. Wave 6 real-target close/reopen/hydrate/switch/delete evidence remains `BLOCKED_EXTERNAL` because no authorized target-runtime input exists.

## References

[1]: https://docs.flutter.dev/cookbook/testing/integration/profiling "Flutter official integration-test profiling guidance"
[2]: https://docs.flutter.dev/testing/integration-tests "Flutter official integration-test and device/emulator guidance"
