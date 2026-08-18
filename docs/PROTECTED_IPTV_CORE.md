# Protected IPTV Core

## Protected components

The following areas are protected from simplification or deletion until the parity and release gates pass:

| Area | Protected behavior | Required evidence for changes |
|---|---|---|
| `lib/domain/` | Canonical immutable provider, content, stream, EPG, library, and playback models | Domain tests and comparison with original contracts |
| `lib/application/` | Provider ports, use cases, lifecycle, capability discovery, playback coordination | Unit tests, stale-result tests, architecture review |
| Provider adapters | M3U/M3U8, Xtream, MAG/Stalker, XMLTV protocol-specific interpretation | Synthetic fixtures, malformed-input tests, security review |
| Stream resolution | Provider-owned URL/request construction and transport metadata | URL validation, no secret logging, resolution tests |
| Provider sessions | Authentication, tokens, MAC identity, expiry, logout, switching cleanup | Session lifecycle and redaction tests |
| Credential boundary | Secure storage contracts and cleanup | Canary tests proving secrets do not reach logs/database/UI |
| Persistence contracts | Provider metadata, favorites, history, settings, EPG mappings, migrations | Migration, transaction, rollback, deletion tests |
| Playback | `PlaybackController`, `PlaybackEngine`, state, error, recovery, lifecycle | State-machine and controlled-media tests |
| Security logging | Sanitization before logging and safe diagnostic fields | Canary, static analysis, CodeQL/security workflow |
| Synthetic lab | Deterministic M3U, Xtream, MAG/Stalker, XMLTV, EPG, media fixtures | Repeatable local/CI execution |

## Forbidden changes

No change may downgrade M3U to a generic playlist, Xtream to a login-only flow, MAG to an unsupported placeholder, EPG to static fake data, playback to MP4-only behavior, or provider architecture to one generic HTTP client. Production code must not contain hardcoded IPTV channels or fake provider responses.

## Change record

A protected-core change must record the task, files, dependencies, risk, tests, security review, architecture review, original-behavior comparison, and remaining limitations in the corresponding handoff and decision records.
