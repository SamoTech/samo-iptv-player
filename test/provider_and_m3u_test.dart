import 'package:flutter_test/flutter_test.dart';
import 'package:samo_iptv_player/application/application.dart';
import 'package:samo_iptv_player/core/failures.dart';
import 'package:samo_iptv_player/domain/domain.dart';
import 'package:samo_iptv_player/infrastructure/m3u.dart';

final class _FakeAdapter implements IptvProviderAdapter {
  _FakeAdapter(String id)
    : provider = Provider.create(
        id: id,
        name: id,
        type: ProviderType.m3u,
        baseUrl: 'https://$id.example.test',
        capabilities: const {ProviderCapability.liveTv},
      );

  @override
  final Provider provider;

  var logoutCount = 0;

  @override
  Set<ProviderCapability> get capabilities => provider.capabilities;

  @override
  Future<ProviderHealth> healthCheck() async =>
      ProviderHealth(providerId: provider.id, isHealthy: true);

  @override
  Future<ProviderSession> authenticate(ProviderCredentials credentials) async =>
      ProviderSession(providerId: provider.id, sessionId: 'synthetic-session');

  @override
  Future<List<Category>> getCategories() async => const [];

  @override
  Future<List<Channel>> getLiveChannels({String? categoryId}) async => const [];

  @override
  Future<List<Movie>> getMovies({String? categoryId}) async => const [];

  @override
  Future<List<Series>> getSeries({String? categoryId}) async => const [];

  @override
  Future<List<Season>> getSeasons(String seriesId) async => const [];

  @override
  Future<List<Episode>> getEpisodes(String seasonId) async => const [];

  @override
  Future<List<EpgEntry>> getEpg(
    String channelId, {
    DateTime? from,
    DateTime? to,
  }) async => const [];

  @override
  Future<ResolvedPlayback> resolveStream(PlaybackRequest request) async =>
      ResolvedPlayback(
        providerId: provider.id,
        contentId: request.contentId,
        stream: request.stream,
      );

  @override
  Future<void> logout() async => logoutCount++;
}

final class _FakeSourceLoader implements M3uSourceLoader {
  _FakeSourceLoader(this.content);

  final String content;

  @override
  Future<String> load(Uri source) async => content;
}

void main() {
  group('provider registry', () {
    test(
      'discovers capabilities and preserves providers across switching',
      () async {
        final first = _FakeAdapter('first');
        final second = _FakeAdapter('second');
        final registry = InMemoryProviderRegistry()
          ..register(first)
          ..register(second);

        expect(registry.providers, hasLength(2));
        expect(
          registry.find('first')!.capabilities,
          contains(ProviderCapability.liveTv),
        );
        final guard = ProviderResultGuard(registry);
        final generation = guard.capture('first');

        await registry.switchTo('second');

        expect(first.logoutCount, 0);
        expect(registry.find('first'), same(first));
        expect(registry.find('second'), same(second));
        expect(registry.activeProviderId, 'second');
        expect(
          () => guard.accept('first', generation, 'stale'),
          throwsA(isA<ProviderProtocolFailure>()),
        );
      },
    );

    test('factory rejects unregistered provider types', () {
      final factory = MapProviderFactory();
      final configuration = ProviderConfiguration(
        identity: ProviderIdentity.create('m3u'),
        type: ProviderType.m3u,
        baseUrl: Uri.parse('https://example.test'),
      );

      expect(
        () => factory.create(configuration),
        throwsA(isA<UnsupportedPlatformFailure>()),
      );
    });
  });

  group('M3U parser', () {
    const parser = M3uParser();
    const playlist =
        '#EXTM3U\n'
        '#EXTINF:-1 tvg-id="news" tvg-name="News, Global" tvg-logo="https://img.example.test/logo.png" group-title="World" http-user-agent="Synthetic UA" http-referrer="https://ref.example.test",News, Global\n'
        'https://media.example.test/live/news.m3u8\n'
        '#EXTINF:-1 tvg-name="Café テレビ" group-title="Culture",Café テレビ\n'
        'https://media.example.test/live/cafe.ts\n';

    test('maps extended metadata, Unicode, HLS, and transport headers', () {
      final result = parser.parse(playlist, providerId: 'provider-1');

      expect(result.channels, hasLength(2));
      expect(result.channels.first.name, 'News, Global');
      expect(result.channels.first.categoryId, 'World');
      expect(result.channels.last.name, 'Café テレビ');
      expect(result.streams.first.url!.path, '/live/news.m3u8');
      final headers =
          result.transportMetadata[result.streams.first.id]!.safeHeaders;
      expect(headers['User-Agent'], 'Synthetic UA');
      expect(headers['Referer'], 'https://ref.example.test');
    });

    test('normalizes EPG, radio, locale, and catch-up attributes', () {
      final result = parser.parse(
        '\ufeff#EXTM3U\n'
        '#EXTINF:-1 tvg-url="https://guide.example.test/xmltv" radio="true" tvg-country="TR" tvg-language="tr" catchup="append" catchup-source="https://archive.example.test/{start}",Radio News\n'
        'https://media.example.test/radio.mp3\n',
        providerId: 'p',
      );
      final channel = result.channels.single;
      expect(channel.tvgUrl, Uri.parse('https://guide.example.test/xmltv'));
      expect(channel.epgUrl, channel.tvgUrl);
      expect(channel.isRadio, isTrue);
      expect(channel.radio, isTrue);
      expect(channel.tvgCountry, 'TR');
      expect(channel.tvgLanguage, 'tr');
      expect(channel.catchup, 'append');
      expect(
        channel.catchupSource,
        Uri.parse('https://archive.example.test/{start}'),
      );
    });

    test(
      'handles escaped quoted attributes and duplicate IDs deterministically',
      () {
        final result = parser.parse(
          '#EXTM3U\n#EXTINF:-1 tvg-id="same" tvg-name="A \\"quoted\\"",A\nhttps://media.example.test/a.ts\n'
          '#EXTINF:-1 tvg-id="same",B\nhttps://media.example.test/b.ts\n',
          providerId: 'p',
        );

        expect(result.channels.map((channel) => channel.id), [
          'p_same',
          'p_same-2',
        ]);
      },
    );

    test('allows an empty valid playlist', () {
      expect(parser.parse('#EXTM3U\n', providerId: 'p').channels, isEmpty);
    });

    test('rejects missing header, malformed entries, malformed URLs, and unsupported schemes', () {
      expect(
        () => parser.parse('not a playlist', providerId: 'p'),
        throwsA(isA<M3uParserException>()),
      );
      expect(
        () =>
            parser.parse('#EXTM3U\n#EXTINF:-1,Missing URL\n', providerId: 'p'),
        throwsA(isA<M3uParserException>()),
      );
      expect(
        () => parser.parse(
          '#EXTM3U\nhttps://media.example.test/a.ts\n',
          providerId: 'p',
        ),
        throwsA(isA<M3uParserException>()),
      );
      expect(
        () => parser.parse(
          '#EXTM3U\n#EXTINF:-1,Bad\nrtmp://media.example.test/a\n',
          providerId: 'p',
        ),
        throwsA(isA<M3uParserException>()),
      );
    });

    test('loads HTTP(S) and explicitly injected local sources only', () async {
      final adapter = M3uSourceAdapter(loader: _FakeSourceLoader('#EXTM3U\n'));
      expect(
        (await adapter.load(
          Uri.parse('file:///tmp/synthetic.m3u'),
          providerId: 'p',
        )).channels,
        isEmpty,
      );
      expect(
        () =>
            adapter.load(Uri.parse('ftp://example.test/list'), providerId: 'p'),
        throwsA(isA<InvalidPlaylistFailure>()),
      );
    });
  });
}
