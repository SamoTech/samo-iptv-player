import 'package:media_kit/media_kit.dart';

import '../application/playback_contract.dart';
import '../core/failures.dart';
import '../domain/models.dart';

/// Native/Web media_kit adapter. Platform verification remains runner-specific.
final class MediaKitPlaybackEngine implements PlaybackEngine {
  MediaKitPlaybackEngine({Player? player}) : player = player ?? Player();

  final Player player;
  ResolvedPlayback? _currentMedia;
  bool _disposed = false;
  bool _fullscreen = false;

  @override
  Future<void> open(ResolvedPlayback media) async {
    _ensureUsable();
    final resolved = media.resolvedStream;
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
        (resolved?.uri ?? media.stream.url).toString(),
        httpHeaders: headers.isEmpty ? null : headers,
      ),
      play: false,
    );
  }

  @override
  Future<void> play() async {
    _ensureUsable();
    await player.play();
  }

  @override
  Future<void> pause() async {
    _ensureUsable();
    await player.pause();
  }

  @override
  Future<void> stop() async {
    _ensureUsable();
    await player.stop();
    _currentMedia = null;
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
    await player.dispose();
  }

  void _ensureUsable() {
    if (_disposed) {
      throw const PlaybackFailure('Playback engine is disposed.');
    }
  }

  bool get isFullscreen => _fullscreen;
}
