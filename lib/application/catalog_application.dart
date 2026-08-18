import 'package:flutter_riverpod/flutter_riverpod.dart' as riverpod;

import '../core/failures.dart';
import '../domain/models.dart';
import 'provider_application.dart';
import 'provider_contract.dart';

final catalogControllerProvider =
    riverpod.NotifierProvider<CatalogController, CatalogState>(
      CatalogController.new,
    );

enum CatalogPhase { idle, loading, ready, error }

final class CatalogState {
  const CatalogState({
    this.phase = CatalogPhase.idle,
    this.channels = const [],
    this.movies = const [],
    this.series = const [],
    this.epg = const [],
    this.query = '',
    this.lastError,
  });

  final CatalogPhase phase;
  final List<Channel> channels;
  final List<Movie> movies;
  final List<Series> series;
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
    List<Channel>? channels,
    List<Movie>? movies,
    List<Series>? series,
    List<EpgEntry>? epg,
    String? query,
    AppFailure? lastError,
    bool clearError = false,
  }) => CatalogState(
    phase: phase ?? this.phase,
    channels: channels ?? this.channels,
    movies: movies ?? this.movies,
    series: series ?? this.series,
    epg: epg ?? this.epg,
    query: query ?? this.query,
    lastError: clearError ? null : lastError ?? this.lastError,
  );
}

class CatalogController extends riverpod.Notifier<CatalogState> {
  late ProviderApplicationService _providers;

  @override
  CatalogState build() {
    _providers = ref.read(providerApplicationServiceProvider);
    return const CatalogState();
  }

  Future<void> loadLive(String providerId, {String? categoryId}) async {
    await _run(() async {
      final adapter = _adapter(providerId);
      final channels = await adapter.getLiveChannels(categoryId: categoryId);
      state = state.copyWith(
        phase: CatalogPhase.ready,
        channels: channels,
        clearError: true,
      );
    });
  }

  Future<void> loadMovies(String providerId, {String? categoryId}) async {
    await _run(() async {
      final movies = await _adapter(providerId)
          .getMovies(categoryId: categoryId);
      state = state.copyWith(
        phase: CatalogPhase.ready,
        movies: movies,
        clearError: true,
      );
    });
  }

  Future<void> loadSeries(String providerId, {String? categoryId}) async {
    await _run(() async {
      final series = await _adapter(providerId)
          .getSeries(categoryId: categoryId);
      state = state.copyWith(
        phase: CatalogPhase.ready,
        series: series,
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
    await _run(() async {
      final epg = await _adapter(providerId)
          .getEpg(channelId, from: from, to: to);
      state = state.copyWith(
        phase: CatalogPhase.ready,
        epg: epg,
        clearError: true,
      );
    });
  }

  void search(String query) => state = state.copyWith(query: query);

  IptvProviderAdapter _adapter(String providerId) {
    final adapter = _providers.registry.find(providerId);
    if (adapter == null) {
      throw const ProviderProtocolFailure('The provider is not registered.');
    }
    return adapter;
  }

  Future<void> _run(Future<void> Function() action) async {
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
