import 'package:flutter_test/flutter_test.dart';
import 'package:samo_iptv_player/application/application.dart';
import 'package:samo_iptv_player/core/failures.dart';
import 'package:samo_iptv_player/domain/domain.dart';

final class _SmartImportFakeAdapter implements IptvProviderAdapter {
  _SmartImportFakeAdapter(ProviderConfiguration configuration)
    : provider = Provider(
        id: configuration.identity.value,
        name: configuration.identity.value,
        type: configuration.type,
        baseUrl: configuration.baseUrl,
        capabilities: const {ProviderCapability.liveTv},
      );

  @override
  final Provider provider;

  @override
  Set<ProviderCapability> get capabilities => provider.capabilities;

  @override
  Future<ProviderHealth> healthCheck() async =>
      ProviderHealth(providerId: provider.id, isHealthy: true);

  @override
  Future<ProviderSession> authenticate(ProviderCredentials credentials) async =>
      ProviderSession(providerId: provider.id, sessionId: 'test-session');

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
  Future<void> logout() async {}
}

final class _SmartImportFactory implements ProviderFactory {
  @override
  IptvProviderAdapter create(ProviderConfiguration configuration) =>
      _SmartImportFakeAdapter(configuration);
}

ProviderConfiguration _configuration(String id) => ProviderConfiguration(
  identity: ProviderIdentity.create(id),
  type: ProviderType.m3u,
  baseUrl: Uri.parse('https://example.com/$id.m3u'),
);

void main() {
  registerTask41SmartImportTests();
  const detector = SmartImportDetector();

  test('detects pasted M3U and M3U8 documents without creating a provider', () {
    final m3u = detector.detect('#EXTM3U\n#EXTINF:-1,News\nhttps://cdn/news');
    final m3u8 = detector.detect('#EXTM3U8\n#EXTINF:-1,News\nhttps://cdn/news');

    expect(m3u.kind, SmartImportKind.m3u);
    expect(m3u.configuration, isNull);
    expect(m3u8.kind, SmartImportKind.m3u8);
    expect(m3u8.configuration, isNull);
  });

  test('discovers M3U8 and M3U URL sources by URL shape', () {
    final hls = detector.detect('https://cdn.example.test/live/index.m3u8');
    final m3u = detector.detect('https://cdn.example.test/playlist.m3u');

    expect(hls.kind, SmartImportKind.m3u8);
    expect(hls.configuration?.type, ProviderType.m3u);
    expect(hls.configuration?.baseUrl.path, '/live/index.m3u8');
    expect(m3u.kind, SmartImportKind.m3u);
    expect(m3u.configuration?.type, ProviderType.m3u);
  });

  test('classifies Xtream URL and keeps credentials in the proposal only', () {
    final proposal = detector.detect(
      'https://iptv.example/player_api.php?username=alice&password=secret',
    );

    expect(proposal.kind, SmartImportKind.xtream);
    expect(proposal.configuration?.type, ProviderType.xtream);
    expect(proposal.configuration?.baseUrl.path, '/');
    expect(proposal.credentials?.username, 'alice');
    expect(proposal.credentials?.password, 'secret');
    expect(proposal.toString(), isNot(contains('secret')));
  });

  test('classifies MAG/Stalker portal and requires a MAC for validation', () {
    final proposal = detector.detect(
      'https://portal.example/stalker_portal/c/00:11:22:33:44:55',
    );

    expect(proposal.kind, SmartImportKind.magStalker);
    expect(proposal.isSupported, isTrue);
    expect(proposal.canAdd, isFalse);
    expect(proposal.configuration?.type, ProviderType.magStalker);
    expect(proposal.credentials?.macAddress, isNull);
    expect(
      () => SmartImportApplicationService(
        providerApplication: ProviderApplicationService(
          registry: InMemoryProviderRegistry(),
        ),
      ).validate(proposal),
      throwsA(isA<ProviderAuthenticationFailure>()),
    );
  });

  test('rejects unsupported protocols and malformed input', () {
    expect(detector.detect('ftp://example.com/list.m3u').isSupported, isFalse);
    expect(() => detector.detect(''), throwsA(isA<InvalidPlaylistFailure>()));
  });

  test('validates Xtream credentials before application add', () {
    final service = SmartImportApplicationService(
      providerApplication: ProviderApplicationService(
        registry: InMemoryProviderRegistry(),
      ),
    );
    final proposal = detector.detect('https://iptv.example/player_api.php');

    expect(
      () => service.validate(proposal),
      throwsA(isA<ProviderAuthenticationFailure>()),
    );
  });

  test(
    'adds a validated M3U proposal through the application boundary',
    () async {
      final registry = InMemoryProviderRegistry();
      final credentialStore = InMemoryCredentialStore();
      final application = ProviderApplicationService(
        registry: registry,
        credentialStore: credentialStore,
      );
      final service = SmartImportApplicationService(
        providerApplication: application,
      );
      final proposal = service.detect('https://example.com/channels.m3u');

      final session = await service.add(
        proposal: proposal,
        factory: _SmartImportFactory(),
      );

      expect(session?.providerId, 'm3u:example.com');
      expect(registry.find('m3u:example.com'), isNotNull);
      expect(await credentialStore.read('m3u:example.com'), isNotNull);
    },
  );

  test(
    'rejects duplicate provider identities before second registration',
    () async {
      final registry = InMemoryProviderRegistry();
      final application = ProviderApplicationService(registry: registry);
      final factory = _SmartImportFactory();
      final config = _configuration('m3u:example.com');

      await application.registerProvider(
        configuration: config,
        factory: factory,
        credentials: const ProviderCredentials(),
      );

      expect(
        () => application.registerProvider(
          configuration: config,
          factory: factory,
          credentials: const ProviderCredentials(),
        ),
        throwsA(isA<ProviderProtocolFailure>()),
      );
    },
  );
}

void registerTask41SmartImportTests() {
  test('normalizes case-insensitive Xtream query keys and strips credentials from identity', () {
    final proposal = const SmartImportDetector().detect(
      'https://iptv.example:8080/player_api.php?USERNAME=alice&PASSWORD=secret',
    );

    expect(proposal.kind, SmartImportKind.xtream);
    expect(proposal.configuration?.identity.value, 'xtream:iptv.example:8080');
    expect(proposal.configuration?.baseUrl.query, isEmpty);
    expect(proposal.toString(), isNot(contains('secret')));
  });

  test(
    'does not classify malformed pipe imports as authenticated providers',
    () {
      final proposal = const SmartImportDetector().detect(
        'https:///player_api.php|only-user|secret',
      );

      expect(proposal.kind, SmartImportKind.unsupported);
      expect(proposal.isSupported, isFalse);
    },
  );

  test('keeps pasted playlist review separate from provider creation', () {
    final service = SmartImportApplicationService(
      providerApplication: ProviderApplicationService(
        registry: InMemoryProviderRegistry(),
      ),
    );
    final proposal = service.detect('  #EXTM3U\nnot-a-url  ');

    expect(proposal.stage, SmartImportStage.classified);
    expect(
      () => service.validate(proposal),
      throwsA(isA<InvalidPlaylistFailure>()),
    );
  });
}
