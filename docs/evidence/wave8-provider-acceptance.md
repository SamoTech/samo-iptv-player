# Wave 8 Provider and Application Acceptance Evidence

## Authorization decision

No authorized IPTV credentials, sanctioned internal Xtream server, approved real-stream fixture, or approved external test infrastructure was supplied for Wave 8. The repository therefore did not probe random public services, enumerate portals, guess credentials, use leaked credentials, brute-force endpoints, or fetch arbitrary streams. The existing Wave 5 synthetic Xtream server remains a regression fixture and is not promoted to real-provider acceptance.

## Real application UI result

The required path is:

> Add Provider → Connect → Server Information → Account → Expiration → Live → VOD → Series → EPG → Play

No target runtime with the actual application UI and no authorized provider session were available. Consequently, the following fields and paths were not fabricated or inferred:

| Acceptance area | Wave 8 result |
|---|---|
| Server hostname/port/protocol/timezone/time/status/version/message | `BLOCKED_EXTERNAL` |
| Account username/status/trial/created/expires/remaining/connections | `BLOCKED_EXTERNAL` |
| Capabilities and `NOT_AVAILABLE` handling | Existing typed models preserved; real provider not run |
| Live category/channel/EPG/play | `BLOCKED_EXTERNAL` |
| VOD category/movie/details/play | `BLOCKED_EXTERNAL` |
| Series/season/episode/play | `BLOCKED_EXTERNAL` |
| Provider persistence through actual UI | `BLOCKED_EXTERNAL` |
| Real HLS/MPEG-TS stream resolution | `BLOCKED_EXTERNAL` |

## Security boundary

No provider credentials were written to source, logs, screenshots, diagnostics, build artifacts, or hosted output. No IPTV proxy, CORS relay, SSRF endpoint, arbitrary stream fetcher, credential-forwarding path, or open relay was introduced. The absence of a provider is recorded as `NOT_PROVIDED`/`BLOCKED_EXTERNAL`, not hidden behind synthetic success.

## Required next action

The user must supply an authorized Xtream source or sanctioned real-stream fixture through an approved secure channel, and a legitimate target runtime must be available. The application UI acceptance path must then be run end-to-end and evidenced without substituting an isolated probe.
