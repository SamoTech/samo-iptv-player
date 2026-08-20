# Wave 7 Audio Evidence

## Requirement

Wave 7 requires actual audio output on a legitimate target, with codec, channels, sample rate, initialization, output, volume, mute, and track selection recorded. `audioInitialized = true` alone is explicitly not acceptance.

## Current result

| Item | Result | Evidence |
|---|---|---|
| Synthetic AAC initialization | Prior observation only | Wave 6/Wave 5 synthetic JSON exposed audio parameters and initialization event |
| Actual audio output | `BLOCKED_EXTERNAL` | `/dev/snd` absent; PulseAudio connection refused; no approved virtual sink |
| Android audio | `BLOCKED_EXTERNAL` | No Android SDK/emulator/device |
| Codec/channels/sample rate on real target | `BLOCKED_EXTERNAL` | No real stream or target |
| Volume/mute/track selection on real target | `BLOCKED_EXTERNAL` | No real application playback session |

The previous diagnostic `Could not open/initialize audio device -> no sound.` remains evidence of the physical-audio boundary. No metadata-only audio result is promoted.

## Required next action

On an authorized target/provider, observe actual speaker/headphone/approved virtual-sink output and record the complete audio fields. Do not claim acceptance from backend metadata or initialization events.
