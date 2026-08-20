import 'dart:async';

import '../application/provider_contract.dart';
import '../application/resolved_stream_resolver.dart';
import '../core/failures.dart';
import '../domain/domain.dart';

abstract interface class XtreamTransport {
  Future<Object?> request(Uri endpoint, {Duration timeout});
}

final class XtreamRequestBuilder {
  XtreamRequestBuilder({required this.baseUrl, required this.credentials});

  final Uri baseUrl;
  final ProviderCredentials credentials;

  Uri playerApi({String? action, Map<String, String> parameters = const {}}) {
    final query = <String, String>{
      'username': credentials.username ?? '',
      'password': credentials.password ?? '',
      ...parameters,
    };
    if (action != null) {
      query['action'] = action;
    }
    return baseUrl.replace(path: '/player_api.php', queryParameters: query);
  }

  Uri streamUrl({
    required String kind,
    required String id,
    String extension = 'ts',
  }) {
    final username = Uri.encodeComponent(credentials.username ?? '');
    final password = Uri.encodeComponent(credentials.password ?? '');
    final safeKind = Uri.encodeComponent(kind);
    final safeId = Uri.encodeComponent(id);
    final safeExtension = Uri.encodeComponent(extension.replaceAll('.', ''));
    return baseUrl.replace(
      path: '/$safeKind/$username/$password/$safeId.$safeExtension',
    );
  }
}

final class XtreamTranslator {
  const XtreamTranslator();

  Category category(Map<String, Object?> raw) {
    final id = _required(raw, 'category_id');
    final name = _required(raw, 'category_name');
    return Category(id: id, name: name, parentId: _text(raw['parent_id']));
  }

  Channel channel(Map<String, Object?> raw, String providerId) {
    final id = _required(raw, 'stream_id');
    final name = _required(raw, 'name');
    final placeholder = Stream.unresolved(id: 'live:$id');
    return Channel(
      id: '$providerId:$id',
      providerId: providerId,
      name: name,
      categoryId: _text(raw['category_id']),
      logoUrl: _optionalHttpUrl(raw['stream_icon']),
      stream: placeholder,
    );
  }

  Movie movie(Map<String, Object?> raw, String providerId) {
    final id = _required(raw, 'stream_id');
    final title = _required(raw, 'name');
    final extension = _text(raw['container_extension']) ?? 'mp4';
    return Movie(
      id: '$providerId:$id',
      providerId: providerId,
      title: title,
      year: _positiveInt(raw['year']),
      rating: _rating(raw['rating'] ?? raw['rating_5based']),
      plot: _text(raw['plot'] ?? raw['description']),
      artworkUrl: _optionalHttpUrl(
        raw['stream_icon'] ?? raw['movie_image'] ?? raw['cover_big'],
      ),
      stream: Stream.unresolved(id: 'movie:$id:$extension'),
    );
  }

  Series series(Map<String, Object?> raw, String providerId) {
    final id = _required(raw, 'series_id');
    return Series(
      id: '$providerId:$id',
      providerId: providerId,
      title: _required(raw, 'name'),
      year: _positiveInt(raw['year'] ?? raw['releaseDate']),
      rating: _rating(raw['rating'] ?? raw['rating_5based']),
      plot: _text(raw['plot']),
      artworkUrl: _optionalHttpUrl(
        raw['cover'] ?? raw['cover_big'] ?? raw['movie_image'],
      ),
    );
  }

  List<Season> seasons(Map<String, Object?> raw, String seriesId) {
    final values = raw['seasons'];
    if (values is! List) {
      return const [];
    }
    final seasons = <Season>[];
    for (final item in values.whereType<Map>()) {
      final number = _positiveInt(
        item['season_number'] ?? item['season'] ?? item['id'],
      );
      if (number == null || seasons.any((season) => season.number == number)) {
        continue;
      }
      seasons.add(
        Season(
          id: '$seriesId:season:$number',
          seriesId: seriesId,
          number: number,
          name: _text(item['name'] ?? item['title']),
        ),
      );
    }
    return List.unmodifiable(seasons);
  }

  List<Episode> episodes(
    Map<String, Object?> raw,
    String seriesId,
    int seasonNumber,
  ) {
    final bySeason = raw['episodes'];
    if (bySeason is! Map) return const [];
    final values = bySeason['$seasonNumber'];
    if (values is! List) {
      return const [];
    }
    final episodes = <Episode>[];
    for (final item in values.whereType<Map>()) {
      final id = _text(item['id']);
      final number = _positiveInt(
        item['episode_num'] ?? item['episode_number'] ?? item['id'],
      );
      if (id == null ||
          number == null ||
          episodes.any((episode) => episode.id == '$seriesId:episode:$id')) {
        continue;
      }
      final details = item['info'] is Map ? (item['info'] as Map) : const {};
      final title =
          _text(item['title'] ?? details['title']) ?? 'Episode $number';
      final extension =
          _text(
            item['container_extension'] ?? details['container_extension'],
          ) ??
          'mp4';
      episodes.add(
        Episode(
          id: '$seriesId:episode:$id',
          seriesId: seriesId,
          seasonId: '$seriesId:season:$seasonNumber',
          number: number,
          title: title,
          stream: Stream.unresolved(id: 'episode:$id:$extension'),
        ),
      );
    }
    return List.unmodifiable(episodes);
  }

  List<EpgEntry> epg(List<Map<String, Object?>> records, String channelId) {
    final entries = <EpgEntry>[];
    for (final raw in records) {
      final start = _timestamp(raw['start_timestamp']);
      final end = _timestamp(raw['stop_timestamp']);
      final title = _text(raw['title']);
      if (start == null || end == null || title == null) continue;
      entries.add(
        EpgEntry(
          id: _text(raw['id']) ?? '$channelId:$start:$title',
          channelId: channelId,
          title: title,
          startsAt: start,
          endsAt: end,
          description: _text(raw['description']),
          category: _text(raw['category']),
        ),
      );
    }
    return List.unmodifiable(entries);
  }

  String _required(Map<String, Object?> raw, String key) {
    final value = _text(raw[key]);
    if (value == null) {
      throw ProviderProtocolFailure('Xtream response is missing $key.');
    }
    return value;
  }

  String? _text(Object? value) {
    final text = value?.toString().trim();
    return text == null || text.isEmpty ? null : text;
  }

  int? _positiveInt(Object? value) {
    final parsed = int.tryParse(value?.toString() ?? '');
    return parsed == null || parsed <= 0 ? null : parsed;
  }

  double? _rating(Object? value) {
    final parsed = double.tryParse(value?.toString() ?? '');
    return parsed == null || parsed < 0 || parsed > 10 ? null : parsed;
  }

  Uri? _optionalHttpUrl(Object? value) {
    final uri = Uri.tryParse(_text(value) ?? '');
    if (uri == null ||
        uri.host.isEmpty ||
        (uri.scheme != 'http' && uri.scheme != 'https')) {
      return null;
    }
    return uri;
  }

  DateTime? _timestamp(Object? value) {
    final seconds = int.tryParse(value?.toString() ?? '');
    return seconds == null || seconds <= 0
        ? null
        : DateTime.fromMillisecondsSinceEpoch(seconds * 1000, isUtc: true);
  }
}

final class XtreamAdapter
    implements IptvProviderAdapter, ProviderInformationSource {
  XtreamAdapter({
    required this.provider,
    required this.transport,
    this.timeout = const Duration(seconds: 15),
  }) : translator = const XtreamTranslator();

  @override
  final Provider provider;
  final XtreamTransport transport;
  final Duration timeout;
  final XtreamTranslator translator;
  ProviderCredentials? _credentials;
  ProviderSession? _session;
  @override
  AccountInfo? accountInfo;
  @override
  ServerInfo? serverInfo;

  @override
  Set<ProviderCapability> get capabilities => const {
    ProviderCapability.liveTv,
    ProviderCapability.movies,
    ProviderCapability.series,
    ProviderCapability.epg,
    ProviderCapability.search,
    ProviderCapability.categories,
    ProviderCapability.serverInfo,
    ProviderCapability.accountInfo,
    ProviderCapability.expiration,
    ProviderCapability.multipleConnections,
  };

  XtreamRequestBuilder get _builder {
    final credentials = _credentials;
    if (credentials == null) throw const ProviderAuthenticationFailure();
    return XtreamRequestBuilder(
      baseUrl: provider.baseUrl,
      credentials: credentials,
    );
  }

  @override
  Future<ProviderSession> authenticate(ProviderCredentials credentials) async {
    if ((credentials.username ?? '').trim().isEmpty ||
        (credentials.password ?? '').isEmpty) {
      throw const ProviderAuthenticationFailure(
        'Xtream credentials are incomplete.',
      );
    }
    _credentials = credentials;
    final response = await _request(_builder.playerApi());
    if (response is! Map) {
      throw const ProviderProtocolFailure(
        'Xtream authentication response was not an object.',
      );
    }
    final userInfo = response['user_info'] is Map
        ? (response['user_info'] as Map)
        : const {};
    final server = response['server_info'] is Map
        ? (response['server_info'] as Map)
        : const {};
    final auth = userInfo['auth'] ?? response['auth'];
    if (auth?.toString() == '0' ||
        response['status']?.toString().toLowerCase() == 'expired') {
      _credentials = null;
      throw const ProviderAuthenticationFailure();
    }
    final rawAccountStatus =
        _text(userInfo['status'] ?? response['status']) ?? 'unknown';
    final serverTimezone = _text(server['timezone']);
    accountInfo = AccountInfo(
      providerId: provider.id,
      status: rawAccountStatus,
      username: _text(userInfo['username']),
      expiresAt: _unixTimestamp(userInfo['exp_date']),
      expirationTimezone: serverTimezone,
      isTrial: _boolish(userInfo['is_trial'] ?? userInfo['trial']) ?? false,
      createdAt: _unixTimestamp(userInfo['created_at'] ?? userInfo['created']),
      activeConnections: _positiveInt(userInfo['active_cons']),
      maxConnections: _positiveInt(userInfo['max_connections']),
    );
    final httpsPort = _positiveInt(server['https_port']);
    serverInfo = ServerInfo(
      providerId: provider.id,
      serverUrl: _optionalHttpUrl(
        server['url'] ?? server['server_url'] ?? response['server_url'],
      ),
      hostname: _text(
        server['host'] ?? server['hostname'] ?? server['server_host'],
      ),
      port: _positiveInt(
        server['port'] ?? server['http_port'] ?? server['https_port'],
      ),
      name: _text(server['server_name']),
      version: _text(server['version']),
      timezone: serverTimezone,
      serverTimestamp: _unixTimestamp(
        server['time_now_ts'] ?? server['timestamp'] ?? server['time_now'],
      ),
      message: _text(server['message'] ?? response['message']),
      status: _text(server['status'] ?? response['status']),
      protocol: httpsPort == null ? 'http' : 'http/https',
      httpsAvailable: httpsPort != null || _boolish(server['https']) == true,
      allowedConnections: _positiveInt(userInfo['max_connections']),
      activeConnections: _positiveInt(userInfo['active_cons']),
      maxConnections: _positiveInt(userInfo['max_connections']),
      capabilities: _stringSet(server['capabilities']),
    );
    _session = ProviderSession(
      providerId: provider.id,
      sessionId: 'xtream:${provider.id}',
    );
    return _session!;
  }

  @override
  Future<ProviderHealth> healthCheck() async {
    try {
      if (_credentials == null) {
        return ProviderHealth(
          providerId: provider.id,
          isHealthy: false,
          message: 'Not authenticated.',
        );
      }
      await _request(_builder.playerApi());
      return ProviderHealth(providerId: provider.id, isHealthy: true);
    } on AppFailure catch (error) {
      return ProviderHealth(
        providerId: provider.id,
        isHealthy: false,
        message: error.code,
      );
    }
  }

  @override
  Future<List<Category>> getCategories() async =>
      _mapList('get_live_categories', (raw, _) => translator.category(raw));

  @override
  Future<List<Channel>> getLiveChannels({String? categoryId}) async {
    final parameters = <String, String>{};
    if (categoryId != null) {
      parameters['category_id'] = categoryId;
    }
    return _mapList(
      'get_live_streams',
      translator.channel,
      parameters: parameters,
    );
  }

  @override
  Future<List<Movie>> getMovies({String? categoryId}) async {
    final parameters = <String, String>{};
    if (categoryId != null) {
      parameters['category_id'] = categoryId;
    }
    return _mapList(
      'get_vod_streams',
      translator.movie,
      parameters: parameters,
    );
  }

  @override
  Future<List<Series>> getSeries({String? categoryId}) async {
    final parameters = <String, String>{};
    if (categoryId != null) {
      parameters['category_id'] = categoryId;
    }
    return _mapList('get_series', translator.series, parameters: parameters);
  }

  Future<Map<String, Object?>> getVodInfo(String vodId) async {
    final response = await _request(
      _builder.playerApi(
        action: 'get_vod_info',
        parameters: {'vod_id': _contentId(vodId)},
      ),
    );
    if (response is! Map) {
      throw const ProviderProtocolFailure(
        'Xtream VOD information response was invalid.',
      );
    }
    return response.cast<String, Object?>();
  }

  Future<Map<String, Object?>> getSimpleDataTable(String streamId) async {
    final response = await _request(
      _builder.playerApi(
        action: 'get_simple_data_table',
        parameters: {'stream_id': _contentId(streamId)},
      ),
    );
    if (response is! Map) {
      throw const ProviderProtocolFailure(
        'Xtream simple data table response was invalid.',
      );
    }
    return response.cast<String, Object?>();
  }

  Future<List<Season>> getSeriesSeasons(String seriesId) async {
    final response = await _request(
      _builder.playerApi(
        action: 'get_series_info',
        parameters: {'series_id': seriesId},
      ),
    );
    if (response is! Map) {
      throw const ProviderProtocolFailure(
        'Xtream series detail response was invalid.',
      );
    }
    return translator.seasons(response.cast<String, Object?>(), seriesId);
  }

  @override
  Future<List<Season>> getSeasons(String seriesId) =>
      getSeriesSeasons(seriesId);

  Future<List<Episode>> getSeriesEpisodes(
    String seriesId,
    int seasonNumber,
  ) async {
    final response = await _request(
      _builder.playerApi(
        action: 'get_series_info',
        parameters: {'series_id': seriesId},
      ),
    );
    if (response is! Map) {
      throw const ProviderProtocolFailure(
        'Xtream series detail response was invalid.',
      );
    }
    return translator.episodes(
      response.cast<String, Object?>(),
      seriesId,
      seasonNumber,
    );
  }

  @override
  Future<List<Episode>> getEpisodes(String seasonId) async {
    final parts = seasonId.split(':season:');
    if (parts.length != 2) {
      throw const ProviderProtocolFailure('Xtream season identity is invalid.');
    }
    return getSeriesEpisodes(parts.first, int.tryParse(parts.last) ?? 0);
  }

  @override
  Future<List<EpgEntry>> getEpg(
    String channelId, {
    DateTime? from,
    DateTime? to,
  }) async {
    final response = await _request(
      _builder.playerApi(
        action: 'get_short_epg',
        parameters: {'stream_id': channelId},
      ),
    );
    if (response is Map && response['epg_listings'] is List) {
      return translator.epg(
        (response['epg_listings'] as List)
            .whereType<Map>()
            .map((value) => value.cast<String, Object?>())
            .toList(),
        channelId,
      );
    }
    if (response is List) {
      return translator.epg(
        response
            .whereType<Map>()
            .map((value) => value.cast<String, Object?>())
            .toList(),
        channelId,
      );
    }
    throw const ProviderProtocolFailure('Xtream EPG response was invalid.');
  }

  @override
  Future<ResolvedPlayback> resolveStream(PlaybackRequest request) async {
    final descriptor = request.stream.id.split(':');
    final kind = descriptor.isNotEmpty && descriptor.first == 'movie'
        ? 'movie'
        : descriptor.isNotEmpty && descriptor.first == 'episode'
        ? 'series'
        : 'live';
    final streamId = descriptor.length > 1 ? descriptor[1] : request.contentId;
    final extension = descriptor.length > 2 ? descriptor[2] : 'ts';
    final resolvedItemType = request.itemType == 'unknown'
        ? kind
        : request.itemType;
    final stream = Stream.create(
      id: request.stream.id,
      url: _builder
          .streamUrl(kind: kind, id: streamId, extension: extension)
          .toString(),
      userAgent: request.stream.userAgent,
      referer: request.stream.referer,
    );
    return ResolvedPlayback(
      providerId: provider.id,
      contentId: request.contentId,
      itemType: resolvedItemType,
      stream: stream,
      resolvedStream: const ResolvedStreamResolver().resolve(
        providerId: provider.id,
        contentId: request.contentId,
        stream: stream,
        streamType: streamTypeForItemType(resolvedItemType),
        providerType: ProviderType.xtream,
      ),
    );
  }

  @override
  Future<void> logout() async {
    _session = null;
    _credentials = null;
    accountInfo = null;
    serverInfo = null;
  }

  String _contentId(String value) {
    final prefix = '${provider.id}:';
    return value.startsWith(prefix) ? value.substring(prefix.length) : value;
  }

  DateTime? _unixTimestamp(Object? raw) {
    final seconds = int.tryParse(raw?.toString() ?? '');
    return seconds == null || seconds <= 0
        ? null
        : DateTime.fromMillisecondsSinceEpoch(seconds * 1000, isUtc: true);
  }

  String? _text(Object? value) {
    final text = value?.toString().trim();
    return text == null || text.isEmpty ? null : text;
  }

  Uri? _optionalHttpUrl(Object? value) {
    final uri = Uri.tryParse(_text(value) ?? '');
    if (uri == null ||
        uri.host.isEmpty ||
        (uri.scheme != 'http' && uri.scheme != 'https')) {
      return null;
    }
    return uri;
  }

  int? _positiveInt(Object? raw) {
    final value = int.tryParse(raw?.toString() ?? '');
    return value == null || value <= 0 ? null : value;
  }

  bool? _boolish(Object? raw) {
    if (raw is bool) return raw;
    switch (raw?.toString().trim().toLowerCase()) {
      case '1':
      case 'true':
      case 'yes':
        return true;
      case '0':
      case 'false':
      case 'no':
        return false;
      default:
        return null;
    }
  }

  Set<String> _stringSet(Object? raw) {
    if (raw is Iterable) {
      return Set.unmodifiable(
        raw
            .map((value) => value.toString().trim())
            .where((value) => value.isNotEmpty),
      );
    }
    if (raw is Map) {
      return Set.unmodifiable(
        raw.entries
            .where((entry) => _boolish(entry.value) != false)
            .map((entry) => entry.key.toString().trim())
            .where((value) => value.isNotEmpty),
      );
    }
    return const {};
  }

  Future<Object?> _request(Uri endpoint) async {
    try {
      return await transport
          .request(endpoint, timeout: timeout)
          .timeout(timeout);
    } on TimeoutException {
      throw const TimeoutFailure();
    } on AppFailure {
      rethrow;
    } catch (_) {
      throw const ProviderNetworkFailure();
    }
  }

  Future<List<T>> _mapList<T>(
    String action,
    T Function(Map<String, Object?>, String) mapper, {
    Map<String, String> parameters = const {},
  }) async {
    final response = await _request(
      _builder.playerApi(action: action, parameters: parameters),
    );
    if (response is! List) {
      throw const ProviderProtocolFailure(
        'Xtream catalogue response was not a list.',
      );
    }
    final values = <T>[];
    for (final item in response.whereType<Map>()) {
      try {
        values.add(mapper(item.cast<String, Object?>(), provider.id));
      } on AppFailure {
        continue;
      }
    }
    return List.unmodifiable(values);
  }
}
