# Wave 7 Real Provider Evidence

## Authorization boundary

Wave 7 accepts only a user-authorized Xtream account, sanctioned internal IPTV test server, authorized real-stream fixture, or approved test infrastructure. The execution received no authorized credentials, sanctioned endpoint, or approved real-stream fixture. No random provider, scraped or leaked credential, credential guessing, brute force, provider enumeration, unauthorized portal, proxy, relay, or credential-bearing URL was used.

## Real application chain status

| Stage | Result | Reason |
|---|---|---|
| Authorized source | `NOT_PROVIDED` | No approved real IPTV source supplied |
| Connect/authenticate | `BLOCKED_EXTERNAL` | Requires authorized provider and target runtime |
| Server information | `BLOCKED_EXTERNAL` | No real provider response |
| Account information | `BLOCKED_EXTERNAL` | No authorized account |
| Expiration/capabilities | `BLOCKED_EXTERNAL` | No provider response; existing typed/deterministic model evidence is not real-provider evidence |
| Live TV UI | `BLOCKED_EXTERNAL` | No Android/real target and no authorized provider |
| VOD UI | `BLOCKED_EXTERNAL` | No Android/real target and no authorized provider |
| Series UI | `BLOCKED_EXTERNAL` | No Android/real target and no authorized provider |
| EPG/stream resolution | `BLOCKED_EXTERNAL` | No provider session |
| Real stream/video/audio | `BLOCKED_EXTERNAL` | No authorized target/provider path |

The existing Wave 5 synthetic Xtream result remains a regression baseline and is not repeated as a Wave 7 milestone. The Wave 7 objective is real IPTV video plus observable audio through the actual application UI.

## Exact prerequisite

Provide one of the following through an authorized channel: a user-authorized Xtream account, a sanctioned internal IPTV server, an authorized real-stream fixture, or approved test infrastructure. The target must also be a legitimate Android device/emulator/hosted runtime or another audio-capable target accepted by the specification. Credentials must never be entered into Git, logs, screenshots, artifacts, diagnostics, or GitHub Actions output.

## Status

W7-04 through W7-09 are `BLOCKED_EXTERNAL` or `NOT_PROVIDED`; no application code was changed to conceal the blocker.
