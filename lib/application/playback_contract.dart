import 'dart:async';

import '../core/failures.dart';
import '../domain/models.dart';
import 'playback_diagnostics.dart';
import 'playback_runtime.dart';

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
    this.health = StreamHealthState.unknown,
    this.diagnostic,
    this.videoWidth,
    this.videoHeight,
    this.audioInitialized = false,
    this.decodedFrameCount = 0,
  });

  final PlaybackStatus status;
  final ResolvedPlayback? media;
  final Duration position;
  final Duration? duration;
  final double volume;
  final bool fullscreen;
  final Subtitle? subtitle;
  final AppFailure? error;
  final StreamHealthState health;
  final PlaybackDiagnostic? diagnostic;
  final int? videoWidth;
  final int? videoHeight;
  final bool audioInitialized;
  final int decodedFrameCount;

  PlaybackState copyWith({
    PlaybackStatus? status,
    ResolvedPlayback? media,
    Duration? position,
    Duration? duration,
    double? volume,
    bool? fullscreen,
    Subtitle? subtitle,
    AppFailure? error,
    StreamHealthState? health,
    PlaybackDiagnostic? diagnostic,
    int? videoWidth,
    int? videoHeight,
    bool? audioInitialized,
    int? decodedFrameCount,
    bool clearMedia = false,
    bool clearDuration = false,
    bool clearSubtitle = false,
    bool clearError = false,
    bool clearDiagnostic = false,
  }) => PlaybackState(
    status: status ?? this.status,
    media: clearMedia ? null : media ?? this.media,
    position: position ?? this.position,
    duration: clearDuration ? null : duration ?? this.duration,
    volume: volume ?? this.volume,
    fullscreen: fullscreen ?? this.fullscreen,
    subtitle: clearSubtitle ? null : subtitle ?? this.subtitle,
    error: clearError ? null : error ?? this.error,
    health: health ?? this.health,
    diagnostic: clearDiagnostic ? null : diagnostic ?? this.diagnostic,
    videoWidth: videoWidth ?? this.videoWidth,
    videoHeight: videoHeight ?? this.videoHeight,
    audioInitialized: audioInitialized ?? this.audioInitialized,
    decodedFrameCount: decodedFrameCount ?? this.decodedFrameCount,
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
  PlaybackController({
    required this.engine,
    this.onState,
    this.historySink,
    this.platform = 'unknown',
    this.commit = 'unknown',
    this.appVersion = 'unknown',
    PlaybackRuntimeSource? runtimeSource,
  }) {
    _runtimeSubscription = runtimeSource?.runtimeEvents.listen(
      _handleRuntimeEvent,
    );
  }

  final PlaybackEngine engine;
  final void Function(PlaybackState state)? onState;
  final PlaybackHistorySink? historySink;
  final String platform;
  final String commit;
  final String appVersion;
  StreamSubscription<PlaybackRuntimeEvent>? _runtimeSubscription;
  PlaybackState _state = const PlaybackState(status: PlaybackStatus.idle);

  PlaybackState get state => _state;

  Future<void> open(ResolvedPlayback media) async {
    await _run(() async {
      _emit(
        _state.copyWith(
          status: PlaybackStatus.loading,
          media: media,
          health: StreamHealthState.resolving,
          clearError: true,
          clearDiagnostic: true,
        ),
      );
      await engine.open(media);
      _emit(
        _state.copyWith(
          status: PlaybackStatus.loading,
          health: StreamHealthState.connected,
        ),
      );
    });
  }

  Future<void> play() async => _run(() async {
    _requireMedia();
    await engine.play();
    _emit(
      _state.copyWith(
        status: _state.decodedFrameCount > 0
            ? PlaybackStatus.playing
            : PlaybackStatus.loading,
        health: _state.decodedFrameCount > 0
            ? StreamHealthState.playing
            : StreamHealthState.connected,
        clearError: true,
      ),
    );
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

  void setStreamHealth(StreamHealthState health) =>
      _emit(_state.copyWith(health: health));

  void setDiagnostic(PlaybackDiagnostic diagnostic) =>
      _emit(_state.copyWith(diagnostic: diagnostic, health: diagnostic.stage));

  void setBuffering(bool buffering) => _emit(
    _state.copyWith(
      status: buffering
          ? PlaybackStatus.buffering
          : _state.decodedFrameCount > 0
          ? PlaybackStatus.playing
          : PlaybackStatus.loading,
      health: buffering
          ? StreamHealthState.buffering
          : _state.decodedFrameCount > 0
          ? StreamHealthState.playing
          : StreamHealthState.connected,
    ),
  );

  Future<void> recover() async => _run(() async {
    _requireMedia();
    await engine.recover();
    _emit(
      _state.copyWith(
        status: _state.decodedFrameCount > 0
            ? PlaybackStatus.playing
            : PlaybackStatus.loading,
        health: _state.decodedFrameCount > 0
            ? StreamHealthState.playing
            : StreamHealthState.connected,
        clearError: true,
      ),
    );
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
    await _runtimeSubscription?.cancel();
    _runtimeSubscription = null;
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
      final diagnostic = PlaybackDiagnostic.fromFailure(
        error: error,
        stage: _state.health,
        protocol: _state.media?.resolvedStream?.protocol,
        platform: platform,
        commit: commit,
        appVersion: appVersion,
      );
      _emit(
        _state.copyWith(
          status: PlaybackStatus.error,
          error: error,
          diagnostic: diagnostic,
        ),
      );
      rethrow;
    } catch (error) {
      final failure = PlaybackFailure('The playback operation failed.');
      final diagnostic = PlaybackDiagnostic.fromFailure(
        error: failure,
        stage: _state.health,
        protocol: _state.media?.resolvedStream?.protocol,
        platform: platform,
        commit: commit,
        appVersion: appVersion,
      );
      _emit(
        _state.copyWith(
          status: PlaybackStatus.error,
          error: failure,
          diagnostic: diagnostic,
        ),
      );
      throw failure;
    }
  }

  void _handleRuntimeEvent(PlaybackRuntimeEvent event) {
    if (_state.status == PlaybackStatus.disposed) return;
    var next = _state.copyWith(
      health: event.stage,
      position: event.position,
      duration: event.duration,
      videoWidth: event.width,
      videoHeight: event.height,
    );
    switch (event.kind) {
      case PlaybackRuntimeEventKind.decodedFrame:
        next = next.copyWith(
          status: PlaybackStatus.playing,
          health: StreamHealthState.playing,
          decodedFrameCount:
              event.frameSequence ?? (_state.decodedFrameCount + 1),
        );
      case PlaybackRuntimeEventKind.bufferingStarted:
        next = next.copyWith(
          status: PlaybackStatus.buffering,
          health: StreamHealthState.buffering,
        );
      case PlaybackRuntimeEventKind.bufferingEnded:
        next = next.copyWith(
          status: _state.decodedFrameCount > 0
              ? PlaybackStatus.playing
              : PlaybackStatus.loading,
          health: _state.decodedFrameCount > 0
              ? StreamHealthState.playing
              : StreamHealthState.connected,
        );
      case PlaybackRuntimeEventKind.audioInitialized:
        next = next.copyWith(audioInitialized: true);
      case PlaybackRuntimeEventKind.error:
        final failure = PlaybackFailure(
          event.message ?? 'The media backend reported a playback error.',
        );
        next = next.copyWith(
          status: PlaybackStatus.error,
          health: event.stage,
          error: failure,
          diagnostic: PlaybackDiagnostic.fromFailure(
            error: failure,
            stage: event.stage,
            protocol: _state.media?.resolvedStream?.protocol,
            platform: platform,
            commit: commit,
            appVersion: appVersion,
          ),
        );
      case PlaybackRuntimeEventKind.openRequested:
      case PlaybackRuntimeEventKind.openCompleted:
      case PlaybackRuntimeEventKind.manifestLoading:
      case PlaybackRuntimeEventKind.manifestParsed:
      case PlaybackRuntimeEventKind.variantSelected:
      case PlaybackRuntimeEventKind.segmentLoading:
      case PlaybackRuntimeEventKind.demuxing:
      case PlaybackRuntimeEventKind.videoParameters:
      case PlaybackRuntimeEventKind.position:
      case PlaybackRuntimeEventKind.playingChanged:
      case PlaybackRuntimeEventKind.completed:
      case PlaybackRuntimeEventKind.stopped:
        break;
    }
    _emit(next);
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
