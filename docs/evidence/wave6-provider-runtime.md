# Wave 6 Provider Runtime Evidence

## Source authorization boundary

Wave 6 permits only user-authorized IPTV credentials, a sanctioned internal test server, an explicitly authorized test fixture, or a synthetic provider when real credentials are unavailable. No authorized real Xtream credentials, sanctioned remote server, or real-stream fixture was supplied for this execution. Random IPTV providers and unauthorized credentials were not probed.

The existing Wave 5 synthetic Xtream server and raw record remain the regression baseline:

- [`wave5-synthetic-xtream-native.json`](runtime/wave5-synthetic-xtream-native.json)
- [`wave5-runtime-closure.md`](wave5-runtime-closure.md)

They prove a local synthetic control-plane/native MPEG-TS slice, but the Wave 6 specification explicitly says not to repeat a synthetic-only milestone as the main objective and requires a real or authorized target chain for final acceptance.

## Required real-provider chain

| Required stage | Wave 6 result | Reason |
|---|---|---|
| Connect/authenticate | `BLOCKED_EXTERNAL` | No authorized provider source or Android/other target runtime |
| Server information | `BLOCKED_EXTERNAL` for real provider | No real source; synthetic mapping exists in Wave 5 evidence |
| Account information | `BLOCKED_EXTERNAL` for real provider | No authorized account; no credentials were logged or requested |
| Expiration and remaining days | `PARTIAL` | Typed model and deterministic states are covered by `test/wave6_expiration_test.dart`; provider-runtime state remains unavailable |
| Capabilities | `BLOCKED_EXTERNAL` for real provider | No provider response available |
| Live/VOD/Series catalogue | `BLOCKED_EXTERNAL` for real UI path | No authorized provider and no real target UI runtime |
| EPG | `BLOCKED_EXTERNAL` for real provider/UI path | No authorized provider source |
| Stream resolution | `BLOCKED_EXTERNAL` for real provider | No authorized stream URL |
| Playback | `BLOCKED_EXTERNAL` for real provider/target | No real stream or target device |

No credentials, tokens, cookies, authorization headers, or credential-bearing URLs were placed in source, logs, screenshots, artifacts, or GitHub output.

## Exact blockers

1. **Authorized provider not provided.** A real IPTV server/account is an external prerequisite.
2. **Android runtime unavailable.** The environment has no Android SDK, ADB, emulator, AVD, or physical Android device.
3. **Observable audio unavailable.** Linux has no `/dev/snd` device and PulseAudio connection is refused.
4. **Other native targets unavailable.** No macOS/iOS/Windows runtime is attached.

## Status

Wave 6 provider runtime tasks W6-04, W6-06, W6-07, and W6-08 remain `BLOCKED_EXTERNAL`. No workaround, random-provider probe, proxy, relay, or synthetic re-run was added.
