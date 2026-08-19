import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:samo_iptv_player/application/application.dart';
import 'package:samo_iptv_player/core/failures.dart';
import 'package:samo_iptv_player/domain/domain.dart';
import 'package:samo_iptv_player/infrastructure/safe_http_transport.dart';

final class _WaveAdapter implements IptvProviderAdapter {
  _WaveAdapter(ProviderConfiguration configuration)
    : provider = configuration.asProvider;

  @override
  final Provider provider;

  @override
  Set<ProviderCapability> get capabilities => const {
    ProviderCapability.liveTv,
    ProviderCapability.movies,
    ProviderCapability.series,
    ProviderCapability.epg,
  };

  Future<ProviderHealth>? pendingHealth;
  Future<ProviderSession>? pendingAuthentication;
  Future<List<Channel>>? pendingChannels;
  var logoutCount = 0;

  @override
  Future<ProviderHealth> healthCheck() async =>
      pendingHealth ?? ProviderHealth(providerId: provider.id, isHealthy: true);

  @override
  Future<ProviderSession> authenticate(ProviderCredentials credentials) async =>
      pendingAuthentication ??
      ProviderSession(
        providerId: provider.id,
        sessionId: 'session-${provider.id}',
      );

  @override
  Future<List<Category>> getCategories() async => const [
    Category(id: 'news', name: 'News'),
    Category(id: 'culture', name: 'Culture'),
  ];

  @override
  Future<List<Channel>> getLiveChannels({String? categoryId}) async =>
      pendingChannels ??
      [
        Channel(
          id: 'channel-1',
          providerId: 'one',
          name: 'World News',
          categoryId: 'news',
          stream: Stream.unresolved(id: 'channel-1'),
        ),
        Channel(
          id: 'channel-2',
          providerId: 'one',
          name: 'Culture Live',
          categoryId: 'culture',
          stream: Stream.unresolved(id: 'channel-2'),
        ),
      ];

  @override
  Future<List<Movie>> getMovies({String? categoryId}) async => const [
    Movie(id: 'movie-1', providerId: 'one', title: 'News Documentary'),
  ];

  @override
  Future<List<Series>> getSeries({String? categoryId}) async => const [
    Series(id: 'series-1', providerId: 'one', title: 'Culture Stories'),
  ];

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

final class _WaveFactory implements ProviderFactory {
  final Map<String, _WaveAdapter> created = {};

  @override
  IptvProviderAdapter create(ProviderConfiguration configuration) {
    final adapter = _WaveAdapter(configuration);
    created[configuration.identity.value] = adapter;
    return adapter;
  }
}

ProviderConfiguration _waveConfiguration(String id) => ProviderConfiguration(
  identity: ProviderIdentity.create(id),
  type: ProviderType.m3u,
  baseUrl: Uri.parse('https://$id.example.test'),
);

void main() {
  group('ProviderConnectionManager', () {
    late InMemoryProviderRegistry registry;
    late ProviderApplicationService service;
    late _WaveAdapter adapter;
    late ProviderConnectionManager manager;

    setUp(() {
      registry = InMemoryProviderRegistry();
      service = ProviderApplicationService(registry: registry);
      adapter = _WaveAdapter(_waveConfiguration('one'));
      registry.register(adapter);
      registry.activate('one');
      manager = ProviderConnectionManager(
        service: service,
        loadProvider: (_) async {},
      );
    });

    test(
      'connects, authenticates, loads, refreshes, and checks health',
      () async {
        final connected = await manager.connect(
          'one',
          credentials: const ProviderCredentials(username: 'u', password: 'p'),
        );
        expect(connected.state, ProviderConnectionState.ready);
        expect(connected.session?.sessionId, 'session-one');

        expect(
          (await manager.authenticate(
            'one',
            const ProviderCredentials(),
          )).state,
          ProviderConnectionState.authenticated,
        );
        expect(
          (await manager.load('one')).state,
          ProviderConnectionState.ready,
        );
        expect(
          (await manager.refresh('one')).state,
          ProviderConnectionState.ready,
        );
        expect((await manager.healthCheck('one')).health?.isHealthy, isTrue);
      },
    );

    test(
      'reports degraded health and supports activate/deactivate/disconnect',
      () async {
        adapter.pendingHealth = Future.value(
          const ProviderHealth(providerId: 'one', isHealthy: false),
        );
        expect(
          (await manager.connect('one')).state,
          ProviderConnectionState.degraded,
        );

        await manager.deactivate('one');
        expect(registry.activeProviderId, isNull);
        await manager.activate('one');
        expect(registry.activeProviderId, 'one');
        await manager.disconnect('one');
        expect(
          manager.snapshot('one').state,
          ProviderConnectionState.disconnected,
        );
        expect(adapter.logoutCount, 1);
      },
    );

    test(
      'serializes concurrent connects and cancels stale generation',
      () async {
        final firstHealth = Completer<ProviderHealth>();
        adapter.pendingHealth = firstHealth.future;
        final first = manager.connect('one');
        await Future<void>.delayed(Duration.zero);
        final reconnect = manager.reconnect('one');
        firstHealth.complete(
          const ProviderHealth(providerId: 'one', isHealthy: true),
        );
        await expectLater(first, throwsA(isA<OperationCancelledFailure>()));
        expect((await reconnect).state, ProviderConnectionState.ready);

        var loadCalls = 0;
        final gate = Completer<void>();
        manager = ProviderConnectionManager(
          service: service,
          loadProvider: (_) async {
            loadCalls++;
            if (loadCalls == 1) await gate.future;
          },
        );
        final firstConnect = manager.connect('one');
        await Future<void>.delayed(Duration.zero);
        final secondConnect = manager.connect('one');
        gate.complete();
        await firstConnect;
        await secondConnect;
        expect(loadCalls, 2);
      },
    );

    test(
      'replaces and removes a provider through the application service',
      () async {
        final factory = _WaveFactory();
        final replacement = await manager.replace(
          providerId: 'one',
          configuration: _waveConfiguration('one'),
          factory: factory,
          credentials: const ProviderCredentials(username: 'new-user'),
        );
        expect(replacement?.providerId, 'one');
        expect(factory.created['one'], isNotNull);

        await manager.remove('one');
        expect(registry.find('one'), isNull);
        expect(
          manager.snapshot('one').state,
          ProviderConnectionState.disconnected,
        );
      },
    );
  });

  group('SafeHttpTransport', () {
    test('performs GET with request ID and sanitized headers', () async {
      late http.BaseRequest captured;
      final client = MockClient((request) async {
        captured = request;
        return http.Response.bytes(
          utf8.encode('ok'),
          200,
          headers: {'x-test': '1'},
        );
      });
      final transport = SafeHttpTransport(client: client);
      final response = await transport.send(
        HttpTransportRequest(
          method: 'GET',
          uri: Uri.parse('https://media.example.test/live'),
          headers: const {
            'User-Agent': 'Wave UA\r\nInjected: no',
            'Authorization': 'secret',
          },
          maxRetries: 0,
        ),
      );

      expect(response.isSuccess, isTrue);
      expect(response.requestId, startsWith('req-'));
      expect(captured.headers['user-agent'], 'Wave UAInjected: no');
      expect(captured.headers.containsKey('authorization'), isFalse);
    });

    test('performs POST with content type and body', () async {
      late http.Request captured;
      final client = MockClient((request) async {
        captured = request;
        return http.Response('accepted', 201);
      });
      final transport = SafeHttpTransport(client: client);
      final response = await transport.send(
        HttpTransportRequest(
          method: 'POST',
          uri: Uri.parse('https://provider.example.test/api'),
          contentType: 'application/json',
          bodyBytes: utf8.encode('{"action":"ping"}'),
          maxRetries: 0,
        ),
      );

      expect(response.statusCode, 201);
      expect(captured.headers['content-type'], 'application/json');
      expect(utf8.decode(captured.bodyBytes), '{"action":"ping"}');
    });

    test(
      'returns redirects without following when policy is disabled',
      () async {
        late http.BaseRequest captured;
        final client = MockClient((request) async {
          captured = request;
          return http.Response('', 302, headers: {'location': '/next'});
        });
        final response = await SafeHttpTransport(client: client).send(
          HttpTransportRequest(
            method: 'GET',
            uri: Uri.parse('https://provider.example.test/start'),
            maxRetries: 0,
          ),
        );
        expect(response.statusClass, HttpStatusClass.redirect);
        expect((captured as http.Request).followRedirects, isFalse);
      },
    );

    test(
      'retries transient server errors but not unauthorized responses',
      () async {
        var calls = 0;
        final retrying = SafeHttpTransport(
          client: MockClient((_) async {
            calls++;
            return calls == 1
                ? http.Response('busy', 503)
                : http.Response('ok', 200);
          }),
        );
        final response = await retrying.send(
          HttpTransportRequest(
            method: 'GET',
            uri: Uri.parse('https://provider.example.test/retry'),
            maxRetries: 1,
            baseBackoff: Duration.zero,
          ),
        );
        expect(calls, 2);
        expect(response.statusCode, 200);

        var unauthorizedCalls = 0;
        final unauthorized = SafeHttpTransport(
          client: MockClient((_) async {
            unauthorizedCalls++;
            return http.Response('no', 401);
          }),
        );
        final unauthorizedResponse = await unauthorized.send(
          HttpTransportRequest(
            method: 'GET',
            uri: Uri.parse('https://provider.example.test/private'),
            maxRetries: 3,
            baseBackoff: Duration.zero,
          ),
        );
        expect(unauthorizedCalls, 1);
        expect(unauthorizedResponse.statusClass, HttpStatusClass.unauthorized);
      },
    );

    test('classifies timeout and cancellation failures', () async {
      final timeoutTransport = SafeHttpTransport(
        client: MockClient((_) async {
          await Future<void>.delayed(const Duration(milliseconds: 30));
          return http.Response('late', 200);
        }),
      );
      await expectLater(
        timeoutTransport.send(
          HttpTransportRequest(
            method: 'GET',
            uri: Uri.parse('https://provider.example.test/slow'),
            timeout: const Duration(milliseconds: 1),
            maxRetries: 0,
          ),
        ),
        throwsA(
          isA<HttpTransportFailure>().having((e) => e.kind, 'kind', 'timeout'),
        ),
      );

      final token = CancellationToken();
      final cancellationTransport = SafeHttpTransport(
        client: MockClient((_) async {
          await Future<void>.delayed(const Duration(milliseconds: 30));
          return http.Response('late', 200);
        }),
      );
      final pending = cancellationTransport.send(
        HttpTransportRequest(
          method: 'GET',
          uri: Uri.parse('https://provider.example.test/cancel'),
          cancellation: token,
          maxRetries: 0,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 1));
      token.cancel();
      await expectLater(pending, throwsA(isA<OperationCancelledFailure>()));
    });
  });

  group('CatalogueService', () {
    late InMemoryProviderRegistry registry;
    late ProviderApplicationService providers;
    late _WaveAdapter one;
    late _WaveAdapter two;
    late CatalogueService catalogue;

    setUp(() {
      registry = InMemoryProviderRegistry();
      providers = ProviderApplicationService(registry: registry);
      one = _WaveAdapter(_waveConfiguration('one'));
      two = _WaveAdapter(_waveConfiguration('two'));
      registry.register(one);
      registry.register(two);
      registry.activate('one');
      catalogue = CatalogueService(providers: providers);
    });

    test(
      'loads, refreshes, caches, searches, filters, categorizes, and paginates',
      () async {
        await catalogue.loadCategories('one');
        final live = await catalogue.loadLive('one', limit: 1);
        await catalogue.loadVod('one');
        await catalogue.loadSeries('one');
        expect(live.items, hasLength(1));
        expect(live.hasMore, isTrue);
        expect(catalogue.cached('one')?.channels, hasLength(2));
        expect(catalogue.search('one', 'news'), hasLength(2));
        expect(catalogue.filter([1, 2, 3], (value) => value.isOdd), [1, 3]);
        expect(
          catalogue.category(
            catalogue.cached('one')!.channels,
            'culture',
            (channel) => channel.categoryId,
          ),
          hasLength(1),
        );
        expect(catalogue.paginate([1, 2, 3], offset: 1, limit: 1).items, [2]);
        final lazy = await catalogue.lazyLoad<int>(
          ({required offset, required limit}) async => CataloguePage(
            items: [offset, limit],
            offset: offset,
            hasMore: false,
          ),
          offset: 4,
          limit: 2,
        );
        expect(lazy.items, [4, 2]);

        final refreshed = await catalogue.refresh('one');
        expect(refreshed.providerId, 'one');
        catalogue.invalidate('one');
        expect(catalogue.cached('one'), isNull);
      },
    );

    test(
      'isolates provider cache and rejects stale responses after a switch',
      () async {
        await catalogue.loadLive('one');
        await catalogue.switchProvider('two');
        expect(catalogue.cached('one'), isNull);
        await catalogue.loadLive('two');
        expect(catalogue.cached('two')?.providerId, 'two');

        await providers.switchProvider('one');
        final pending = Completer<List<Channel>>();
        one.pendingChannels = pending.future;
        final stale = catalogue.loadLive('one');
        await Future<void>.delayed(Duration.zero);
        await providers.switchProvider('two');
        pending.complete(const []);
        await expectLater(stale, throwsA(isA<ProviderProtocolFailure>()));
      },
    );
  });

  group('CatchupCapabilityService', () {
    final service = CatchupCapabilityService();
    final provider = Provider.create(
      id: 'one',
      name: 'One',
      type: ProviderType.m3u,
      baseUrl: 'https://one.example.test',
    );
    final start = DateTime.utc(2026, 1, 1, 12);
    final end = DateTime.utc(2026, 1, 1, 13);

    test('reports not verified capability and rejects unsupported archive requests', () {
      final capability = service.capabilityFor(provider);
      expect(capability.support, CatchupSupport.notVerified);
      expect(capability.providerId, 'one');
      expect(
        () => service.createArchiveRequest(
          capability: capability,
          contentId: 'channel-1',
          start: start,
          end: end,
          mode: CatchupMode.catchup,
        ),
        throwsA(isA<ProviderProtocolFailure>()),
      );
    });

    test('validates time windows and creates supported archive requests', () {
      const capability = CatchupCapability(
        providerId: 'one',
        support: CatchupSupport.supported,
      );
      expect(
        () => service.createArchiveRequest(
          capability: capability,
          contentId: 'channel-1',
          start: end,
          end: start,
          mode: CatchupMode.timeshift,
        ),
        throwsA(isA<ProviderProtocolFailure>()),
      );
      final request = service.createArchiveRequest(
        capability: capability,
        contentId: 'channel-1',
        start: start,
        end: end,
        mode: CatchupMode.timeshift,
      );
      expect(request.resolvedState, ArchiveResolvedState.resolving);
      expect(request.duration, const Duration(hours: 1));
      expect(request.mode, CatchupMode.timeshift);
    });
  });
}
