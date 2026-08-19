# Web HLS Backend Research

## Evidence-triggered decision boundary

The authoritative runtime specification says not to add hls.js immediately after an HLS failure. The first failing stage must be identified, and a Web-specific backend may be evaluated only if evidence establishes an exact media_kit Web gap and a browser-native or MSE/HLS implementation can play the same controlled fixture.

## Official hls.js findings

The official hls.js documentation states that hls.js is an HLS client built on HTML5 video and MediaSource Extensions. It transmuxes MPEG-2 TS and AAC/MP3 streams into ISO BMFF fragments and supports VOD/live playlists, MPEG-2 TS H.264/AAC paths, runtime error events, retries/recovery, and manifest/fragment event observations. It requires browser MediaSource support with baseline codecs, while native HLS is used where the browser’s video element supports it. All HLS resources require CORS permitting GET requests.

The official guidance recommends checking `Hls.isSupported()` before creating an HLS instance and binding it to an HTML video element; it also documents native-HLS fallback using `video.canPlayType(...)`. It cautions that a non-empty `canPlayType` result such as `maybe` does not guarantee that a particular HLS stream will decode, which matches the controlled Chromium probe in this task.

## Current controlled evidence

The Samo application/media_kit Web path reached the player surface, made one manifest request, made no segment request, and emitted a generic sanitized backend error. A detached native HTML video probe fetched the same manifest through CORS but returned Chromium `PipelineStatus::DEMUXER_ERROR_COULD_NOT_PARSE`, zero dimensions, no duration, and no time progression. This establishes a browser/media failure boundary but does not yet demonstrate hls.js/MSE success. Therefore no WebPlaybackBackend is claimed or added at this point.

## Dart/Flutter interop boundary

Dart 3.13’s official `dart:js_interop` documentation provides the supported JavaScript interoperability mechanism for Dart Web applications and browser APIs. Any future WebPlaybackBackend must remain behind PlaybackEngine, use a platform-specific implementation boundary, avoid browser APIs in widgets, and be verified with the same exact controlled fixture and decoded-frame evidence.

## References

[1]: https://github.com/video-dev/hls.js — Official hls.js repository, supported HLS containers/codecs, MSE/native support, CORS, and browser guidance.
[2]: https://github.com/video-dev/hls.js/blob/master/docs/API.md — Official hls.js API, runtime events, errors, recovery, and integration sequence.
[3]: https://dart.dev/interop/js-interop — Dart official JavaScript interoperability guidance.
[4]: https://api.flutter.dev/flutter/dart-js_interop/ — Flutter/Dart official `dart:js_interop` API reference.

## Flutter Web surface guidance

Dart’s official `package:web` migration guide recommends `package:web` plus `dart:js_interop` instead of deprecated `dart:html`, and recommends conditional imports using `dart.library.js_interop` for Web-specific implementations. Flutter’s official `HtmlElementView` documentation describes embedding an HTML `<video>` element in the Flutter widget hierarchy and registering a platform view outside `build` when custom element factories are required. This supports a Web-specific HTML video surface behind the playback abstraction while keeping protocol/backend selection outside widgets.

[5]: https://dart.dev/interop/js-interop/package-web — Official package:web migration and conditional-import guidance.
[6]: https://pub.dev/packages/web — Official Dart package:web description and JS-interop basis.
[7]: https://api.flutter.dev/flutter/widgets/HtmlElementView-class.html — Official Flutter HtmlElementView lifecycle and platform-view API.
[8]: https://docs.flutter.dev/platform-integration/web/web-content-in-flutter — Official Flutter Web HTML video embedding guidance.
