import 'dart:async' as async;

import 'package:flutter_test/flutter_test.dart';
import 'package:samo_iptv_player/application/application.dart';
import 'package:samo_iptv_player/domain/domain.dart' as domain;

final class _FakeEngine implements PlaybackEngine {
  @override
  Future<void> dispose() async {}

  @override
  Future<void> onLifecycle(PlaybackLifecycle lifecycle) async {}

  @override
  Future<void> open(domain.ResolvedPlayback media) async {}

  @override
  Future<void> pause() async {}

  @override
  Future<void> play() async {}

  @override
  Future<void> recover() async {}

  @override
  Future<void> seek(Duration position) async {}

  @override
  Future<void> setFullscreen(bool fullscreen) async {}

  @override
  Future<void> setSubtitle(domain.Subtitle? subtitle) async {}

  @override
  Future<void> setVolume(double volume) async {}

  @override
  Future<void> stop() async {}
}

final class _RuntimeSource implements PlaybackRuntimeSource {
  final events = async.StreamController<PlaybackRuntimeEvent>.broadcast();

  @override
  async.Stream<PlaybackRuntimeEvent> get runtimeEvents => events.stream;

  Future<void> emit(PlaybackRuntimeEvent event) async {
    events.add(event);
    await Future<void>.delayed(Duration.zero);
  }

  Future<void> dispose() => events.close();
}

final media = domain.ResolvedPlayback(
  providerId: 'fixture-provider',
  contentId: 'fixture-content',
  stream: domain.Stream.create(
    id: 'fixture-stream',
    url: 'http://127.0.0.1:8091/fixture.m3u8',
  ),
  itemType: 'live',
);

void main() {
  test(
    'runtime event serialization contains no source URL or credential fields',
    () {
      final event = PlaybackRuntimeEvent(
        kind: PlaybackRuntimeEventKind.decodedFrame,
        stage: StreamHealthState.playing,
        width: 320,
        height: 180,
        frameBytes: 2048,
        frameSequence: 1,
        position: const Duration(seconds: 1),
      );

      final safe = event.toSafeMap();
      expect(safe, isNot(contains('uri')));
      expect(safe, isNot(contains('url')));
      expect(safe, isNot(contains('password')));
      expect(safe['width'], 320);
      expect(safe['height'], 180);
    },
  );

  test(
    'controller remains loading until a decoded frame event arrives',
    () async {
      final source = _RuntimeSource();
      final controller = PlaybackController(
        engine: _FakeEngine(),
        runtimeSource: source,
        platform: 'test',
        commit: 'fixture-commit',
        appVersion: 'test-version',
      );

      await controller.open(media);
      await controller.play();
      expect(controller.state.status, PlaybackStatus.loading);
      expect(controller.state.health, StreamHealthState.connected);
      expect(controller.state.decodedFrameCount, 0);

      await source.emit(
        PlaybackRuntimeEvent(
          kind: PlaybackRuntimeEventKind.videoParameters,
          stage: StreamHealthState.decoding,
          width: 320,
          height: 180,
        ),
      );
      expect(controller.state.health, StreamHealthState.decoding);
      expect(controller.state.status, PlaybackStatus.loading);

      await source.emit(
        PlaybackRuntimeEvent(
          kind: PlaybackRuntimeEventKind.decodedFrame,
          stage: StreamHealthState.playing,
          width: 320,
          height: 180,
          frameBytes: 2048,
          frameSequence: 1,
          position: const Duration(seconds: 1),
        ),
      );
      expect(controller.state.status, PlaybackStatus.playing);
      expect(controller.state.health, StreamHealthState.playing);
      expect(controller.state.decodedFrameCount, 1);
      expect(controller.state.videoWidth, 320);
      expect(controller.state.videoHeight, 180);
      expect(controller.state.position, const Duration(seconds: 1));

      await controller.dispose();
      await source.dispose();
    },
  );

  test('buffering and sanitized backend errors remain classified', () async {
    final source = _RuntimeSource();
    final controller = PlaybackController(
      engine: _FakeEngine(),
      runtimeSource: source,
      platform: 'test',
      commit: 'fixture-commit',
      appVersion: 'test-version',
    );
    await controller.open(media);

    await source.emit(
      PlaybackRuntimeEvent(
        kind: PlaybackRuntimeEventKind.bufferingStarted,
        stage: StreamHealthState.buffering,
      ),
    );
    expect(controller.state.status, PlaybackStatus.buffering);
    expect(controller.state.health, StreamHealthState.buffering);

    await source.emit(
      PlaybackRuntimeEvent(
        kind: PlaybackRuntimeEventKind.error,
        stage: StreamHealthState.networkError,
        message: 'The media backend reported a playback error.',
      ),
    );
    expect(controller.state.status, PlaybackStatus.error);
    expect(controller.state.health, StreamHealthState.networkError);
    expect(controller.state.diagnostic?.message, isNot(contains('http://')));
    expect(controller.state.diagnostic?.toSafeMap(), isNot(contains('url')));

    await controller.dispose();
    await source.dispose();
  });
}
