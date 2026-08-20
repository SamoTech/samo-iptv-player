# Wave 7 Recovery Evidence

## Required runtime sequence

Wave 7 requires a controlled transient network interruption demonstrating:

```text
PLAYING → BUFFERING → RECOVERING → PLAYING
```

The evidence must record buffer duration, recovery count, and recovery latency. It must also prove that 401, 403, invalid credentials, unsupported protocol, unsupported codec, and malformed media are not retried.

## Current result

| Requirement | Result | Evidence |
|---|---|---|
| Buffering observation | `PARTIAL` | Existing synthetic baseline observed buffering events only |
| Complete recovery transition | `NOT_VERIFIED` | No legitimate target/provider session for controlled interruption |
| Buffer duration/count/latency | `NOT_VERIFIED` for Wave 7 | Existing typed fields/contracts are not target timing evidence |
| Non-transient retry refusal | Deterministic contract baseline | Existing policy refuses authentication, unsupported, codec, backend, provider, manifest, and decoder categories |
| Real application recovery | `BLOCKED_EXTERNAL` | No real UI target/provider path |

No proxy, relay, fallback backend, or synthetic-only rerun was added to manufacture recovery evidence.

## Required next action

On a legitimate target and authorized stream, interrupt the network transiently, record the exact state sequence and timings, then verify non-transient failures are not retried.
