import 'package:flutter_test/flutter_test.dart';

import 'package:samo_iptv_player/application/hls_diagnostics.dart';
import 'package:samo_iptv_player/core/failures.dart';

void main() {
  test('classifies CORS and authentication failures safely', () {
    final cors = HlsFailureClassifier.classify(
      operation: 'manifest_response',
      error: const ProviderNetworkFailure('CORS blocked the manifest request.'),
      cors: true,
      platform: 'web',
    );
    expect(cors.code, 'HLS_CORS_ERROR');
    expect(cors.platform, 'web');

    final auth = HlsFailureClassifier.classify(
      operation: 'manifest_response',
      error: const ProviderAuthenticationFailure(),
      statusCode: 401,
    );
    expect(auth.code, 'HLS_AUTH_ERROR');
    expect(auth.message, isNot(contains('password')));
  });

  test(
    'classifies manifest, segment, codec, network, and backend failures',
    () {
      expect(
        HlsFailureClassifier.classify(
          operation: 'manifest_parse',
          error: const HlsParserFailure('manifest directive was invalid'),
        ).code,
        'HLS_MANIFEST_ERROR',
      );
      expect(
        HlsFailureClassifier.classify(
          operation: 'segment_request',
          error: const ProviderNetworkFailure('segment request failed'),
        ).code,
        'HLS_SEGMENT_ERROR',
      );
      expect(
        HlsFailureClassifier.classify(
          operation: 'decode',
          error: const PlaybackFailure('codec decode failed'),
        ).code,
        'HLS_CODEC_UNSUPPORTED',
      );
      expect(
        HlsFailureClassifier.classify(
          operation: 'manifest_request',
          error: const TimeoutFailure(),
        ).code,
        'HLS_NETWORK_ERROR',
      );
      expect(
        HlsFailureClassifier.classify(
          operation: 'open_media',
          error: const UnsupportedPlatformFailure(),
        ).code,
        'HLS_BACKEND_UNSUPPORTED',
      );
    },
  );

  test('classifies HLS manifest and segment content types', () {
    expect(
      classifyHlsContentType('application/vnd.apple.mpegurl; charset=utf-8'),
      HlsContentType.manifest,
    );
    expect(
      classifyHlsContentType('application/x-mpegurl'),
      HlsContentType.manifest,
    );
    expect(
      classifyHlsContentType('video/mp2t'),
      HlsContentType.transportStreamSegment,
    );
    expect(
      classifyHlsContentType('video/mp4; codecs="avc1.640028"'),
      HlsContentType.fragmentedMp4Segment,
    );
    expect(
      classifyHlsContentType('application/octet-stream'),
      HlsContentType.unknown,
    );
    expect(classifyHlsContentType(null), HlsContentType.unknown);
  });

  test('safe maps contain operational metadata but no secret fields', () {
    final diagnostic = HlsFailureClassifier.classify(
      operation: 'manifest_response',
      error: const ProviderNetworkFailure(
        'The provider network request failed.',
      ),
      platform: 'web',
    );
    final safe = diagnostic.toSafeMap(
      commit: 'synthetic-commit',
      appVersion: 'development',
    );

    expect(safe['category'], 'HLS_NETWORK_ERROR');
    expect(safe['operation'], 'manifest_response');
    expect(safe['platform'], 'web');
    expect(safe.keys, isNot(contains('password')));
    expect(safe.keys, isNot(contains('token')));
    expect(safe.keys, isNot(contains('cookie')));
    expect(safe.keys, isNot(contains('authorization')));
    expect(safe.keys, isNot(contains('signedUrl')));
  });
}
