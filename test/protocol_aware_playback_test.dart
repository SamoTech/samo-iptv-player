import 'package:flutter_test/flutter_test.dart';
import 'package:samo_iptv_player/application/application.dart';
import 'package:samo_iptv_player/domain/domain.dart';

void main() {
  const detector = StreamProtocolDetector();
  const resolver = PlaybackBackendResolver();

  ResolvedStream resolved(
    Uri uri,
    StreamProtocol protocol, {
    StreamSecurityClassification security =
        StreamSecurityClassification.localFixture,
  }) => ResolvedStream(
    uri: uri,
    protocol: protocol,
    mediaContainer: protocol == StreamProtocol.hls
        ? StreamContainer.hls
        : protocol == StreamProtocol.mpegTs
        ? StreamContainer.mpegTs
        : StreamContainer.unknown,
    streamType: StreamType.live,
    providerIdentity: 'provider-1',
    contentIdentity: 'content-1',
    security: security,
  );

  test('detects actual entry protocol without treating M3U as HLS', () {
    final playlist = detector.detect(
      Uri.parse('https://example.test/channels.m3u'),
    );
    final hls = detector.detect(
      Uri.parse('https://example.test/live/channel.m3u8'),
    );
    final ts = detector.detect(
      Uri.parse('http://example.test/live/channel.ts'),
    );

    expect(playlist.protocol, StreamProtocol.m3u);
    expect(hls.protocol, StreamProtocol.hls);
    expect(hls.container, StreamContainer.hls);
    expect(ts.protocol, StreamProtocol.mpegTs);
    expect(ts.container, StreamContainer.mpegTs);
  });

  test('classifies special media transports by URI scheme', () {
    expect(
      detector.detect(Uri.parse('rtsp://camera.test/live')).protocol,
      StreamProtocol.rtsp,
    );
    expect(
      detector.detect(Uri.parse('rtmp://media.test/live')).protocol,
      StreamProtocol.rtmp,
    );
    expect(
      detector.detect(Uri.parse('rtp://239.0.0.1:5004')).protocol,
      StreamProtocol.rtp,
    );
    expect(
      detector.detect(Uri.parse('udp://239.0.0.1:5004')).protocol,
      StreamProtocol.udp,
    );
    expect(
      detector.detect(Uri.parse('srt://media.test:9000')).protocol,
      StreamProtocol.srt,
    );
  });

  test('keeps credential-bearing URI data out of the canonical model', () {
    final stream = resolved(
      Uri.parse('https://media.test/live.m3u8?token=secret-value#fragment'),
      StreamProtocol.hls,
    );

    expect(stream.redactedUri.toString(), 'https://media.test');
    expect(stream.toString(), isNot(contains('secret-value')));
    expect(
      () => resolved(
        Uri.parse('https://user:password@media.test/live'),
        StreamProtocol.https,
      ),
      throwsArgumentError,
    );
  });

  test('resolves provider protocol separately from media protocol', () {
    const streamResolver = ResolvedStreamResolver();
    final stream = Stream.create(
      id: 'stream-1',
      url: 'https://media.test/live/channel.m3u8',
      userAgent: 'fixture-agent',
      referer: 'https://provider.test/',
    );
    final result = streamResolver.resolve(
      providerId: 'provider-1',
      contentId: 'channel-1',
      stream: stream,
      streamType: StreamType.live,
      providerType: ProviderType.xtream,
    );

    expect(result.protocol, StreamProtocol.hls);
    expect(result.transport.safeHeaders['User-Agent'], 'fixture-agent');
    expect(result.transport.safeHeaders['Referer'], 'https://provider.test/');
    expect(
      streamResolver.providerProtocol(ProviderType.xtream),
      ProviderProtocol.xtream,
    );
  });

  test('returns explicit Web unavailability for native-only transports', () {
    final selection = resolver.select(
      resolved(Uri.parse('rtsp://camera.test/live'), StreamProtocol.rtsp),
      platform: PlaybackPlatform.web,
    );

    expect(selection.backend, PlaybackBackend.none);
    expect(selection.status, PlaybackCapabilityStatus.unsupported);
    expect(selection.reason, contains('unavailable'));
  });

  test(
    'limits Web VERIFIED status to the controlled local MP4 evidence path',
    () {
      final selection = resolver.select(
        ResolvedStream(
          uri: Uri.parse('http://fixture.test/fixture.mp4'),
          protocol: StreamProtocol.http,
          mediaContainer: StreamContainer.mp4,
          streamType: StreamType.vod,
          providerIdentity: 'fixture-provider',
          contentIdentity: 'fixture-content',
          security: StreamSecurityClassification.localFixture,
        ),
        platform: PlaybackPlatform.web,
      );

      expect(selection.status, PlaybackCapabilityStatus.verified);
      expect(selection.backend, PlaybackBackend.webNative);
    },
  );

  test('does not generalize Web HTTP evidence to direct MPEG-TS', () {
    final selection = resolver.select(
      resolved(
        Uri.parse('http://fixture.test/fixture.ts'),
        StreamProtocol.mpegTs,
      ),
      platform: PlaybackPlatform.web,
    );

    expect(selection.status, PlaybackCapabilityStatus.notVerified);
    expect(selection.backend, PlaybackBackend.none);
    expect(selection.reason, contains('Direct MPEG-TS'));
    expect(selection.isUnavailable, isTrue);
  });

  test('limits Web HLS VERIFIED status to the controlled local fixture', () {
    final selection = resolver.select(
      resolved(
        Uri.parse('http://127.0.0.1:8090/fixture.m3u8'),
        StreamProtocol.hls,
      ),
      platform: PlaybackPlatform.web,
    );

    expect(selection.backend, PlaybackBackend.webHls);
    expect(selection.status, PlaybackCapabilityStatus.verified);
    expect(selection.capabilities.hls, isTrue);
    expect(selection.isSupported, isTrue);
    expect(selection.evidence, contains('320×180'));
  });

  test('keeps non-fixture Web HLS evidence partial', () {
    final selection = resolver.select(
      resolved(
        Uri.parse('https://media.test/live/channel.m3u8'),
        StreamProtocol.hls,
        security: StreamSecurityClassification.public,
      ),
      platform: PlaybackPlatform.web,
    );

    expect(selection.backend, PlaybackBackend.webHls);
    expect(selection.status, PlaybackCapabilityStatus.partial);
    expect(selection.capabilities.hls, isTrue);
    expect(selection.isSupported, isFalse);
  });

  test('does not infer native protocol success from package availability', () {
    final selection = resolver.select(
      resolved(Uri.parse('rtsp://camera.test/live'), StreamProtocol.rtsp),
      platform: PlaybackPlatform.linux,
    );

    expect(selection.backend, PlaybackBackend.mediaKit);
    expect(selection.status, PlaybackCapabilityStatus.notVerified);
    expect(selection.isSupported, isFalse);
  });
}
