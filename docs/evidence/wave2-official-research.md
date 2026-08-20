# Wave 2 Official Research Notes

## Sources reviewed

The official [media_kit repository](https://github.com/media-kit/media-kit) identifies media_kit as a cross-platform Flutter/Dart video and audio player project. Its repository metadata lists Android, iOS, Windows, macOS, Linux, Web, audio, video, and subtitle surfaces, but repository metadata alone is not runtime evidence.

The official [media_kit Player API reference](https://pub.dev/documentation/media_kit/latest/media_kit/Player-class.html) exposes `Player.state`, `Player.stream`, `Player.streams`, `open`, `play`, `pause`, `seek`, `screenshot`, `dispose`, and related methods. The API reference therefore supports inspecting the actual stream properties and lifecycle calls, but it does not by itself establish that every protocol, codec, track type, or platform path works in this application.

## Design consequences

Wave 2 must keep media_kit as the primary native backend and must not add a second backend before an evidence-backed gap is recorded. Runtime metadata and capability values must be populated from backend observations or explicitly classified as not verified. Backend API presence is not sufficient for a support claim.

The existing Web HLS path remains a separate, verified hls.js/MSE path. Its existing decoded-frame record is preserved and must not be weakened by generic media_kit abstractions. Web special protocols and direct Web MPEG-TS remain explicitly unsupported or no-backend unless new application-generated runtime evidence proves otherwise.

The current repository uses a backend-neutral `PlaybackEngine`, `PlaybackController`, `PlaybackRuntimeEvent`, and `PlaybackSession` composition root. Wave 2 should extend these seams rather than introduce a duplicate playback abstraction or move protocol/provider logic into widgets.

## References

[1]: https://github.com/media-kit/media-kit "Official media_kit repository"
[2]: https://pub.dev/documentation/media_kit/latest/media_kit/Player-class.html "Official media_kit Player API reference"
[3]: https://docs.flutter.dev/app-architecture/guide "Flutter app architecture guidance"
[4]: https://dart.dev/libraries/async/async-await "Dart asynchronous programming guidance"

## Additional API findings

The official media_kit `PlayerStream` source exposes `track`, `tracks`, `width`, `height`, and `subtitle` streams. The repository adapter can therefore observe backend-reported track inventories and dimensions, but it must map them into backend-neutral models and preserve unknown values rather than infer codecs or universal support.

The official hls.js API documentation defines a single categorized error event with network, media, key-system, mux/demux, and other error types, plus a fatal flag. It documents bounded fatal-media recovery through `recoverMediaError()` and warns that repeatedly restarting after fatal network errors can create a loading loop. The existing Web HLS engine currently emits sanitized fatal-error events; any Wave 2 recovery extension must remain bounded and must not weaken the verified 19-frame evidence.

[5]: https://github.com/media-kit/media-kit/blob/main/media_kit/lib/src/models/player_stream.dart "Official media_kit PlayerStream source"
[6]: https://github.com/video-dev/hls.js/blob/master/docs/API.md "Official hls.js API and recovery documentation"
