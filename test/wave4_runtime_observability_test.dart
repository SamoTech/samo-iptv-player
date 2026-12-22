import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:samo_iptv_player/application/application.dart';
import 'package:samo_iptv_player/domain/domain.dart' as domain;
import 'package:samo_iptv_player/domain/xtream_models.dart';
import 'package:samo_iptv_player/infrastructure/playback_session_base.dart';

final class _Surface implements PlaybackSurface {
  @override
  Object get nativeView => this;
}

final class _Engine
    implements PlaybackEngine, PlaybackRuntimeSource, PlaybackTrackEngine {
  final events = StreamController<PlaybackRuntimeEvent>.broadcast();

  @override
  Stream<PlaybackRuntimeEvent> get runtimeEvents => events.stream;

  @override
  Future<void> open(domain.ResolvedPlayback media) async {
    events.add(
      PlaybackRuntimeEvent(
        kind: PlaybackRuntimeEventKind.openCompleted,
        stage: StreamHealthState.connected,
      ),
    );
  }

  @override
  Future<void> play() async {}

  @override
  Future<void> pause() async {}

  @override
  Future<void> stop() async {}

  @override
  Future<void> seek(Duration position) async {}

  @override
  Future<void> setVolume(double volume) async {}

  @override
  Future<void> setFullscreen(bool fullscreen) async {}

  @override
  Future<void> setSubtitle(domain.Subtitle? subtitle) async {}

  @override
  Future<void> recover() async {}

  @override
  Future<void> onLifecycle(PlaybackLifecycle lifecycle) async {}

  @override
  Future<void> dispose() async => events.close();

  @override
  Future<void> selectAudioTrack(PlaybackTrack track) async {}

  @override
  Future<void> selectSubtitleTrack(PlaybackTrack track) async {}

  @override
  Future<void> selectVideoTrack(PlaybackTrack track) async {}
}

domain.ResolvedPlayback _media() => domain.ResolvedPlayback(
  providerId: 'provider-1',
  contentId: 'movie-1',
  stream: domain.Stream.create(
    id: 'stream-1',
    url: 'https://media.example.test/movie-1.mp4',
  ),
  itemType: 'movie',
);

void main() {
  test(
    'decoded-frame event propagates first-frame timestamp exactly',
    () async {
      final engine = _Engine();
      final session = PlaybackSession(
        engine: engine,
        surface: _Surface(),
        runtimeSource: engine,
        media: _media(),
      );
      await session.openAndPlay();
      final timestamp = DateTime.utc(2026, 8, 20, 4, 38, 53, 220459);
      engine.events.add(
        PlaybackRuntimeEvent(
          kind: PlaybackRuntimeEventKind.decodedFrame,
          stage: StreamHealthState.playing,
          width: 320,
          height: 180,
          frameBytes: 120,
          frameSequence: 1,
          timestampUtc: timestamp,
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(session.state.firstFrameAtUtc, timestamp);
      expect(session.state.decodedFrameCount, 1);
      await session.dispose();
    },
  );

  test('runtime safe map contains no source URL or credential fields', () {
    final event = PlaybackRuntimeEvent(
      kind: PlaybackRuntimeEventKind.error,
      stage: StreamHealthState.unknown,
      message: 'The media backend reported a playback error.',
      width: 320,
      height: 180,
    );
    final safe = event.toSafeMap();
    expect(safe.keys, isNot(contains('url')));
    expect(safe.keys, isNot(contains('password')));
    expect(safe.keys, isNot(contains('token')));
    expect(safe.keys, isNot(contains('Authorization')));
  });

  test('provider-returned account username and expiration remain typed', () {
    final account = AccountInfo(
      providerId: 'provider-1',
      username: 'fixture-user',
      status: 'Active',
      expiresAt: DateTime.now().toUtc().add(const Duration(days: 1)),
      isTrial: true,
    );
    expect(account.username, 'fixture-user');
    expect(account.expiration.status, SubscriptionStatus.expiringSoon);
    expect(account.isTrial, isTrue);
  });
}
