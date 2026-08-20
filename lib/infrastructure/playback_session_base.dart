import 'dart:async';

import '../application/operation_control.dart';
import '../application/playback_contract.dart';
import '../application/playback_runtime.dart';
import '../application/playback_tracks.dart';
import '../core/failures.dart';
import '../domain/models.dart' hide PlaybackState;

enum PlaybackSessionStatus {
  idle,
  resolving,
  opening,
  buffering,
  playing,
  paused,
  seeking,
  stopping,
  stopped,
  error,
  recovering,
  disposed,
}

/// The single application-level owner of one playback lifecycle.
///
/// Provider and protocol decisions are completed before this class receives a
/// [ResolvedPlayback]. Presentation drives this owner and never routes a raw
/// URL to a backend.
final class PlaybackSession {
  PlaybackSession({
    required this.engine,
    required this.surface,
    required ResolvedPlayback media,
    this.runtimeSource,
    PlaybackHistorySink? historySink,
    this.onState,
    this.platform = 'unknown',
    this.commit = 'unknown',
    this.appVersion = 'unknown',
    this.recoveryPolicy = const PlaybackRecoveryPolicy(),
  }) {
    _media = media;
    controller = PlaybackController(
      engine: engine,
      historySink: historySink,
      runtimeSource: runtimeSource,
      platform: platform,
      commit: commit,
      appVersion: appVersion,
      onState: _handleControllerState,
    );
  }

  final PlaybackEngine engine;
  final PlaybackSurface surface;
  final PlaybackRuntimeSource? runtimeSource;
  late ResolvedPlayback _media;
  final void Function(PlaybackState state)? onState;
  late final PlaybackController controller;
  final String platform;
  final String commit;
  final String appVersion;
  final PlaybackRecoveryPolicy recoveryPolicy;

  Future<void> _tail = Future<void>.value();
  CancellationToken? _activeToken;
  var _generation = 0;
  var _disposed = false;
  var _status = PlaybackSessionStatus.idle;
  var _recoveryAttempts = 0;

  ResolvedPlayback get media => _media;
  PlaybackState get state => controller.state;
  PlaybackSessionStatus get status => _status;
  int get generation => _generation;
  bool get isDisposed => _disposed;

  Future<void> open() => _enqueue((token, generation) async {
    _setStatus(PlaybackSessionStatus.resolving);
    _recoveryAttempts = 0;
    await controller.open(media);
    _setStatus(PlaybackSessionStatus.opening);
    _check(token, generation);
  });

  Future<void> openAndPlay() => _enqueue((token, generation) async {
    _setStatus(PlaybackSessionStatus.resolving);
    _recoveryAttempts = 0;
    await controller.open(media);
    _setStatus(PlaybackSessionStatus.opening);
    _check(token, generation);
    await controller.play();
    _setStatus(PlaybackSessionStatus.opening);
    _check(token, generation);
  });

  Future<void> play() => _enqueue((token, generation) async {
    await controller.play();
    _check(token, generation);
  });

  Future<void> pause() => _enqueue((token, generation) async {
    await controller.pause();
    _setStatus(PlaybackSessionStatus.paused);
    _check(token, generation);
  });

  Future<void> resume() => play();

  Future<void> seek(Duration position) => _enqueue((token, generation) async {
    _setStatus(PlaybackSessionStatus.seeking);
    await controller.seek(position);
    _check(token, generation);
  });

  Future<void> stop() => _enqueue((token, generation) async {
    _setStatus(PlaybackSessionStatus.stopping);
    await controller.stop();
    _setStatus(PlaybackSessionStatus.stopped);
    _check(token, generation);
  });

  Future<void> retry({
    PlaybackRecoveryCategory reason = PlaybackRecoveryCategory.network,
  }) => recover(reason: reason);

  Future<void> recover({
    PlaybackRecoveryCategory reason = PlaybackRecoveryCategory.network,
  }) => _enqueue((token, generation) async {
    if (!recoveryPolicy.canRetry(reason, _recoveryAttempts)) {
      throw const PlaybackFailure(
        'Playback recovery is not allowed for this failure category or attempt limit.',
      );
    }
    _recoveryAttempts++;
    _setStatus(PlaybackSessionStatus.recovering);
    controller.setRecoveryAttempt(_recoveryAttempts);
    await controller.recover();
    _check(token, generation);
  });

  Future<void> switchStream(ResolvedPlayback nextMedia) {
    final generation = ++_generation;
    _media = nextMedia;
    _setStatus(PlaybackSessionStatus.resolving);
    return _enqueue((token, currentGeneration) async {
      if (controller.state.media != null) await controller.stop();
      if (!_isCurrent(token, currentGeneration)) return;
      await controller.open(nextMedia);
      _setStatus(PlaybackSessionStatus.opening);
      if (!_isCurrent(token, currentGeneration)) return;
      await controller.play();
      if (!_isCurrent(token, currentGeneration)) return;
      if (generation != _generation) return;
    });
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _generation++;
    _setStatus(PlaybackSessionStatus.disposed);
    _activeToken?.cancel();
    await _enqueue((_, _) async {
      await controller.dispose();
    });
  }

  Future<void> setVolume(double volume) => _enqueue((token, generation) async {
    await controller.setVolume(volume);
    _check(token, generation);
  });

  Future<void> setMute(bool muted) => _enqueue((token, generation) async {
    await controller.setMute(muted);
    _check(token, generation);
  });

  Future<void> selectAudioTrack(PlaybackTrack track) =>
      _enqueue((token, generation) async {
        await controller.selectAudioTrack(track);
        _check(token, generation);
      });

  Future<void> selectSubtitleTrack(PlaybackTrack track) =>
      _enqueue((token, generation) async {
        await controller.selectSubtitleTrack(track);
        _check(token, generation);
      });

  Future<void> selectVideoTrack(PlaybackTrack track) =>
      _enqueue((token, generation) async {
        await controller.selectVideoTrack(track);
        _check(token, generation);
      });

  Future<void> lifecycle(PlaybackLifecycle lifecycle) =>
      _enqueue((token, generation) async {
        await controller.lifecycle(lifecycle);
        _check(token, generation);
      });

  Future<void> _check(CancellationToken token, int generation) async {
    token.throwIfCancelled();
    if (!_isCurrent(token, generation)) {
      throw const OperationCancelledFailure();
    }
  }

  void _handleControllerState(PlaybackState state) {
    _status = switch (state.status) {
      PlaybackStatus.buffering => PlaybackSessionStatus.buffering,
      PlaybackStatus.playing => PlaybackSessionStatus.playing,
      PlaybackStatus.paused => PlaybackSessionStatus.paused,
      PlaybackStatus.stopped => PlaybackSessionStatus.stopped,
      PlaybackStatus.error => PlaybackSessionStatus.error,
      PlaybackStatus.disposed => PlaybackSessionStatus.disposed,
      PlaybackStatus.loading =>
        _status == PlaybackSessionStatus.resolving
            ? PlaybackSessionStatus.opening
            : _status,
      PlaybackStatus.idle => _status,
    };
    onState?.call(state);
  }

  void _setStatus(PlaybackSessionStatus status) {
    if (!_disposed || status == PlaybackSessionStatus.disposed) {
      _status = status;
    }
  }

  bool _isCurrent(CancellationToken token, int generation) =>
      !token.isCancelled && !_disposed && generation == _generation;

  Future<void> _enqueue(
    Future<void> Function(CancellationToken token, int generation) operation,
  ) {
    final completer = Completer<void>();
    final previous = _tail;
    final generation = _generation;
    final token = CancellationToken();
    _activeToken = token;

    Future<void> run() async {
      try {
        try {
          await previous;
        } catch (_) {
          // A failed operation must not permanently block later recovery or
          // channel-zap operations.
        }
        await operation(token, generation);
        if (!completer.isCompleted) completer.complete();
      } catch (error, stackTrace) {
        if (!completer.isCompleted) {
          completer.completeError(error, stackTrace);
        }
      } finally {
        if (identical(_activeToken, token)) _activeToken = null;
      }
    }

    unawaited(run());
    _tail = completer.future.catchError((_) {});
    return completer.future;
  }
}
