import 'package:flutter_test/flutter_test.dart';
import 'package:samo_iptv_player/application/application.dart';
import 'package:samo_iptv_player/core/failures.dart';
import 'package:samo_iptv_player/domain/domain.dart';

void main() {
  group('Provider', () {
    test('validates and exposes capabilities without provider JSON', () {
      final provider = Provider.create(
        id: 'demo',
        name: 'Demo Provider',
        type: ProviderType.m3u,
        baseUrl: 'https://example.test/playlist.m3u',
        capabilities: {ProviderCapability.liveTv, ProviderCapability.search},
      );

      expect(provider.baseUrl.scheme, 'https');
      expect(provider.supports(ProviderCapability.liveTv), isTrue);
      expect(provider.supports(ProviderCapability.movies), isFalse);
    });

    test('rejects non-HTTP(S) provider URLs', () {
      expect(
        () => Provider.create(
          id: 'demo',
          name: 'Demo Provider',
          type: ProviderType.m3u,
          baseUrl: 'file:///tmp/playlist.m3u',
        ),
        throwsArgumentError,
      );
    });
  });

  test('credential string representation redacts secrets', () {
    const credentials = ProviderCredentials(
      username: 'user',
      password: 'synthetic-password',
      macAddress: '00:11:22:33:44:55',
    );

    expect(credentials.toString(), isNot(contains('synthetic-password')));
    expect(credentials.toString(), isNot(contains('00:11:22:33:44:55')));
    expect(credentials.hasSecret, isTrue);
  });

  group('StreamUrlValidator', () {
    const validator = StreamUrlValidator();

    test('accepts a public HTTP(S) URL shape', () {
      expect(
        validator.validate('https://media.example.test/live/1.ts').host,
        'media.example.test',
      );
    });

    test('rejects credential-bearing URLs', () {
      expect(
        () => validator.validate(
          'https://user:password@media.example.test/live/1.ts',
        ),
        throwsA(isA<InvalidStreamFailure>()),
      );
    });

    test('rejects unsupported schemes', () {
      expect(
        () => validator.validate('rtmp://media.example.test/live/1'),
        throwsA(isA<InvalidStreamFailure>()),
      );
    });
  });

  test('EPG entry exposes invalid ranges for caller validation', () {
    final entry = EpgEntry(
      id: 'epg-1',
      channelId: 'channel-1',
      title: 'Synthetic Programme',
      startsAt: DateTime.utc(2026, 1, 1, 12),
      endsAt: DateTime.utc(2026, 1, 1, 11),
    );

    expect(entry.isValidRange, isFalse);
  });
}
