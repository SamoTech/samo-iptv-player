import 'dart:async';

import 'package:media_kit/media_kit.dart';
import 'package:media_kit/media_kit.dart' as media_kit;

import '../application/playback_contract.dart';
import '../application/playback_diagnostics.dart';
import '../application/playback_runtime.dart';
import '../application/playback_tracks.dart';
import '../core/failures.dart';
import '../domain/models.dart' hide Stream;

/// Native/Web media_kit adapter. Platform verification remains runner-specific.
///
/// The adapter emits sanitized runtime observations. It does not expose source
/// URLs or backend exception text and it never promotes an open call to a
/// decoded-frame result by itself.
final class MediaKitPlaybackEngine
    implements PlaybackEngine, PlaybackRuntimeSource, PlaybackTrackEngine {
  MediaKitPlaybackEngine({Player? player}) : player = player ?? Player() {
    _listenToRuntimeStreams();
  }

  final Player player;
  final StreamController<PlaybackRuntimeEvent> _runtimeEvents =
      StreamController<PlaybackRuntimeEvent>.broadcast();
  final List<StreamSubscription<Object?>> _subscriptions = [];
  ResolvedPlayback? _currentMedia;
  bool _disposed = false;
  bool _fullscreen = false;
  bool _playing = false;
  bool _decodedFrameObserved = false;
  bool _frameProbeInFlight = false;
  int _frameSequence = 0;
  int? _width;
  int? _height;
  Duration _position = Duration.zero;
  Duration? _duration;
  media_kit.Tracks? _availableTracks;

  @override
  Stream<PlaybackRuntimeEvent> get runtimeEvents => _runtimeEvents.stream;

  bool get hasDecodedFrame => _decodedFrameObserved;

  int get decodedFrameCount => _frameSequence;

  @override
  Future<void> open(ResolvedPlayback media) async {
    _ensureUsable();
    _decodedFrameObserved = false;
    _frameSequence = 0;
    _width = null;
    _height = null;
    _position = Duration.zero;
    _duration = null;
    _availableTracks = null;
    _emit(
      PlaybackRuntimeEvent(
        kind: PlaybackRuntimeEventKind.openRequested,
        stage: StreamHealthState.connecting,
      ),
    );
    final resolved = media.resolvedStream;
    final sourceUri = resolved?.uri ?? media.stream.url;
    if (sourceUri == null) {
      throw const PlaybackFailure(
        'Playback cannot open an unresolved provider stream.',
      );
    }
    final headers =
        resolved?.transport.safeHeaders ??
        <String, String>{
          if (media.stream.userAgent != null)
            'User-Agent': media.stream.userAgent!,
          if (media.stream.referer != null) 'Referer': media.stream.referer!,
        };
    _currentMedia = media;
    await player.open(
      Media(
        sourceUri.toString(),
        httpHeaders: headers.isEmpty ? null : headers,
      ),
      play: false,
    );
    _emit(
      PlaybackRuntimeEvent(
        kind: PlaybackRuntimeEventKind.openCompleted,
        stage: StreamHealthState.connected,
      ),
    );
  }

  @override
  Future<void> play() async {
    _ensureUsable();
    await player.play();
    _playing = true;
    _emit(
      PlaybackRuntimeEvent(
        kind: PlaybackRuntimeEventKind.playingChanged,
        stage: _currentStage,
      ),
    );
    unawaited(_probeForDecodedFrame());
  }

  @override
  Future<void> pause() async {
    _ensureUsable();
    await player.pause();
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
    await player.stop();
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
    await player.seek(position);
  }

  @override
  Future<void> setVolume(double volume) async {
    _ensureUsable();
    await player.setVolume(volume * 100);
  }

  @override
  Future<void> setFullscreen(bool fullscreen) async {
    _ensureUsable();
    // Fullscreen window/surface control belongs to the platform shell.
    _fullscreen = fullscreen;
  }

  @override
  Future<void> selectAudioTrack(PlaybackTrack track) async {
    _ensureUsable();
    final available = _availableTracks;
    final native = available?.audio
        .where((item) => item.id == track.id)
        .firstOrNull;
    if (native == null) {
      throw const PlaybackFailure('The requested audio track is unavailable.');
    }
    await player.setAudioTrack(native);
  }

  @override
  Future<void> selectSubtitleTrack(PlaybackTrack track) async {
    _ensureUsable();
    final available = _availableTracks;
    final native = available?.subtitle
        .where((item) => item.id == track.id)
        .firstOrNull;
    if (native == null) {
      throw const PlaybackFailure(
        'The requested subtitle track is unavailable.',
      );
    }
    await player.setSubtitleTrack(native);
  }

  @override
  Future<void> selectVideoTrack(PlaybackTrack track) async {
    _ensureUsable();
    final available = _availableTracks;
    final native = available?.video
        .where((item) => item.id == track.id)
        .firstOrNull;
    if (native == null) {
      throw const PlaybackFailure('The requested video track is unavailable.');
    }
    await player.setVideoTrack(native);
  }

  @override
  Future<void> setSubtitle(Subtitle? subtitle) async {
    _ensureUsable();
    await player.setSubtitleTrack(
      subtitle == null
          ? SubtitleTrack.no()
          : SubtitleTrack.uri(
              subtitle.uri.toString(),
              title: subtitle.language,
              language: subtitle.language,
            ),
    );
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
        await player.pause();
      case PlaybackLifecycle.resumed:
        if (_currentMedia != null) await player.play();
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
    _currentMedia = null;
    _availableTracks = null;
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    _subscriptions.clear();
    await player.dispose();
    await _runtimeEvents.close();
  }

  void _listenToRuntimeStreams() {
    _subscriptions.add(
      player.stream.tracks.listen((tracks) {
        _availableTracks = tracks;
        _emit(
          PlaybackRuntimeEvent(
            kind: PlaybackRuntimeEventKind.tracksUpdated,
            stage: _currentStage,
            tracks: _mapTracks(tracks),
          ),
        );
      }),
    );
    _subscriptions.add(
      player.stream.buffering.listen((buffering) {
        _emit(
          PlaybackRuntimeEvent(
            kind: buffering
                ? PlaybackRuntimeEventKind.bufferingStarted
                : PlaybackRuntimeEventKind.bufferingEnded,
            stage: buffering ? StreamHealthState.buffering : _currentStage,
            position: _position,
            duration: _duration,
          ),
        );
      }),
    );
    _subscriptions.add(
      player.stream.videoParams.listen((_) {
        _emit(
          PlaybackRuntimeEvent(
            kind: PlaybackRuntimeEventKind.videoParameters,
            stage: StreamHealthState.decoding,
            width: _width,
            height: _height,
          ),
        );
        unawaited(_probeForDecodedFrame());
      }),
    );
    _subscriptions.add(
      player.stream.audioParams.listen((_) {
        _emit(
          PlaybackRuntimeEvent(
            kind: PlaybackRuntimeEventKind.audioInitialized,
            stage: _currentStage,
          ),
        );
      }),
    );
    _subscriptions.add(
      player.stream.position.listen((position) {
        _position = position;
        _emit(
          PlaybackRuntimeEvent(
            kind: PlaybackRuntimeEventKind.position,
            stage: _currentStage,
            position: position,
            duration: _duration,
          ),
        );
        unawaited(_probeForDecodedFrame());
      }),
    );
    _subscriptions.add(
      player.stream.duration.listen((duration) {
        _duration = duration;
        _emit(
          PlaybackRuntimeEvent(
            kind: PlaybackRuntimeEventKind.position,
            stage: _currentStage,
            position: _position,
            duration: duration,
          ),
        );
      }),
    );
    _subscriptions.add(
      player.stream.playing.listen((playing) {
        _playing = playing;
        _emit(
          PlaybackRuntimeEvent(
            kind: PlaybackRuntimeEventKind.playingChanged,
            stage: _currentStage,
            position: _position,
            duration: _duration,
          ),
        );
        if (playing) unawaited(_probeForDecodedFrame());
      }),
    );
    _subscriptions.add(
      player.stream.width.listen((width) {
        _width = width;
        _emit(
          PlaybackRuntimeEvent(
            kind: PlaybackRuntimeEventKind.videoParameters,
            stage: StreamHealthState.decoding,
            width: width,
            height: _height,
          ),
        );
        unawaited(_probeForDecodedFrame());
      }),
    );
    _subscriptions.add(
      player.stream.height.listen((height) {
        _height = height;
        _emit(
          PlaybackRuntimeEvent(
            kind: PlaybackRuntimeEventKind.videoParameters,
            stage: StreamHealthState.decoding,
            width: _width,
            height: height,
          ),
        );
        unawaited(_probeForDecodedFrame());
      }),
    );
    _subscriptions.add(
      player.stream.completed.listen((completed) {
        if (!completed) return;
        _emit(
          PlaybackRuntimeEvent(
            kind: PlaybackRuntimeEventKind.completed,
            stage: _decodedFrameObserved
                ? StreamHealthState.playing
                : StreamHealthState.noFrame,
            position: _position,
            duration: _duration,
          ),
        );
      }),
    );
    _subscriptions.add(
      player.stream.error.listen((_) {
        _emit(
          PlaybackRuntimeEvent(
            kind: PlaybackRuntimeEventKind.error,
            stage: StreamHealthState.unknown,
            message: 'The media backend reported a playback error.',
          ),
        );
      }),
    );
  }

  Future<void> _probeForDecodedFrame() async {
    if (_disposed ||
        !_playing ||
        _frameProbeInFlight ||
        _currentMedia == null) {
      return;
    }
    final width = _width ?? player.state.width;
    final height = _height ?? player.state.height;
    if ((width ?? 0) <= 0 || (height ?? 0) <= 0) return;
    _frameProbeInFlight = true;
    try {
      final bytes = await player.screenshot(format: 'image/jpeg');
      if (bytes == null || bytes.isEmpty) return;
      _width = width;
      _height = height;
      _decodedFrameObserved = true;
      _frameSequence += 1;
      _emit(
        PlaybackRuntimeEvent(
          kind: PlaybackRuntimeEventKind.decodedFrame,
          stage: StreamHealthState.playing,
          position: _position,
          duration: _duration,
          width: width,
          height: height,
          frameBytes: bytes.length,
          frameSequence: _frameSequence,
        ),
      );
    } catch (_) {
      // Screenshot availability is a verification signal, not a reason to
      // expose raw backend errors or to claim that no decoder exists.
    } finally {
      _frameProbeInFlight = false;
    }
  }

  PlaybackTrackSet _mapTracks(media_kit.Tracks tracks) => PlaybackTrackSet(
    video: tracks.video
        .map(
          (track) => PlaybackTrack(
            id: track.id,
            kind: PlaybackTrackKind.video,
            label: track.title,
            language: track.language,
            codec: track.codec,
            width: track.w,
            height: track.h,
            frameRate: track.fps,
          ),
        )
        .toList(growable: false),
    audio: tracks.audio
        .map(
          (track) => PlaybackTrack(
            id: track.id,
            kind: PlaybackTrackKind.audio,
            label: track.title,
            language: track.language,
            codec: track.codec,
            channels: track.channelscount,
          ),
        )
        .toList(growable: false),
    subtitle: tracks.subtitle
        .map(
          (track) => PlaybackTrack(
            id: track.id,
            kind: PlaybackTrackKind.subtitle,
            label: track.title,
            language: track.language,
            codec: track.codec,
          ),
        )
        .toList(growable: false),
  );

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

  bool get isFullscreen => _fullscreen;
}
