import 'package:flutter_riverpod/flutter_riverpod.dart' as riverpod;

import '../core/failures.dart';
import '../domain/models.dart';
import 'provider_application.dart';
import 'provider_architecture.dart';
import 'provider_contract.dart';

final catalogControllerProvider =
    riverpod.NotifierProvider<CatalogController, CatalogState>(
      CatalogController.new,
    );

enum CatalogPhase { idle, loading, ready, error }

final class CatalogState {
  const CatalogState({
    this.phase = CatalogPhase.idle,
    this.providerId,
    this.categories = const [],
    this.channels = const [],
    this.movies = const [],
    this.series = const [],
    this.seasons = const [],
    this.episodes = const [],
    this.epg = const [],
    this.query = '',
    this.lastError,
  });

  final CatalogPhase phase;
  final String? providerId;
  final List<Category> categories;
  final List<Channel> channels;
  final List<Movie> movies;
  final List<Series> series;
  final List<Season> seasons;
  final List<Episode> episodes;
  final List<EpgEntry> epg;
  final String query;
  final AppFailure? lastError;

  List<Object> get searchResults {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return [...channels, ...movies, ...series];
    return [
      ...channels.where((item) => item.name.toLowerCase().contains(normalized)),
      ...movies.where((item) => item.title.toLowerCase().contains(normalized)),
      ...series.where((item) => item.title.toLowerCase().contains(normalized)),
    ];
  }

  CatalogState copyWith({
    CatalogPhase? phase,
    String? providerId,
    List<Category>? categories,
    List<Channel>? channels,
    List<Movie>? movies,
    List<Series>? series,
    List<Season>? seasons,
    List<Episode>? episodes,
    List<EpgEntry>? epg,
    String? query,
    AppFailure? lastError,
    bool clearError = false,
  }) => CatalogState(
    phase: phase ?? this.phase,
    providerId: providerId ?? this.providerId,
    categories: categories ?? this.categories,
    channels: channels ?? this.channels,
    movies: movies ?? this.movies,
    series: series ?? this.series,
    seasons: seasons ?? this.seasons,
    episodes: episodes ?? this.episodes,
    epg: epg ?? this.epg,
    query: query ?? this.query,
    lastError: clearError ? null : lastError ?? this.lastError,
  );
}

class CatalogController extends riverpod.Notifier<CatalogState> {
  late ProviderApplicationService _providers;
  late ProviderResultGuard _guard;

  @override
  CatalogState build() {
    _providers = ref.read(providerApplicationServiceProvider);
    _guard = ProviderResultGuard(_providers.registry);
    return const CatalogState();
  }

  Future<void> loadCategories(String providerId) async {
    await _run(providerId, () async {
      final generation = _guard.capture(providerId);
      final categories = await _adapter(providerId).getCategories();
      _accept(providerId, generation, categories);
      state = state.copyWith(
        providerId: providerId,
        categories: categories,
        phase: CatalogPhase.ready,
        clearError: true,
      );
    });
  }

  Future<void> loadLive(String providerId, {String? categoryId}) async {
    await _run(providerId, () async {
      final generation = _guard.capture(providerId);
      final adapter = _adapter(providerId);
      final channels = await adapter.getLiveChannels(categoryId: categoryId);
      _accept(providerId, generation, channels);
      state = state.copyWith(
        phase: CatalogPhase.ready,
        providerId: providerId,
        channels: channels,
        clearError: true,
      );
    });
  }

  Future<void> loadMovies(String providerId, {String? categoryId}) async {
    await _run(providerId, () async {
      final generation = _guard.capture(providerId);
      final movies = await _adapter(providerId)
          .getMovies(categoryId: categoryId);
      _accept(providerId, generation, movies);
      state = state.copyWith(
        phase: CatalogPhase.ready,
        providerId: providerId,
        movies: movies,
        clearError: true,
      );
    });
  }

  Future<void> loadSeries(String providerId, {String? categoryId}) async {
    await _run(providerId, () async {
      final generation = _guard.capture(providerId);
      final series = await _adapter(providerId)
          .getSeries(categoryId: categoryId);
      _accept(providerId, generation, series);
      state = state.copyWith(
        phase: CatalogPhase.ready,
        providerId: providerId,
        series: series,
        clearError: true,
      );
    });
  }

  Future<void> loadSeasons(String providerId, String seriesId) async {
    await _run(providerId, () async {
      final generation = _guard.capture(providerId);
      final seasons = await _adapter(providerId).getSeasons(seriesId);
      _accept(providerId, generation, seasons);
      state = state.copyWith(
        providerId: providerId,
        seasons: seasons,
        phase: CatalogPhase.ready,
        clearError: true,
      );
    });
  }

  Future<void> loadEpisodes(String providerId, String seasonId) async {
    await _run(providerId, () async {
      final generation = _guard.capture(providerId);
      final episodes = await _adapter(providerId).getEpisodes(seasonId);
      _accept(providerId, generation, episodes);
      state = state.copyWith(
        providerId: providerId,
        episodes: episodes,
        phase: CatalogPhase.ready,
        clearError: true,
      );
    });
  }

  Future<void> loadEpg(
    String providerId,
    String channelId, {
    DateTime? from,
    DateTime? to,
  }) async {
    await _run(providerId, () async {
      final generation = _guard.capture(providerId);
      final epg = await _adapter(providerId)
          .getEpg(channelId, from: from, to: to);
      _accept(providerId, generation, epg);
      state = state.copyWith(
        phase: CatalogPhase.ready,
        providerId: providerId,
        epg: epg,
        clearError: true,
      );
    });
  }

  void search(String query) => state = state.copyWith(query: query);

  T _accept<T>(
    String providerId,
    ProviderRequestGeneration generation,
    T value,
  ) {
    if (_providers.registry.activeProviderId == null) {
      if (!_providers.registry.isCurrent(
        providerId,
        generation.providerGeneration,
      )) {
        throw const ProviderProtocolFailure(
          'The provider changed before the result completed.',
        );
      }
      return value;
    }
    return _guard.accept(providerId, generation, value);
  }

  IptvProviderAdapter _adapter(String providerId) {
    final adapter = _providers.registry.find(providerId);
    if (adapter == null) {
      throw const ProviderProtocolFailure('The provider is not registered.');
    }
    return adapter;
  }

  Future<void> _run(String providerId, Future<void> Function() action) async {
    state = state.copyWith(phase: CatalogPhase.loading, clearError: true);
    try {
      await action();
    } on AppFailure catch (error) {
      state = state.copyWith(phase: CatalogPhase.error, lastError: error);
      rethrow;
    } catch (error) {
      final failure = ProviderProtocolFailure(error.toString());
      state = state.copyWith(phase: CatalogPhase.error, lastError: failure);
      throw failure;
    }
  }
}
