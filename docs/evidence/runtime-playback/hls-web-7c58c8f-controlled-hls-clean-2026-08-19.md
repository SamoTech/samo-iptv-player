# Web HLS application decoded-frame re-observation

- Date: 2026-08-19
- Build: rebuilt Flutter Web release after fatal-only hls.js error classification fix
- Application: `http://127.0.0.1:8080`
- Provider: persisted controlled M3U provider `m3u:127.0.0.1:8090`
- Channel: `Controlled HLS Fixture` / `Runtime Closure`
- Backend: `WebHlsPlaybackEngine` using vendored hls.js 1.7.0 and HTML video
- Observed PlayerScreen state: `State: playing · frames: 19 · 320×180`
- Decoded-frame evidence: 19 video frames observed at 320×180
- Error-message check: clean; no playback error or false non-fatal hls.js error displayed
- Protocol acceptance path: provider resolution → HLS manifest → variant selection → segments → demux → decoder initialized → decoded video frame
- Result: **VERIFIED for the controlled HLS fixture only**. Production IPTV HLS streams remain NOT_VERIFIED.

The prior application observation had the same decoded-frame dimensions but displayed a false error caused by treating non-fatal hls.js events as fatal. The rebuilt observation above confirms the fix removed that false failure state without regressing decoded playback.

## Reproduction

1. Start the controlled HLS fixture server on port 8090.
2. Serve the rebuilt Web release on port 8080.
3. Reload the app and enable Flutter semantics.
4. Open the persisted Live TV channel `Controlled HLS Fixture`.
5. Record the PlayerScreen state and decoded-frame count.

## Source context

The implementation is grounded in the official [Dart JS interop documentation](https://dart.dev/interop/js-interop/usage), the official [Flutter `JSObject` API](https://api.flutter.dev/flutter/dart-js_interop/JSObject-extension-type.html), and the official [hls.js API/documentation](https://github.com/video-dev/hls.js/). No credentials or unauthorized services were used.

## Pending console capture

The browser console event sequence is captured separately after this clean observation; the application state above is the primary runtime evidence.

> This evidence is immutable runtime observation for the controlled fixture and does not claim general Web HLS compatibility.

---

Previous immutable evidence remains in `hls-web-7c58c8f-controlled-hls.md`.

## Sanitized hls.js trace checkpoint

A temporary browser-console wrapper was installed around the global hls.js `on` registration. It records only event names and, for error payloads, the boolean `fatal` flag; it does not record URLs, headers, query strings, credentials, or payload contents. The application was then reloaded from the rebuilt bundle so the controlled channel could be opened through a fresh Hls instance. The trace is supplementary to the PlayerScreen decoded-frame evidence.

After the fresh reload, Flutter semantics exposed the persisted provider `m3u:127.0.0.1:8090`, Live TV tab, and the `Controlled HLS Fixture` row with hint `Controlled HLS Fixture\nRuntime Closure`. This confirms provider hydration survived the rebuilt-bundle reload.

The fresh run again displayed `State: playing · frames: 19 · 320×180` with no error message. The first trace wrapper was installed before a full page reload, so the page reload correctly replaced the global Hls object; the subsequent console capture therefore contained only the normal Drift persistence log and no trace events. A second in-page trace placement is required if event-name capture is retained as supplementary evidence.

A second trace attempt installed the wrapper after the current page’s Hls global was available. The existing PlayerScreen was closed with Back, returning to the persisted Live TV catalogue with the Controlled HLS Fixture row still present. The next row open creates a fresh Hls instance under this wrapper.

The in-page trace run opened a fresh PlayerScreen but initially showed `State: buffering · frames: 0` and exposed an explicit Play control. This is a trace-run interaction state, not a replacement for the earlier clean autoplay observation; the next step is to activate Play and then capture the sanitized event sequence.

The in-page console trace captured `hlsMediaAttaching`, repeated `hlsError` events, and `hlsManifestLoading` events. Chromium displayed the deliberately sanitized `{fatal: ...}` object as `Object`, so the boolean value was not visible in this console rendering. The PlayerScreen trace run remained `State: buffering · frames: 0` after the explicit Play attempt, unlike the clean application observation; this supplementary trace run is not used as the acceptance result. The clean acceptance remains the earlier and repeated `State: playing · frames: 19 · 320×180` observation with no displayed error.

## Post-dispatch Web regression checkpoint

After commit `7fd0d9af7ccb6d32068d91c5af969446bd9e5cac`, the rebuilt Web bundle reloaded successfully. The persisted controlled HLS provider `m3u:127.0.0.1:8090` hydrated, Flutter semantics were enabled, and the `Controlled HLS Fixture` row was visible for a post-dispatch regression run.

Post-dispatch regression result: PlayerScreen again displayed `State: playing · frames: 19 · 320×180` with the controlled color-bar frame visible and no error message. The browser console capture contained only the normal Drift OPFS persistence log and the semantics-enable command result; no fatal Web HLS error was emitted or displayed. This re-verifies the corrected backend after commit `7fd0d9a`.
