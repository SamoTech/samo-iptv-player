# Tasks 55–56 Deterministic HLS Evidence

Date: 2026-08-19 UTC

## Scope

This evidence covers HLS discovery, parsing, MIME classification, transport status/error boundaries, and explicit provider User-Agent/Referer metadata. It does **not** claim HLS segment decode, browser HLS playback, native playback, or universal provider compatibility.

## Added or verified coverage

| Area | Result | Evidence |
|---|---|---|
| Pasted M3U vs M3U8 discovery | PASS | `test/smart_import_test.dart` |
| URL-shape M3U vs M3U8 discovery | PASS | `.m3u` and `.m3u8` URL proposals are classified deterministically |
| Master/media playlist classification | PASS | `test/hls_test.dart` |
| Relative/absolute playlist and segment URI resolution | PASS | `test/hls_test.dart` |
| Variant metadata, resolution, bandwidth, codecs, frame rate | PASS as parser metadata | `test/hls_test.dart` |
| Malformed input and configured limits | PASS | `test/hls_test.dart` |
| HLS manifest MIME classification | PASS | `classifyHlsContentType` and `hls_diagnostics_test.dart` |
| TS/fMP4/unknown MIME classification | PASS | `hls_diagnostics_test.dart` |
| 3xx/5xx HTTP transport boundary | PASS; mapped to provider network failure | `test/network_transports_test.dart` |
| Explicit User-Agent/Referer metadata | PASS; safe map preserves both | `test/provider_and_m3u_test.dart` |
| Credential-bearing stream URI rejection | PASS | Existing HLS parser and domain tests |

## Verification

```bash
/home/ubuntu/flutter/bin/dart format lib test
/home/ubuntu/flutter/bin/flutter test test/hls_test.dart test/hls_diagnostics_test.dart test/smart_import_test.dart test/provider_and_m3u_test.dart test/network_transports_test.dart
/home/ubuntu/flutter/bin/flutter test
```

Results:

- Targeted HLS/protocol tests: **32 passed**.
- Full Flutter suite: **79 passed**.
- No analyzer or decoded-frame claim is implied by these deterministic tests.

## Boundary and remaining work

The HTTP loader currently checks status and bounded body size but does not use response MIME as proof of HLS playback and does not introduce arbitrary provider-header forwarding at the playlist-fetch seam. Playback metadata can carry explicit User-Agent/Referer values through the existing safe transport map and media backend seam. Authorized fixture work must still verify CORS, redirect behavior, manifest/segment responses, codec/demux, and a decoded video frame separately for Web and native targets.
