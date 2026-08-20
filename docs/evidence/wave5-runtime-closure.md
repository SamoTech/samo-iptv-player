# Wave 5 Runtime Closure Evidence

## Scope and status

This artifact records the bounded Linux desktop runtime probe for Wave 5. It exercises the production Xtream adapter, a local synthetic Xtream HTTP server, the production stream-resolution path, and the native `media_kit/libmpv` playback engine. The source is synthetic and local; it is **not** an authorized real IPTV provider and therefore does not close the specification’s real-provider acceptance requirement.

The probe completed on **2026-08-20** on the available Linux desktop target. The exact machine-readable result is [`runtime/wave5-synthetic-xtream-native.json`](runtime/wave5-synthetic-xtream-native.json), SHA-256 `87d0600082e692e98da0b751a92c263136759c1220ae28037f5e52cec41d15db`.

## Verification command

The probe was built with:

```bash
/home/ubuntu/flutter/bin/dart format tool/wave5_xtream_native_probe.dart
/home/ubuntu/flutter/bin/flutter analyze tool/wave5_xtream_native_probe.dart
/home/ubuntu/flutter/bin/flutter build linux --release --target tool/wave5_xtream_native_probe.dart
```

The generated Flutter Linux bundle was copied before any CMake install step removed the build-directory bundle, then launched with:

```bash
export WAVE5_OUTPUT="$PWD/build/wave5-runtime/synthetic-xtream-native.json"
export WAVE5_TS_FIXTURE="$PWD/build/wave4-fixtures/synthetic-h264-aac.ts"
timeout 60s build/wave5-bundle/samo_iptv_player
jq empty build/wave5-runtime/synthetic-xtream-native.json
```

The run exited within the timeout, wrote valid JSON, and reported `disposed: true`. The probe now calls `exit(0)` after the final JSON write so the headless Dart VM terminates explicitly as documented by the Dart I/O API [1]. The generated Linux bundle and CMake staging approach follow Flutter’s Linux build guidance [2].

## Control-plane chain

The synthetic server returned authentication, server information, account information, expiration, capability metadata, catalogue data, EPG data, and a resolved live stream. The authenticated account was `wave5-user`, with `Active` status, one active connection, a two-connection maximum, and a UTC expiration 30 days after the probe start.

| Chain segment | Observed result |
|---|---|
| Synthetic Xtream server | Bound to loopback; `syntheticServer: true` |
| Authentication | `authenticated: true`; session identifier present |
| Server information | HTTP, loopback host, UTC timezone, `Active` status |
| Account information | Username, status, trial flag, active/max connections |
| Expiration | UTC `expiresAt` present |
| Capabilities | Account info, categories, EPG, expiration, live TV, movies, multiple connections, search, series, server info |
| Live categories | 1 |
| Live channels | 1 |
| VOD movies | 1 |
| Series | 1 |
| Seasons | 1 |
| Episodes | 1 |
| EPG programmes | 1 |

## Stream and native media chain

The selected synthetic live channel resolved through the production Xtream adapter to an MPEG-TS live stream. The origin recorded in the JSON is loopback-only and contains no real provider credentials. The native backend opened and played the stream, and the player exposed decoded video parameters and audio parameters.

| Runtime segment | Observed result |
|---|---|
| Stream protocol | `mpegTs` |
| Media container | `mpegTs` |
| Stream type | `live` |
| Backend | `media_kit/libmpv` |
| Open | `openCompleted: true` |
| Play | `playCompleted: true` |
| Video | 320×180, rotation 0, 16:9 aspect |
| Decoded frames | 40 screenshot-observed frames |
| First video frame | Timestamp present |
| Audio initialization | `audioInitialized: true`; mono, 48 kHz, `floatp` |
| First audio observation | Timestamp present |
| Controls | Pause, seek, resume, and stop all observed as successful |
| Buffering | `ended`, `started`, `ended` events observed |
| Disposal | `disposed: true` |

The probe also recorded two native diagnostics: `Could not open codec.` and `Could not open/initialize audio device -> no sound.` Despite those diagnostics, the same run exposed valid 320×180 decoded video frames and audio parameters, including an `audioInitialized` event. The audio-device diagnostic is consistent with the previously documented Linux environment blocker: no usable PulseAudio connection and no `/dev/snd` device. This evidence must not be presented as physical-audio playback proof.

## Acceptance interpretation

This artifact verifies a substantial **Linux synthetic control-plane plus native media-engine slice**. It does not prove a real IPTV provider path, physical audio output, Android runtime, iOS runtime, macOS runtime, Windows runtime, or Web-to-native equivalence. The remaining Wave 5 blockers are therefore explicit:

| Item | Status | Reason |
|---|---|---|
| Real authorized IPTV provider | `NOT_PROVIDED` | No authorized Xtream credentials were supplied |
| Android runtime | `BLOCKED_EXTERNAL` | Android SDK, ADB, and emulator unavailable |
| Audio output acceptance | `BLOCKED_EXTERNAL` | No audio device; PulseAudio refused connection and `/dev/snd` was absent |
| iOS, macOS, Windows runtime | `BLOCKED_EXTERNAL` | No legitimate target runtime available in this environment |
| Profile-mode performance measurements | `BLOCKED_EXTERNAL` | No real target runtime available |
| Subtitle rendering | `NOT_VERIFIED` | No Wave 5 target-runtime evidence collected |

Accordingly, the repository remains **Wave 5 in progress**. The synthetic probe is verified evidence and a regression artifact, but it cannot satisfy the specification’s final condition requiring at least one real target platform, a real stream, and verified audio acceptance.

## References

[1]: https://api.dart.dev/dart-io/ "Dart `dart:io` API documentation, including process exit behavior"
[2]: https://docs.flutter.dev/platform-integration/linux/building "Flutter official Linux build guidance"
[3]: https://docs.flutter.dev/testing/integration-tests "Flutter official integration-test and target-runtime guidance"
