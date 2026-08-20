import 'dart:async' as async;
import 'dart:js_interop';
import 'dart:ui_web' as ui_web;

import 'package:web/web.dart' as web;

import '../application/playback_capabilities.dart';
import '../application/playback_contract.dart';
import '../application/playback_diagnostics.dart';
import '../application/playback_runtime.dart';
import '../core/failures.dart';
import '../domain/models.dart' as domain;
import 'playback_session_base.dart';

@JS('Hls')
extension type _HlsJs._(JSObject _) implements JSObject {
  external factory _HlsJs();
  external static bool isSupported();
  external void attachMedia(web.HTMLVideoElement media);
  external void loadSource(String source);
  external void destroy();
  external void on(String event, JSFunction callback);
}

final class WebPlaybackSurface implements PlaybackSurface {
  WebPlaybackSurface(this.video, this.viewType);

  final web.HTMLVideoElement video;
  final String viewType;

  @override
  Object get nativeView => video;
}

PlaybackSession createPlaybackSession(
  domain.ResolvedPlayback media, {
  PlaybackHistorySink? historySink,
  void Function(PlaybackState state)? onState,
  String platform = 'web',
  String commit = 'unknown',
  String appVersion = 'unknown',
}) {
  final video = web.HTMLVideoElement()
    ..controls = false
    ..muted = false
    ..playsInline = true
    ..style.width = '100%'
    ..style.height = '100%'
    ..style.objectFit = 'contain'
    ..setAttribute('aria-label', 'Playback video surface');
  final viewType =
      'samo-iptv-playback-${DateTime.now().microsecondsSinceEpoch}';
  ui_web.platformViewRegistry.registerViewFactory(
    viewType,
    (int _, {Object? params}) => video,
  );
  final resolved = media.resolvedStream;
  final selection = resolved == null
      ? null
      : const PlaybackBackendResolver().select(
          resolved,
          platform: PlaybackPlatform.web,
        );
  final engine = selection == null || selection.backend == PlaybackBackend.none
      ? WebUnavailablePlaybackEngine(
          message:
              selection?.reason ??
              'This Web playback request has no resolved media backend.',
        )
      : WebHlsPlaybackEngine(
          video: video,
          useHls: selection.backend == PlaybackBackend.webHls,
        );
  return PlaybackSession(
    engine: engine,
    surface: WebPlaybackSurface(video, viewType),
    runtimeSource: engine is PlaybackRuntimeSource
        ? engine as PlaybackRuntimeSource
        : null,
    media: media,
    historySink: historySink,
    onState: onState,
    platform: platform,
    commit: commit,
    appVersion: appVersion,
  );
}

final class WebHlsPlaybackEngine
    implements PlaybackEngine, PlaybackRuntimeSource {
  WebHlsPlaybackEngine({required this.video, required this.useHls}) {
    _listenToVideoEvents();
  }

  final web.HTMLVideoElement video;
  final bool useHls;
  final async.StreamController<PlaybackRuntimeEvent> _runtimeEvents =
      async.StreamController<PlaybackRuntimeEvent>.broadcast();
  final List<({String type, web.EventListener listener})> _listeners = [];
  _HlsJs? _hls;
  domain.ResolvedPlayback? _currentMedia;
  bool _disposed = false;
  bool _playing = false;
  bool _decodedFrameObserved = false;
  int _frameSequence = 0;
  int _frameCallbackHandle = 0;
  int? _width;
  int? _height;
  Duration _position = Duration.zero;
  Duration? _duration;

  @override
  async.Stream<PlaybackRuntimeEvent> get runtimeEvents => _runtimeEvents.stream;

  @override
  Future<void> open(domain.ResolvedPlayback media) async {
    _ensureUsable();
    _currentMedia = media;
    _decodedFrameObserved = false;
    _frameSequence = 0;
    _width = null;
    _height = null;
    _position = Duration.zero;
    _duration = null;
    _emit(
      PlaybackRuntimeEvent(
        kind: PlaybackRuntimeEventKind.openRequested,
        stage: StreamHealthState.connecting,
      ),
    );
    final sourceUri = media.resolvedStream?.uri ?? media.stream.url;
    if (sourceUri == null) {
      throw const PlaybackFailure(
        'Playback cannot open an unresolved provider stream.',
      );
    }
    final uri = sourceUri.toString();
    if (!useHls) {
      video.src = uri;
      video.load();
      _emit(
        PlaybackRuntimeEvent(
          kind: PlaybackRuntimeEventKind.openCompleted,
          stage: StreamHealthState.connected,
        ),
      );
      return;
    }
    if (!_HlsJs.isSupported()) {
      throw const PlaybackFailure(
        'Web HLS playback is unavailable on this browser.',
      );
    }
    _hls?.destroy();
    _hls = _HlsJs();
    _hls!.on(
      'hlsManifestLoading',
      () {
        _emit(
          PlaybackRuntimeEvent(
            kind: PlaybackRuntimeEventKind.manifestLoading,
            stage: StreamHealthState.manifestLoading,
          ),
        );
      }.toJS,
    );
    _hls!.on(
      'hlsManifestParsed',
      () {
        _emit(
          PlaybackRuntimeEvent(
            kind: PlaybackRuntimeEventKind.manifestParsed,
            stage: StreamHealthState.manifestParsed,
          ),
        );
      }.toJS,
    );
    _hls!.on(
      'hlsLevelLoaded',
      () {
        _emit(
          PlaybackRuntimeEvent(
            kind: PlaybackRuntimeEventKind.variantSelected,
            stage: StreamHealthState.variantSelected,
          ),
        );
      }.toJS,
    );
    _hls!.on(
      'hlsFragLoading',
      () {
        _emit(
          PlaybackRuntimeEvent(
            kind: PlaybackRuntimeEventKind.segmentLoading,
            stage: StreamHealthState.segmentLoading,
          ),
        );
      }.toJS,
    );
    _hls!.on(
      'hlsFragLoaded',
      () {
        _emit(
          PlaybackRuntimeEvent(
            kind: PlaybackRuntimeEventKind.demuxing,
            stage: StreamHealthState.demuxing,
          ),
        );
      }.toJS,
    );
    _hls!.on(
      'hlsError',
      (JSAny? _, JSAny? data) {
        final payload = data?.dartify();
        final fatal = payload is Map && payload['fatal'] == true;
        if (!fatal) return;
        _emit(
          PlaybackRuntimeEvent(
            kind: PlaybackRuntimeEventKind.error,
            stage: StreamHealthState.unknown,
            message: 'The Web HLS backend reported a fatal playback error.',
          ),
        );
      }.toJS,
    );
    _hls!.attachMedia(video);
    _hls!.loadSource(uri);
    _emit(
      PlaybackRuntimeEvent(
        kind: PlaybackRuntimeEventKind.openCompleted,
        stage: StreamHealthState.manifestLoading,
      ),
    );
  }

  @override
  Future<void> play() async {
    _ensureUsable();
    try {
      await video.play().toDart;
    } catch (_) {
      throw const PlaybackFailure(
        'The browser did not start Web HLS playback.',
      );
    }
    _playing = true;
    _emit(
      PlaybackRuntimeEvent(
        kind: PlaybackRuntimeEventKind.playingChanged,
        stage: StreamHealthState.buffering,
      ),
    );
    _requestFrameCallback();
  }

  @override
  Future<void> pause() async {
    _ensureUsable();
    video.pause();
    _playing = false;
    _emit(
      PlaybackRuntimeEvent(
        kind: PlaybackRuntimeEventKind.playingChanged,
        stage: _currentStage,
        position: _position,
        duration: _duration,
      ),
    );
  }

  @override
  Future<void> stop() async {
    _ensureUsable();
    video.pause();
    video.removeAttribute('src');
    video.load();
    _hls?.destroy();
    _hls = null;
    _playing = false;
    _currentMedia = null;
    _emit(
      PlaybackRuntimeEvent(
        kind: PlaybackRuntimeEventKind.stopped,
        stage: StreamHealthState.unknown,
      ),
    );
  }

  @override
  Future<void> seek(Duration position) async {
    _ensureUsable();
    if (position.isNegative) {
      throw const PlaybackFailure('Playback position cannot be negative.');
    }
    video.currentTime = position.inMilliseconds / 1000;
  }

  @override
  Future<void> setVolume(double volume) async {
    _ensureUsable();
    video.volume = volume;
  }

  @override
  Future<void> setFullscreen(bool fullscreen) async {
    _ensureUsable();
    if (fullscreen) {
      await video.requestFullscreen().toDart;
    } else {
      web.document.exitFullscreen();
    }
  }

  @override
  Future<void> setSubtitle(domain.Subtitle? subtitle) async {
    _ensureUsable();
    // Subtitle track wiring is intentionally deferred until the Web backend
    // has a verified subtitle surface. No credential-bearing URL is forwarded.
  }

  @override
  Future<void> recover() async {
    _ensureUsable();
    final media = _currentMedia;
    if (media == null) {
      throw const PlaybackFailure('No media is available for recovery.');
    }
    await open(media);
    await play();
  }

  @override
  Future<void> onLifecycle(PlaybackLifecycle lifecycle) async {
    _ensureUsable();
    switch (lifecycle) {
      case PlaybackLifecycle.background:
      case PlaybackLifecycle.interrupted:
        await pause();
      case PlaybackLifecycle.resumed:
        if (_currentMedia != null) await play();
      case PlaybackLifecycle.foreground:
        break;
      case PlaybackLifecycle.destroyed:
        await dispose();
    }
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _playing = false;
    if (_frameCallbackHandle != 0) {
      video.cancelVideoFrameCallback(_frameCallbackHandle);
      _frameCallbackHandle = 0;
    }
    for (final entry in _listeners) {
      video.removeEventListener(entry.type, entry.listener);
    }
    _listeners.clear();
    _hls?.destroy();
    _hls = null;
    video.pause();
    video.removeAttribute('src');
    video.load();
    _currentMedia = null;
    await _runtimeEvents.close();
  }

  void _listenToVideoEvents() {
    _addVideoListener('loadedmetadata', () {
      _width = video.videoWidth;
      _height = video.videoHeight;
      _duration = _safeDuration;
      _emit(
        PlaybackRuntimeEvent(
          kind: PlaybackRuntimeEventKind.videoParameters,
          stage: StreamHealthState.decoding,
          width: _width,
          height: _height,
          duration: _duration,
        ),
      );
    });
    _addVideoListener('canplay', () {
      _emit(
        PlaybackRuntimeEvent(
          kind: PlaybackRuntimeEventKind.bufferingEnded,
          stage: _currentStage,
          width: _width,
          height: _height,
          position: _position,
          duration: _duration,
        ),
      );
    });
    _addVideoListener('waiting', () {
      _emit(
        PlaybackRuntimeEvent(
          kind: PlaybackRuntimeEventKind.bufferingStarted,
          stage: StreamHealthState.buffering,
          position: _position,
          duration: _duration,
        ),
      );
    });
    _addVideoListener('timeupdate', () {
      _position = Duration(milliseconds: (video.currentTime * 1000).round());
      _duration = _safeDuration ?? _duration;
      _emit(
        PlaybackRuntimeEvent(
          kind: PlaybackRuntimeEventKind.position,
          stage: _currentStage,
          position: _position,
          duration: _duration,
        ),
      );
    });
    _addVideoListener('error', () {
      _emit(
        PlaybackRuntimeEvent(
          kind: PlaybackRuntimeEventKind.error,
          stage: StreamHealthState.unknown,
          message: 'The browser video surface reported a playback error.',
        ),
      );
    });
  }

  void _addVideoListener(String type, void Function() callback) {
    final listener = ((web.Event _) => callback()).toJS;
    _listeners.add((type: type, listener: listener));
    video.addEventListener(type, listener);
  }

  void _requestFrameCallback() {
    if (_disposed || !_playing) return;
    _frameCallbackHandle = video.requestVideoFrameCallback(
      (num _, JSAny? _) {
        if (_disposed || !_playing) return;
        final width = video.videoWidth;
        final height = video.videoHeight;
        if (width > 0 && height > 0) {
          _width = width;
          _height = height;
          _position = Duration(
            milliseconds: (video.currentTime * 1000).round(),
          );
          _duration = _safeDuration ?? _duration;
          _frameSequence += 1;
          _decodedFrameObserved = true;
          _emit(
            PlaybackRuntimeEvent(
              kind: PlaybackRuntimeEventKind.decodedFrame,
              stage: StreamHealthState.playing,
              position: _position,
              duration: _duration,
              width: width,
              height: height,
              frameSequence: _frameSequence,
            ),
          );
        }
        _requestFrameCallback();
      }.toJS,
    );
  }

  Duration? get _safeDuration {
    final duration = video.duration;
    return duration.isFinite && duration >= 0
        ? Duration(milliseconds: (duration * 1000).round())
        : null;
  }

  StreamHealthState get _currentStage {
    if (_decodedFrameObserved) return StreamHealthState.playing;
    if ((_width ?? 0) > 0 && (_height ?? 0) > 0) {
      return StreamHealthState.decoding;
    }
    return StreamHealthState.connected;
  }

  void _emit(PlaybackRuntimeEvent event) {
    if (!_runtimeEvents.isClosed) _runtimeEvents.add(event);
  }

  void _ensureUsable() {
    if (_disposed) {
      throw const PlaybackFailure('Playback engine is disposed.');
    }
  }
}

final class WebUnavailablePlaybackEngine implements PlaybackEngine {
  WebUnavailablePlaybackEngine({required this.message});

  final String message;

  Never _unavailable() => throw PlaybackFailure(message);

  @override
  Future<void> open(domain.ResolvedPlayback media) async => _unavailable();

  @override
  Future<void> play() async => _unavailable();

  @override
  Future<void> pause() async => _unavailable();

  @override
  Future<void> stop() async => _unavailable();

  @override
  Future<void> seek(Duration position) async => _unavailable();

  @override
  Future<void> setVolume(double volume) async => _unavailable();

  @override
  Future<void> setFullscreen(bool fullscreen) async => _unavailable();

  @override
  Future<void> setSubtitle(domain.Subtitle? subtitle) async => _unavailable();

  @override
  Future<void> recover() async => _unavailable();

  @override
  Future<void> onLifecycle(PlaybackLifecycle lifecycle) async {}

  @override
  Future<void> dispose() async {}
}
