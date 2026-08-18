import 'package:flutter_riverpod/flutter_riverpod.dart' as riverpod;
import 'package:flutter_test/flutter_test.dart';
import 'package:samo_iptv_player/application/application.dart';
import 'package:samo_iptv_player/core/failures.dart';
import 'package:samo_iptv_player/domain/domain.dart';

final class _ApplicationFakeAdapter implements IptvProviderAdapter {
  _ApplicationFakeAdapter(ProviderConfiguration configuration)
    : provider = configuration.asProvider.copyWithForTest(
        capabilities: const {ProviderCapability.liveTv, ProviderCapability.epg},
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
      ProviderSession(providerId: provider.id, sessionId: 'session');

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

final class _ApplicationFactory implements ProviderFactory {
  final Map<String, _ApplicationFakeAdapter> created = {};

  @override
  IptvProviderAdapter create(ProviderConfiguration configuration) {
    final adapter = _ApplicationFakeAdapter(configuration);
    created[configuration.identity.value] = adapter;
    return adapter;
  }
}

extension on Provider {
  Provider copyWithForTest({Set<ProviderCapability>? capabilities}) => Provider(
    id: id,
    name: name,
    type: type,
    baseUrl: baseUrl,
    capabilities: capabilities ?? this.capabilities,
    isEnabled: isEnabled,
  );
}

ProviderConfiguration _configuration(String id) => ProviderConfiguration(
  identity: ProviderIdentity.create(id),
  type: ProviderType.m3u,
  baseUrl: Uri.parse('https://$id.example.test'),
);

void main() {
  test('service registers, validates, switches, checks health, and removes providers', () async {
    final registry = InMemoryProviderRegistry();
    final service = ProviderApplicationService(registry: registry);
    final factory = _ApplicationFactory();

    await service.registerProvider(
      configuration: _configuration('one'),
      factory: factory,
      credentials: const ProviderCredentials(
        username: 'user',
        password: 'pass',
      ),
    );
    await service.registerProvider(
      configuration: _configuration('two'),
      factory: factory,
    );
    expect(service.providers, hasLength(2));
    expect(
      service.getProviderCapabilities('one'),
      contains(ProviderCapability.liveTv),
    );
    expect((await service.checkProviderHealth('one')).isHealthy, isTrue);
    await service.switchProvider('one');
    expect(service.providers.single.id, 'one');
    await service.removeProvider('one');
    expect(service.providers, isEmpty);
    expect(factory.created['one']!.logoutCount, 1);
  });

  test('service rejects unsupported base URL and unknown provider', () async {
    final service = ProviderApplicationService(
      registry: InMemoryProviderRegistry(),
    );
    expect(
      () => service.validateProvider(
        ProviderConfiguration(
          identity: ProviderIdentity.create('bad'),
          type: ProviderType.m3u,
          baseUrl: Uri.parse('ftp://bad.example.test'),
        ),
      ),
      throwsA(isA<InvalidStreamFailure>()),
    );
    expect(
      () => service.getProviderCapabilities('missing'),
      throwsA(isA<ProviderProtocolFailure>()),
    );
  });

  test(
    'Riverpod controller exposes provider-scoped application state',
    () async {
      final registry = InMemoryProviderRegistry();
      final factory = _ApplicationFactory();
      final container = riverpod.ProviderContainer(
        overrides: [providerRegistryProvider.overrideWithValue(registry)],
      );
      addTearDown(container.dispose);
      final controller = container.read(providerControllerProvider.notifier);

      await controller.registerProvider(
        configuration: _configuration('one'),
        factory: factory,
      );
      expect(
        container.read(providerControllerProvider).activeProviderId,
        'one',
      );
      await controller.checkHealth('one');
      expect(
        container.read(providerControllerProvider).health!.isHealthy,
        isTrue,
      );
      controller.loadCapabilities('one');
      expect(
        container.read(providerControllerProvider).capabilities,
        contains(ProviderCapability.epg),
      );
    },
  );
}
