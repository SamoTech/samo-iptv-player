import 'package:flutter_riverpod/flutter_riverpod.dart' as riverpod;

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:samo_iptv_player/application/application.dart';
import 'package:samo_iptv_player/core/failures.dart';
import 'package:samo_iptv_player/domain/domain.dart';

final class _ApplicationFakeAdapter
    implements IptvProviderAdapter, ProviderInformationSource {
  _ApplicationFakeAdapter(ProviderConfiguration configuration)
    : provider = configuration.asProvider.copyWithForTest(
        capabilities: const {
          ProviderCapability.liveTv,
          ProviderCapability.epg,
          ProviderCapability.serverInfo,
          ProviderCapability.accountInfo,
          ProviderCapability.expiration,
        },
      );

  @override
  final Provider provider;

  var logoutCount = 0;
  Future<ProviderHealth>? pendingHealth;

  @override
  final ServerInfo serverInfo = ServerInfo(
    providerId: 'fake',
    serverUrl: Uri.parse('https://fake.example.test'),
    timezone: 'UTC',
  );

  @override
  final AccountInfo accountInfo = AccountInfo(
    providerId: 'fake',
    status: 'Active',
    expiresAt: DateTime.utc(2099),
    expirationTimezone: 'UTC',
  );

  @override
  Set<ProviderCapability> get capabilities => provider.capabilities;

  @override
  Future<ProviderHealth> healthCheck() async =>
      pendingHealth ?? ProviderHealth(providerId: provider.id, isHealthy: true);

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
    await service.switchProvider('one');
    expect((await service.checkProviderHealth('one')).isHealthy, isTrue);
    expect(service.providers, hasLength(2));
    await service.removeProvider('one');
    expect(service.providers, hasLength(1));
    expect(service.providers.single.id, 'two');
    expect(factory.created['one']!.logoutCount, 1);
  });

  test(
    'rejects a stale request result after switching active providers',
    () async {
      final registry = InMemoryProviderRegistry();
      final first = _ApplicationFakeAdapter(_configuration('one'));
      final second = _ApplicationFakeAdapter(_configuration('two'));
      registry.register(first);
      registry.register(second);
      registry.activate('one');
      final completion = Completer<ProviderHealth>();
      first.pendingHealth = completion.future;
      final service = ProviderApplicationService(registry: registry);

      final pending = service.checkProviderHealth('one');
      registry.activate('two');
      completion.complete(
        const ProviderHealth(providerId: 'one', isHealthy: true),
      );

      await expectLater(pending, throwsA(isA<ProviderProtocolFailure>()));
      expect(registry.activeProviderId, 'two');
    },
  );

  test('deactivating the active provider clears active state', () async {
    final registry = InMemoryProviderRegistry();
    final service = ProviderApplicationService(registry: registry);
    final factory = _ApplicationFactory();
    await service.registerProvider(
      configuration: _configuration('one'),
      factory: factory,
    );
    expect(registry.activeProviderId, 'one');

    await service.deactivateProvider('one');

    expect(registry.activeProviderId, isNull);
    await expectLater(
      service.checkProviderHealth('one'),
      throwsA(isA<ProviderProtocolFailure>()),
    );
  });

  test('replace preserves active identity when provider id changes', () {
    final registry = InMemoryProviderRegistry();
    final first = _ApplicationFakeAdapter(_configuration('one'));
    final second = _ApplicationFakeAdapter(_configuration('two'));
    registry.register(first);
    registry.activate('one');

    registry.replace('one', second);

    expect(registry.activeProviderId, 'two');
    expect(registry.providers.single.id, 'two');
    expect(registry.find('one'), isNull);
  });

  test('update reauthenticates and atomically replaces persisted provider identity', () async {
    final registry = InMemoryProviderRegistry();
    final persistence = InMemoryPersistenceStore();
    final credentials = InMemoryCredentialStore();
    final sessions = VolatileSessionStore();
    final factory = _ApplicationFactory();
    final service = ProviderApplicationService(
      registry: registry,
      persistence: persistence,
      credentialStore: credentials,
      sessionStore: sessions,
    );
    final originalCredentials = const ProviderCredentials(
      username: 'old-user',
      password: 'old-pass',
    );
    await service.registerProvider(
      configuration: _configuration('one'),
      factory: factory,
      credentials: originalCredentials,
    );

    await service.updateProvider(
      providerId: 'one',
      configuration: _configuration('renamed'),
      factory: factory,
      credentials: const ProviderCredentials(
        username: 'new-user',
        password: 'new-pass',
      ),
    );

    expect(service.providers.single.id, 'renamed');
    expect(registry.activeProviderId, 'renamed');
    expect(await credentials.read('one'), isNull);
    expect((await credentials.read('renamed'))!.username, 'new-user');
    expect(await sessions.read('one'), isNull);
    expect((await sessions.read('renamed'))!.providerId, 'renamed');
    final persisted = await persistence.transaction(
      (tx) async => tx.providers.map((entry) => entry.provider.id).toList(),
    );
    expect(persisted, ['renamed']);
    expect(factory.created['one']!.logoutCount, 1);
  });

  test(
    'hydrates persisted providers and restores an enabled active provider',
    () async {
      final persistence = InMemoryPersistenceStore();
      final factory = _ApplicationFactory();
      final initial = ProviderApplicationService(
        registry: InMemoryProviderRegistry(),
        persistence: persistence,
      );
      await initial.registerProvider(
        configuration: _configuration('persisted'),
        factory: factory,
      );

      final registry = InMemoryProviderRegistry();
      final restored = ProviderApplicationService(
        registry: registry,
        persistence: persistence,
      );
      await restored.hydrateProviders(factory: factory);

      expect(restored.providers.single.id, 'persisted');
      expect(registry.activeProviderId, 'persisted');
      expect(restored.providers.single.name, 'persisted');
    },
  );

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
      expect(
        container.read(providerControllerProvider).serverInfo?.serverUrl?.host,
        'fake.example.test',
      );
      expect(
        container.read(providerControllerProvider).accountInfo?.accountStatus,
        AccountStatus.active,
      );
      expect(
        container
            .read(providerControllerProvider)
            .providerCapabilities
            ?.expiration,
        isTrue,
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
