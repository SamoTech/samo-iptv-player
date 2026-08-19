import 'package:flutter_test/flutter_test.dart';
import 'package:samo_iptv_player/application/application.dart';
import 'package:samo_iptv_player/core/failures.dart';
import 'package:samo_iptv_player/domain/domain.dart';

final class _FailingEngine implements PlaybackEngine {
  @override
  Future<void> open(ResolvedPlayback media) async =>
      throw const PlaybackFailure('synthetic backend failure');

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
  Future<void> dispose() async {}
}

void main() {
  test(
    'safe diagnostic serialization includes protocol stage and build context',
    () {
      final diagnostic = PlaybackDiagnostic(
        protocol: StreamProtocol.hls,
        backend: PlaybackBackend.mediaKit,
        stage: StreamHealthState.decoding,
        message: 'Decoder rejected the controlled fixture.',
        retryable: false,
        platform: 'web',
        commit: 'fixture-commit',
        appVersion: '0.1.0',
      );
      final safe = diagnostic.toSafeMap();

      expect(safe['protocol'], 'hls');
      expect(safe['backend'], 'mediaKit');
      expect(safe['stage'], 'decoding');
      expect(safe['platform'], 'web');
      expect(safe['commit'], 'fixture-commit');
    },
  );

  test(
    'controller exposes health transitions and classified safe failure',
    () async {
      final media = ResolvedPlayback(
        providerId: 'provider-1',
        contentId: 'channel-1',
        stream: Stream.create(
          id: 'stream-1',
          url: 'https://media.example.test/live.m3u8?token=secret',
        ),
        resolvedStream: ResolvedStream(
          uri: Uri.parse('https://media.example.test/live.m3u8?token=secret'),
          protocol: StreamProtocol.hls,
          mediaContainer: StreamContainer.hls,
          streamType: StreamType.live,
          providerIdentity: 'provider-1',
          contentIdentity: 'channel-1',
        ),
      );
      final controller = PlaybackController(
        engine: _FailingEngine(),
        platform: 'web',
        commit: 'test-commit',
        appVersion: '0.1.0',
      );

      controller.setStreamHealth(StreamHealthState.manifestLoading);
      expect(controller.state.health, StreamHealthState.manifestLoading);

      await expectLater(
        controller.open(media),
        throwsA(isA<PlaybackFailure>()),
      );
      expect(controller.state.status, PlaybackStatus.error);
      expect(controller.state.health, StreamHealthState.resolving);
      expect(controller.state.diagnostic?.protocol, StreamProtocol.hls);
      expect(controller.state.diagnostic?.platform, 'web');
      expect(controller.state.diagnostic?.message, 'synthetic backend failure');
      expect(
        controller.state.diagnostic?.toSafeMap().toString(),
        isNot(contains('secret')),
      );
    },
  );
}
