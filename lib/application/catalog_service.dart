import '../core/failures.dart';
import '../domain/models.dart';
import 'provider_application.dart';
import 'provider_contract.dart';

final class CataloguePage<T> {
  const CataloguePage({
    required this.items,
    required this.offset,
    required this.hasMore,
  });

  final List<T> items;
  final int offset;
  final bool hasMore;
}

final class CatalogueSnapshot {
  const CatalogueSnapshot({
    required this.providerId,
    this.categories = const [],
    this.channels = const [],
    this.movies = const [],
    this.series = const [],
    this.epg = const [],
    this.updatedAt,
  });

  final String providerId;
  final List<Category> categories;
  final List<Channel> channels;
  final List<Movie> movies;
  final List<Series> series;
  final List<EpgEntry> epg;
  final DateTime? updatedAt;

  CatalogueSnapshot copyWith({
    List<Category>? categories,
    List<Channel>? channels,
    List<Movie>? movies,
    List<Series>? series,
    List<EpgEntry>? epg,
  }) => CatalogueSnapshot(
    providerId: providerId,
    categories: categories ?? this.categories,
    channels: channels ?? this.channels,
    movies: movies ?? this.movies,
    series: series ?? this.series,
    epg: epg ?? this.epg,
    updatedAt: DateTime.now().toUtc(),
  );
}

/// Provider-scoped control-plane catalogue cache and concurrency boundary.
final class CatalogueService {
  CatalogueService({required this.providers});

  final ProviderApplicationService providers;
  final Map<String, CatalogueSnapshot> _cache = {};
  final Map<String, int> _generations = {};

  CatalogueSnapshot? cached(String providerId) => _cache[providerId];

  Future<List<Category>> loadCategories(String providerId) async {
    final generation = _begin(providerId);
    final values = await _adapter(providerId).getCategories();
    _accept(providerId, generation);
    _cache[providerId] =
        (_cache[providerId] ?? CatalogueSnapshot(providerId: providerId))
            .copyWith(categories: values);
    return List.unmodifiable(values);
  }

  Future<CataloguePage<Channel>> loadLive(
    String providerId, {
    String? categoryId,
    int offset = 0,
    int? limit,
  }) async {
    final generation = _begin(providerId);
    final values = await _adapter(providerId)
        .getLiveChannels(categoryId: categoryId);
    _accept(providerId, generation);
    _cache[providerId] =
        (_cache[providerId] ?? CatalogueSnapshot(providerId: providerId))
            .copyWith(channels: values);
    return _page(values, offset, limit);
  }

  Future<CataloguePage<Movie>> loadVod(
    String providerId, {
    String? categoryId,
    int offset = 0,
    int? limit,
  }) async {
    final generation = _begin(providerId);
    final values = await _adapter(providerId).getMovies(categoryId: categoryId);
    _accept(providerId, generation);
    _cache[providerId] =
        (_cache[providerId] ?? CatalogueSnapshot(providerId: providerId))
            .copyWith(movies: values);
    return _page(values, offset, limit);
  }

  Future<CataloguePage<Series>> loadSeries(
    String providerId, {
    String? categoryId,
    int offset = 0,
    int? limit,
  }) async {
    final generation = _begin(providerId);
    final values = await _adapter(providerId).getSeries(categoryId: categoryId);
    _accept(providerId, generation);
    _cache[providerId] =
        (_cache[providerId] ?? CatalogueSnapshot(providerId: providerId))
            .copyWith(series: values);
    return _page(values, offset, limit);
  }

  Future<List<EpgEntry>> loadEpg(
    String providerId,
    String channelId, {
    DateTime? from,
    DateTime? to,
  }) async {
    final generation = _begin(providerId);
    final values = await _adapter(providerId)
        .getEpg(channelId, from: from, to: to);
    _accept(providerId, generation);
    _cache[providerId] =
        (_cache[providerId] ?? CatalogueSnapshot(providerId: providerId))
            .copyWith(epg: values);
    return List.unmodifiable(values);
  }

  Future<CatalogueSnapshot> refresh(String providerId) async {
    invalidate(providerId);
    await loadCategories(providerId);
    await loadLive(providerId);
    await loadVod(providerId);
    await loadSeries(providerId);
    return _cache[providerId] ?? CatalogueSnapshot(providerId: providerId);
  }

  void invalidate(String providerId) {
    _cache.remove(providerId);
    _generations[providerId] = (_generations[providerId] ?? 0) + 1;
  }

  void clearCache() {
    for (final providerId in _cache.keys.toList()) {
      invalidate(providerId);
    }
  }

  Future<void> switchProvider(String providerId) async {
    await providers.switchProvider(providerId);
    clearCache();
  }

  List<Object> search(String providerId, String query) {
    final snapshot = _cache[providerId];
    if (snapshot == null) return const [];
    final needle = query.trim().toLowerCase();
    if (needle.isEmpty) {
      return [...snapshot.channels, ...snapshot.movies, ...snapshot.series];
    }
    return [
      ...snapshot.channels.where(
        (item) => item.name.toLowerCase().contains(needle),
      ),
      ...snapshot.movies.where(
        (item) => item.title.toLowerCase().contains(needle),
      ),
      ...snapshot.series.where(
        (item) => item.title.toLowerCase().contains(needle),
      ),
    ];
  }

  List<T> filter<T>(Iterable<T> values, bool Function(T item) predicate) =>
      List.unmodifiable(values.where(predicate));

  List<T> category<T>(
    Iterable<T> values,
    String? categoryId,
    String? Function(T item) read,
  ) => categoryId == null || categoryId.trim().isEmpty
      ? List.unmodifiable(values)
      : List.unmodifiable(values.where((item) => read(item) == categoryId));

  CataloguePage<T> paginate<T>(
    Iterable<T> values, {
    int offset = 0,
    int limit = 50,
  }) => _page(values.toList(growable: false), offset, limit);

  Future<CataloguePage<T>> lazyLoad<T>(
    Future<CataloguePage<T>> Function({required int offset, required int limit})
    loadPage, {
    int offset = 0,
    int limit = 50,
  }) => loadPage(offset: offset, limit: limit);

  int _begin(String providerId) {
    final next = (_generations[providerId] ?? 0) + 1;
    _generations[providerId] = next;
    return next;
  }

  void _accept(String providerId, int generation) {
    if (_generations[providerId] != generation ||
        (providers.registry.activeProviderId != null &&
            providers.registry.activeProviderId != providerId)) {
      throw const ProviderProtocolFailure(
        'The provider changed before the catalogue result completed.',
      );
    }
  }

  IptvProviderAdapter _adapter(String providerId) {
    final adapter = providers.registry.find(providerId);
    if (adapter == null) {
      throw const ProviderProtocolFailure('The provider is not registered.');
    }
    return adapter;
  }

  CataloguePage<T> _page<T>(List<T> values, int offset, int? limit) {
    final safeOffset = offset < 0 ? 0 : offset;
    final safeLimit = limit == null || limit <= 0 ? values.length : limit;
    if (safeOffset >= values.length) {
      return CataloguePage(items: const [], offset: safeOffset, hasMore: false);
    }
    final end = (safeOffset + safeLimit).clamp(safeOffset, values.length);
    return CataloguePage(
      items: List.unmodifiable(values.sublist(safeOffset, end)),
      offset: safeOffset,
      hasMore: end < values.length,
    );
  }
}
