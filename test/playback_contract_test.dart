import 'package:flutter_test/flutter_test.dart';
import 'package:samo_iptv_player/application/application.dart';
import 'package:samo_iptv_player/core/failures.dart';
import 'package:samo_iptv_player/domain/domain.dart' hide PlaybackState;

final class _FakeHistorySink implements PlaybackHistorySink {
  final records = <PlaybackState>[];

  @override
  Future<void> record(PlaybackState state) async => records.add(state);
}

final class _FakePlaybackEngine implements PlaybackEngine {
  ResolvedPlayback? opened;
  var disposed = false;
  var failOpen = false;

  @override
  Future<void> open(ResolvedPlayback media) async {
    if (failOpen) throw const PlaybackFailure('synthetic open failure');
    opened = media;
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
  Future<void> setSubtitle(Subtitle? subtitle) async {}

  @override
  Future<void> recover() async {}

  @override
  Future<void> onLifecycle(PlaybackLifecycle lifecycle) async {}

  @override
  Future<void> dispose() async => disposed = true;
}

void main() {
  final media = ResolvedPlayback(
    providerId: 'provider-1',
    contentId: 'channel-1',
    stream: Stream.create(
      id: 'stream-1',
      url: 'https://media.example.test/live.m3u8',
    ),
    itemType: 'movie',
  );

  test('controls provider-resolved media and exposes typed state', () async {
    final engine = _FakePlaybackEngine();
    final states = <PlaybackState>[];
    final controller = PlaybackController(engine: engine, onState: states.add);

    await controller.open(media);
    expect(controller.state.status, PlaybackStatus.loading);
    expect(controller.state.health, StreamHealthState.connected);
    expect(engine.opened, media);
    await controller.pause();
    await controller.seek(const Duration(minutes: 2));
    await controller.setVolume(.5);
    await controller.setFullscreen(true);
    await controller.setSubtitle(
      Subtitle(
        uri: Uri.parse('https://media.example.test/sub.vtt'),
        format: 'vtt',
      ),
    );
    controller.setBuffering(true);
    expect(controller.state.status, PlaybackStatus.buffering);
    controller.setBuffering(false);
    expect(controller.state.status, PlaybackStatus.loading);
    await controller.recover();
    expect(controller.state.status, PlaybackStatus.loading);
    expect(controller.state.position, const Duration(minutes: 2));
    expect(controller.state.volume, .5);
    expect(controller.state.fullscreen, isTrue);
    expect(controller.state.subtitle, isNotNull);
    expect(states, isNotEmpty);
  });

  test('persists typed playback history on pause and seek', () async {
    final engine = _FakePlaybackEngine();
    final sink = _FakeHistorySink();
    final controller = PlaybackController(engine: engine, historySink: sink);

    await controller.open(media);
    await controller.seek(const Duration(minutes: 5));
    await controller.pause();

    expect(sink.records, hasLength(2));
    expect(sink.records.last.position, const Duration(minutes: 5));
    expect(sink.records.last.media?.itemType, 'movie');
  });

  test('rejects controls without provider-resolved media and records engine failures', () async {
    final engine = _FakePlaybackEngine()..failOpen = true;
    final controller = PlaybackController(engine: engine);
    await expectLater(controller.play(), throwsA(isA<PlaybackFailure>()));
    await expectLater(controller.open(media), throwsA(isA<PlaybackFailure>()));
    expect(controller.state.status, PlaybackStatus.error);
  });

  test('stops and disposes idempotently, rejecting future controls', () async {
    final engine = _FakePlaybackEngine();
    final controller = PlaybackController(engine: engine);
    await controller.open(media);
    await controller.stop();
    expect(controller.state.status, PlaybackStatus.stopped);
    await controller.dispose();
    await controller.dispose();
    expect(engine.disposed, isTrue);
    expect(controller.state.status, PlaybackStatus.disposed);
    await expectLater(controller.play(), throwsA(isA<PlaybackFailure>()));
  });
}
