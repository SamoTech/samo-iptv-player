# Wave 8 Recovery Evidence

The repository’s typed playback recovery policy and generation-safe session contracts remain preserved and covered by deterministic tests. Wave 8 did not add a duplicate recovery layer because no real target/provider session exposed a runtime gap that could be implemented honestly.

## Required runtime transition

The acceptance transition is:

```text
PLAYING → BUFFERING → RECOVERING → PLAYING
```

It must be caused by a controlled transient interruption and must record buffer duration, recovery count, latency, resumed playback, and absence of stale frame/audio/callbacks. Permanent failures such as 401/403, invalid credentials, unsupported protocol/codec, and malformed media must not be retried as transient interruptions.

## Wave 8 result

No Android device/emulator, authorized IPTV source, or physical/approved real-stream target was available. The Linux synthetic baseline records buffering and disposal but does not contain a controlled real interruption followed by a recovery transition. The AVD could not boot because `/dev/kvm` is unavailable. Therefore complete runtime recovery is **NOT_VERIFIED / BLOCKED_EXTERNAL**.

## Next action

After an authorized target/provider is supplied, run the real application UI path, interrupt the stream in a controlled transient manner, collect the transition and latency fields, and separately exercise permanent-failure refusal. No Wave 8 acceptance claim is based on the existing synthetic buffering observation.
