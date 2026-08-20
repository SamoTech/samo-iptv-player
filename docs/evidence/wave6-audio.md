# Wave 6 Audio Evidence

## Acceptance requirement

Wave 6 requires audio codec/channels/sample rate, initialization, **actual observable audio output**, volume, mute, and audio-track selection. Audio metadata alone is explicitly insufficient.

## Current evidence

| Item | Result | Evidence/boundary |
|---|---|---|
| Linux synthetic AAC fixture | Audio initialization event observed | Wave 5 raw JSON reports `audioInitialized: true`, `floatp`, mono, one channel, 48 kHz |
| Linux physical audio output | `BLOCKED_EXTERNAL` | `/dev/snd` is absent; PulseAudio connection is refused; no PipeWire CLI or ALSA `aplay` is available |
| Android audio | `BLOCKED_EXTERNAL` | No Android SDK, emulator, device, or target runtime |
| Actual output observation | Not verified | No observable speaker/headphone/approved virtual-sink event |
| Volume/mute | Not verified on a real target | Existing control contracts/tests are not physical-output evidence |
| Audio-track selection | Not verified on a real target | Existing backend-neutral track contracts are not target-output evidence |
| Additional codecs | Not tested | No target/provider runtime available |

The Wave 5 diagnostic `Could not open/initialize audio device -> no sound.` is retained and not suppressed. The synthetic `audioInitialized` event proves that the application exposed audio parameters during the local native run, but it does not close Wave 6 actual-audio acceptance.

## Required next action

Run the real application on an authorized Android or other audio-capable target with a legitimate/sanctioned stream, observe actual output, then record codec, channels, sample rate, initialization, output, volume, mute, and track selection. Do not mark `RUNTIME_VERIFIED` from metadata alone.

## References

[1]: https://pub.dev/documentation/media_kit/latest/ "Official media_kit audio and track API documentation"
[2]: https://docs.flutter.dev/testing/integration-tests "Flutter official target-runtime integration testing guidance"
