# Security Baseline

## Verified controls in this milestone

| Boundary | Control | Evidence |
|---|---|---|
| Stream URLs | Canonical domain streams accept HTTP(S) only and reject credential-bearing userinfo; M3U/XMLTV source loaders have explicit scheme boundaries | Domain, M3U, XMLTV, and provider tests |
| Provider credentials | Domain `toString()` methods report presence/redaction rather than secret values | Domain tests |
| Provider sessions | Session `toString()` never exposes session IDs; provider generation guards reject stale results after switching | Provider tests |
| Diagnostics | `SafeLogger` redacts passwords, tokens, cookies, authorization, MAC addresses, resolved URLs, and query credentials before sink emission | `test/safe_logging_test.dart` |
| Persistence | The current storage contract contains provider metadata, libraries, history, and settings only; credentials and resolved URLs are not part of persisted records | Storage contract and tests |
| Protocol isolation | M3U, Xtream, MAG/Stalker, and XMLTV each have separate typed infrastructure boundaries; raw provider maps do not cross into canonical models | Adapter and translator tests |
| External services | No real IPTV credentials, unauthorized portals, or production provider endpoints were used | Repository review |

## Remaining security gate

The project still requires dependency review, secret scanning, CodeQL, SSRF/file/deep-link review, HTTP policy review, platform secure-storage adapters, Web security review, and CI permission hardening. Native platform signing and release credentials are not present in the current sandbox and must be reported by future workflows rather than fabricated.

## Secret handling rule

Passwords, tokens, cookies, MAC addresses, authorization headers, signed URLs, and resolved playback URLs must not be stored in ordinary persistence, emitted to logs, rendered in the UI, or committed to the repository. Provider-specific transport metadata is allowed only at the adapter/playback boundary and must be redacted before diagnostics.
