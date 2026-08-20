# Wave 6 Buffering and Recovery Evidence

## Required state sequence

Wave 6 requires a controlled interruption that demonstrates:

```text
PLAYING → BUFFERING → RECOVERING → PLAYING
```

The evidence must record buffer duration, recovery count, recovery latency, and refusal to retry non-transient failures such as 401, 403, invalid credentials, unsupported protocol, unsupported codec, and malformed media.

## Current evidence

| Requirement | Result | Evidence/boundary |
|---|---|---|
| Synthetic buffering observation | `PARTIAL` | Wave 5 JSON records `ended → started → ended` buffering events |
| Complete recovery transition | `NOT_VERIFIED` | No controlled interruption produced `RECOVERING` on an available real target |
| Buffer duration | `NOT_VERIFIED` for Wave 6 target | Existing typed buffer fields/tests are contract evidence only |
| Recovery count/latency | `NOT_VERIFIED` | No target runtime measurement |
| Transient retry policy | Deterministic contract coverage exists | `PlaybackRecoveryPolicy` permits network/timeout/segment within the attempt bound |
| Non-transient retry refusal | Deterministic contract coverage exists | Codec, backend, authentication, unsupported, provider, manifest, and decoder categories refuse retry |
| Real Live/VOD/Series recovery | `BLOCKED_EXTERNAL` | No authorized provider and target UI runtime |

No retry, proxy, relay, or fallback backend was added to manufacture recovery evidence. The existing media_kit/libmpv backend and typed recovery policy are retained.

## Required next action

On a legitimate target and authorized/sanctioned stream, introduce a controlled transient interruption, capture the exact state sequence and timing, then verify that non-transient failures are not retried. Do not promote the existing buffering-only observation to full recovery acceptance.

## References

[1]: https://pub.dev/documentation/media_kit/latest/ "Official media_kit buffering/player-state API documentation"
[2]: https://docs.flutter.dev/testing/integration-tests "Flutter official integration-test guidance"
