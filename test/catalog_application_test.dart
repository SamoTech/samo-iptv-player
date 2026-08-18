import 'package:flutter_riverpod/flutter_riverpod.dart' as riverpod;
import 'package:flutter_test/flutter_test.dart';
import 'package:samo_iptv_player/application/application.dart';
import 'package:samo_iptv_player/domain/domain.dart';

final class _CatalogAdapter implements IptvProviderAdapter {
  _CatalogAdapter()
    : provider = Provider.create(
        id: 'catalog',
        name: 'Catalog',
        type: ProviderType.xtream,
        baseUrl: 'https://catalog.example.test',
      );

  @override
  final Provider provider;

  @override
  Set<ProviderCapability> get capabilities => const {
    ProviderCapability.liveTv,
    ProviderCapability.movies,
    ProviderCapability.series,
    ProviderCapability.epg,
  };

  @override
  Future<ProviderHealth> healthCheck() async =>
      ProviderHealth(providerId: provider.id, isHealthy: true);

  @override
  Future<ProviderSession> authenticate(ProviderCredentials credentials) async =>
      const ProviderSession(providerId: 'catalog', sessionId: 'session');

  @override
  Future<List<Category>> getCategories() async => const [];

  @override
  Future<List<Channel>> getLiveChannels({String? categoryId}) async => [
    const Channel(id: 'c1', providerId: 'catalog', name: 'News Channel'),
  ];

  @override
  Future<List<Movie>> getMovies({String? categoryId}) async => [
    const Movie(id: 'm1', providerId: 'catalog', title: 'News Movie'),
  ];

  @override
  Future<List<Series>> getSeries({String? categoryId}) async => [
    const Series(id: 's1', providerId: 'catalog', title: 'Culture Series'),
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
  }) async => [
    EpgEntry(
      id: 'e1',
      channelId: channelId,
      title: 'Current News',
      startsAt: DateTime.utc(2026, 1, 1, 12),
      endsAt: DateTime.utc(2026, 1, 1, 13),
    ),
  ];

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

void main() {
  test(
    'loads canonical catalogue data and searches without provider DTOs',
    () async {
      final registry = InMemoryProviderRegistry()..register(_CatalogAdapter());
      final container = riverpod.ProviderContainer(
        overrides: [providerRegistryProvider.overrideWithValue(registry)],
      );
      addTearDown(container.dispose);
      final controller = container.read(catalogControllerProvider.notifier);

      await controller.loadLive('catalog');
      await controller.loadMovies('catalog');
      await controller.loadSeries('catalog');
      await controller.loadEpg('catalog', 'c1');
      controller.search('news');

      final state = container.read(catalogControllerProvider);
      expect(state.phase, CatalogPhase.ready);
      expect(state.channels.single.name, 'News Channel');
      expect(state.movies.single.title, 'News Movie');
      expect(state.series.single.title, 'Culture Series');
      expect(state.epg.single.title, 'Current News');
      expect(state.searchResults, hasLength(2));
    },
  );
}
