import '../core/failures.dart';
import '../domain/models.dart';

enum PlaybackStatus {
  idle,
  loading,
  playing,
  paused,
  buffering,
  stopped,
  error,
  disposed,
}

enum PlaybackLifecycle {
  foreground,
  background,
  interrupted,
  resumed,
  destroyed,
}

final class PlaybackState {
  const PlaybackState({
    required this.status,
    this.media,
    this.position = Duration.zero,
    this.duration,
    this.volume = 1,
    this.fullscreen = false,
    this.subtitle,
    this.error,
  });

  final PlaybackStatus status;
  final ResolvedPlayback? media;
  final Duration position;
  final Duration? duration;
  final double volume;
  final bool fullscreen;
  final Subtitle? subtitle;
  final AppFailure? error;

  PlaybackState copyWith({
    PlaybackStatus? status,
    ResolvedPlayback? media,
    Duration? position,
    Duration? duration,
    double? volume,
    bool? fullscreen,
    Subtitle? subtitle,
    AppFailure? error,
    bool clearMedia = false,
    bool clearDuration = false,
    bool clearSubtitle = false,
    bool clearError = false,
  }) => PlaybackState(
    status: status ?? this.status,
    media: clearMedia ? null : media ?? this.media,
    position: position ?? this.position,
    duration: clearDuration ? null : duration ?? this.duration,
    volume: volume ?? this.volume,
    fullscreen: fullscreen ?? this.fullscreen,
    subtitle: clearSubtitle ? null : subtitle ?? this.subtitle,
    error: clearError ? null : error ?? this.error,
  );
}

abstract interface class PlaybackSurface {
  Object get nativeView;
}

abstract interface class PlaybackEngine {
  Future<void> open(ResolvedPlayback media);
  Future<void> play();
  Future<void> pause();
  Future<void> stop();
  Future<void> seek(Duration position);
  Future<void> setVolume(double volume);
  Future<void> setFullscreen(bool fullscreen);
  Future<void> setSubtitle(Subtitle? subtitle);
  Future<void> recover();
  Future<void> onLifecycle(PlaybackLifecycle lifecycle);
  Future<void> dispose();
}

abstract interface class PlaybackHistorySink {
  Future<void> record(PlaybackState state);
}

final class PlaybackController {
  PlaybackController({required this.engine, this.onState, this.historySink});

  final PlaybackEngine engine;
  final void Function(PlaybackState state)? onState;
  final PlaybackHistorySink? historySink;
  PlaybackState _state = const PlaybackState(status: PlaybackStatus.idle);

  PlaybackState get state => _state;

  Future<void> open(ResolvedPlayback media) async {
    await _run(() async {
      _emit(
        _state.copyWith(
          status: PlaybackStatus.loading,
          media: media,
          clearError: true,
        ),
      );
      await engine.open(media);
      _emit(_state.copyWith(status: PlaybackStatus.playing));
    });
  }

  Future<void> play() async => _run(() async {
    _requireMedia();
    await engine.play();
    _emit(_state.copyWith(status: PlaybackStatus.playing, clearError: true));
  });

  Future<void> pause() async => _run(() async {
    _requireMedia();
    await engine.pause();
    _emit(_state.copyWith(status: PlaybackStatus.paused));
    await _persistHistory();
  });

  Future<void> stop() async => _run(() async {
    await _persistHistory();
    await engine.stop();
    _emit(
      _state.copyWith(
        status: PlaybackStatus.stopped,
        position: Duration.zero,
        clearMedia: true,
      ),
    );
  });

  Future<void> seek(Duration position) async => _run(() async {
    _requireMedia();
    if (position.isNegative) {
      throw const PlaybackFailure('Playback position cannot be negative.');
    }
    await engine.seek(position);
    _emit(_state.copyWith(position: position));
    await _persistHistory();
  });

  Future<void> setVolume(double volume) async => _run(() async {
    if (volume < 0 || volume > 1) {
      throw const PlaybackFailure('Playback volume must be between 0 and 1.');
    }
    await engine.setVolume(volume);
    _emit(_state.copyWith(volume: volume));
  });

  Future<void> setFullscreen(bool fullscreen) async => _run(() async {
    await engine.setFullscreen(fullscreen);
    _emit(_state.copyWith(fullscreen: fullscreen));
  });

  Future<void> setSubtitle(Subtitle? subtitle) async => _run(() async {
    await engine.setSubtitle(subtitle);
    _emit(
      subtitle == null
          ? _state.copyWith(clearSubtitle: true)
          : _state.copyWith(subtitle: subtitle),
    );
  });

  void setBuffering(bool buffering) => _emit(
    _state.copyWith(
      status: buffering ? PlaybackStatus.buffering : PlaybackStatus.playing,
    ),
  );

  Future<void> recover() async => _run(() async {
    _requireMedia();
    await engine.recover();
    _emit(_state.copyWith(status: PlaybackStatus.playing, clearError: true));
  });

  Future<void> lifecycle(PlaybackLifecycle lifecycle) async => _run(() async {
    await engine.onLifecycle(lifecycle);
    if (lifecycle == PlaybackLifecycle.destroyed) {
      _emit(_state.copyWith(status: PlaybackStatus.disposed, clearMedia: true));
    }
  });

  Future<void> dispose() async {
    if (_state.status == PlaybackStatus.disposed) return;
    await _persistHistory();
    await engine.dispose();
    _emit(_state.copyWith(status: PlaybackStatus.disposed, clearMedia: true));
  }

  void _requireMedia() {
    if (_state.media == null) {
      throw const PlaybackFailure('No provider-resolved media is open.');
    }
  }

  Future<void> _run(Future<void> Function() operation) async {
    if (_state.status == PlaybackStatus.disposed) {
      throw const PlaybackFailure('Playback controller is disposed.');
    }
    try {
      await operation();
    } on AppFailure catch (error) {
      _emit(_state.copyWith(status: PlaybackStatus.error, error: error));
      rethrow;
    } catch (error) {
      final failure = PlaybackFailure(error.toString());
      _emit(_state.copyWith(status: PlaybackStatus.error, error: failure));
      throw failure;
    }
  }

  Future<void> _persistHistory() async {
    final sink = historySink;
    if (sink == null || _state.media == null) return;
    await sink.record(_state);
  }

  void _emit(PlaybackState state) {
    _state = state;
    onState?.call(state);
  }
}
