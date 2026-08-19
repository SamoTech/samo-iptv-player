# HLS Platform Matrix

This matrix intentionally separates build support, runtime opening, decoded-frame evidence, and physical-device verification. Web MP4 evidence is not transferred to HLS or native claims.

| Platform | Backend | Browser/OS | Fixture | Manifest | HTTP | CORS | Codec | Segments | Decoded frame | Result | Evidence | Known limitation |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Web | media_kit Web | Chromium in controlled local HTTP server | Same-origin MP4 | N/A | PASS | N/A | PASS | PASS | PASS | WEB MP4 VERIFIED | `docs/evidence/task43-browser-findings.md` | Not HLS |
| Web | media_kit Web | Chromium in controlled local HTTP server | iptv-org HLS sample | Reached player route | Endpoint-dependent | Endpoint-dependent | NOT TESTED | Buffering/unknown | No frame at sampled checkpoint | BLOCKED/UNRESOLVED HLS | `docs/evidence/task43-browser-findings.md` | External endpoint may be geo-blocked or backend/browser-incompatible |
| Web | media_kit Web | Chromium | Authorized controlled HLS fixture | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | No authorized decoded HLS fixture completed | Required for Web HLS acceptance |
| Android | media_kit native | Android physical device | Authorized HLS fixture | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | NATIVE NOT VERIFIED | `docs/evidence/DEVICE_SMOKE_MATRIX.md` | No device/runtime session in current environment |
| iOS | media_kit native | iOS physical device | Authorized HLS fixture | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | NATIVE NOT VERIFIED | `docs/evidence/DEVICE_SMOKE_MATRIX.md` | No Apple device/runtime session in current environment |
| Windows | media_kit native | Windows device | Authorized HLS fixture | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | NATIVE NOT VERIFIED | `docs/evidence/DEVICE_SMOKE_MATRIX.md` | Hosted build is not runtime evidence |
| macOS | media_kit native | macOS device | Authorized HLS fixture | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | NATIVE NOT VERIFIED | `docs/evidence/DEVICE_SMOKE_MATRIX.md` | Hosted build is not runtime evidence |
| Linux | media_kit native | Linux device | Authorized HLS fixture | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | NOT TESTED | NATIVE NOT VERIFIED | `docs/evidence/DEVICE_SMOKE_MATRIX.md` | Hosted build is not runtime evidence |

## Interpretation

The only positive decoded-frame result in the current evidence is the controlled same-origin Web MP4 fixture. HLS remains open. Native HLS remains not verified. A future successful HLS fixture must record browser/OS, manifest and segment response metadata, CORS/headers, codec, backend, and decoded-frame observation before any platform claim is upgraded.
