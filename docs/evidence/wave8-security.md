# Wave 8 Security and No-Fake-Acceptance Evidence

## Production boundary scans

The corrected scans passed the following production-source checks:

| Check | Result |
|---|---|
| UI/application URL-prefix protocol detection | `PASS_NO_UI_PROTOCOL_DETECTION` |
| Prohibited credential-forwarding/proxy/relay/SSRF identifiers in production Dart | `PASS_NO_PROHIBITED_IDENTIFIERS` |
| Credential-bearing URLs in production Dart | `PASS_PRODUCTION_NO_CREDENTIAL_OR_PLACEHOLDER_URL` |
| Placeholder URLs in production Dart | `PASS_PRODUCTION_NO_CREDENTIAL_OR_PLACEHOLDER_URL` |
| `git diff --check` | `PASS` |

The scan intentionally distinguishes production code from deterministic tests. Test fixtures contain credential-shaped URLs and `https://unresolved.invalid` specifically to verify redaction and rejection behavior. These matches are not provider credentials, are not reachable application data, and are not in production source.

## No-fake-acceptance boundary

Wave 8 does not claim first-real-IPTV acceptance from an APK, Flutter doctor, AVD definition, HTTP status, stream metadata, media initialization, screenshot, synthetic fixture, Web HLS, or virtual-sink bytes. The only new runtime observation is media_kit writing non-zero PCM to the explicitly named PulseAudio null sink; physical audio and real IPTV remain blocked.

No IPTV proxy, CORS relay, SSRF endpoint, arbitrary stream fetcher, credential-forwarding service, protocol-detection UI branch, speculative codec implementation, or random-provider probe was introduced.
