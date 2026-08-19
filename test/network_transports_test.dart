import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:samo_iptv_player/application/application.dart';
import 'package:samo_iptv_player/core/failures.dart';
import 'package:samo_iptv_player/domain/domain.dart';
import 'package:samo_iptv_player/infrastructure/network_transports.dart';

void main() {
  test('M3U HTTP loader maps a bounded response', () async {
    final loader = HttpM3uSourceLoader(
      client: MockClient(
        (request) async => http.Response(
          '#EXTM3U\n#EXTINF:-1,News\nhttps://cdn.example/news',
          200,
        ),
      ),
    );

    final text = await loader.load(Uri.parse('https://example.com/list.m3u'));

    expect(text, contains('#EXTM3U'));
  });

  test('M3U HTTP loader accepts an HLS manifest MIME response', () async {
    final loader = HttpM3uSourceLoader(
      client: MockClient(
        (request) async => http.Response(
          '#EXTM3U\n#EXT-X-TARGETDURATION:6\n',
          200,
          headers: const {
            'content-type': 'application/vnd.apple.mpegurl; charset=utf-8',
          },
        ),
      ),
    );

    final text = await loader.load(Uri.parse('https://example.com/live.m3u8'));

    expect(text, contains('#EXT-X-TARGETDURATION:6'));
  });

  test(
    'M3U HTTP loader classifies redirects and server errors as failures',
    () async {
      final redirected = HttpM3uSourceLoader(
        client: MockClient(
          (request) async =>
              http.Response('', 302, headers: const {'location': '/next.m3u8'}),
        ),
      );
      final unavailable = HttpM3uSourceLoader(
        client: MockClient((request) async => http.Response('', 503)),
      );

      expect(
        () => redirected.load(Uri.parse('https://example.com/live.m3u8')),
        throwsA(isA<ProviderNetworkFailure>()),
      );
      expect(
        () => unavailable.load(Uri.parse('https://example.com/live.m3u8')),
        throwsA(isA<ProviderNetworkFailure>()),
      );
    },
  );

  test('M3U HTTP loader rejects oversized responses', () async {
    final loader = HttpM3uSourceLoader(
      maxBytes: 4,
      client: MockClient((request) async => http.Response('12345', 200)),
    );

    expect(
      () => loader.load(Uri.parse('https://example.com/list.m3u')),
      throwsA(isA<ProviderNetworkFailure>()),
    );
  });

  test('Xtream transport maps JSON and rejects oversized responses', () async {
    final transport = HttpXtreamTransport(
      client: MockClient((request) async => http.Response('{"auth":1}', 200)),
    );

    expect(
      await transport.request(Uri.parse('https://example.com/player_api.php')),
      {'auth': 1},
    );

    final limited = HttpXtreamTransport(
      maxBytes: 4,
      client: MockClient((request) async => http.Response('{"auth":1}', 200)),
    );
    expect(
      () => limited.request(Uri.parse('https://example.com/player_api.php')),
      throwsA(isA<ProviderNetworkFailure>()),
    );
  });

  test('production ProviderFactory creates an M3U adapter over the source boundary', () async {
    final factory = HttpProviderFactory(
      client: MockClient(
        (request) async => http.Response(
          '#EXTM3U\n#EXTINF:-1 group-title="News" http-user-agent="Fixture UA" http-referrer="https://provider.example/",News\nhttps://cdn.example/news.m3u8',
          200,
        ),
      ),
    );
    final configuration = ProviderConfiguration(
      identity: ProviderIdentity.create('m3u:example.com'),
      type: ProviderType.m3u,
      baseUrl: Uri.parse('https://example.com/list.m3u'),
    );
    final adapter = factory.create(configuration);

    final session = await adapter.authenticate(const ProviderCredentials());
    final channels = await adapter.getLiveChannels();

    expect(session.providerId, 'm3u:example.com');
    expect(channels.single.name, 'News');
    expect(adapter.capabilities, contains(ProviderCapability.liveTv));

    final resolved = await adapter.resolveStream(
      PlaybackRequest(
        providerId: 'm3u:example.com',
        contentId: channels.single.id,
        stream: channels.single.stream!,
      ),
    );
    expect(resolved.resolvedStream?.protocol, StreamProtocol.hls);
    expect(resolved.resolvedStream?.providerIdentity, 'm3u:example.com');
    expect(resolved.stream.userAgent, 'Fixture UA');
    expect(
      resolved.resolvedStream?.transport.safeHeaders['Referer'],
      'https://provider.example/',
    );
  });
}
