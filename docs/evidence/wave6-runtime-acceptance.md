# Wave 6 Runtime Acceptance Summary

**Status:** `IN_PROGRESS` — real-target acceptance remains `BLOCKED_EXTERNAL`

## Required chain

Wave 6 requires a legitimate target device/runtime, a real or authorized IPTV source, authentication, server/account/expiration, catalogue and EPG, real stream, media protocol, media engine, demux, codec, decoded frame, audio initialization, actual observable audio output, controls, buffering, recovery, disposal, and at least one real application UI path through Live TV, VOD, or Series.

## Current result

| Stage | Wave 6 result |
|---|---|
| Target runtime | `BLOCKED_EXTERNAL` — only Linux desktop; no Android SDK/ADB/emulator/AVD/device; no other native target |
| Authorized provider | `NOT_PROVIDED` — no authorized credentials, sanctioned server, or real fixture |
| Server/account/catalogue/EPG | `BLOCKED_EXTERNAL` for real chain; Wave 5 synthetic record preserved as baseline |
| Expiration | Deterministic model states covered by 5 new tests; provider-runtime state remains pending |
| Live/VOD/Series UI | `BLOCKED_EXTERNAL` |
| Native HLS | `BLOCKED_EXTERNAL`; Web HLS is not native proof |
| Direct MPEG-TS | Wave 5 Linux synthetic path is `RUNTIME_VERIFIED` as regression baseline; real target/provider reproduction pending |
| Decoded video | Existing synthetic baselines only; no Wave 6 real target |
| Actual audio output | `BLOCKED_EXTERNAL`; no audio device/observable sink |
| Controls/disposal | Existing deterministic and synthetic baseline evidence; real target pending |
| Buffering | Synthetic events observed; complete recovery not verified |
| Recovery | `NOT_VERIFIED` — required `PLAYING → BUFFERING → RECOVERING → PLAYING` not observed |
| Subtitles | `NOT_VERIFIED` — no rendered fixture observation |
| Persistence | Deterministic contracts exist; real target close/reopen/hydrate/switch/delete pending |
| Performance | `BLOCKED_EXTERNAL` — no profile-mode target |
| Security | Local boundary checks pass; no proxy/relay/credential forwarding added |

## Local verification

The post-change local gate passed formatting, analyzer, **135 tests** (the original 130 plus five justified expiration tests), Web release build, Linux release build, JSON validation, workflow validation, artifact validation, security/placeholder scans, UI protocol-logic boundary scan, and `git diff --check`.

Local quality and build success are not promoted to target runtime, device, audio, or release acceptance. The final hosted gate is still pending for the final Wave 6 checkpoint.

## Exact blockers

The target environment evidence is in [`wave6-runtime-environment.md`](wave6-runtime-environment.md). The authorized-provider result is in [`wave6-provider-runtime.md`](wave6-provider-runtime.md). Audio and recovery boundaries are in [`wave6-audio.md`](wave6-audio.md) and [`wave6-recovery.md`](wave6-recovery.md). No random provider or unauthorized credential was probed.
