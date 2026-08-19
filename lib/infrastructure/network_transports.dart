import 'dart:convert';

import 'package:http/http.dart' as http;

import '../application/provider_architecture.dart';
import '../application/provider_contract.dart';
import '../application/resolved_stream_resolver.dart';
import '../core/failures.dart';
import '../domain/models.dart';
import 'mag.dart';
import 'm3u.dart';
import 'xtream.dart';
import 'safe_http_transport.dart';

final class HttpM3uSourceLoader implements M3uSourceLoader {
  HttpM3uSourceLoader({
    http.Client? client,
    SafeHttpTransport? transport,
    this.timeout = const Duration(seconds: 20),
    this.maxBytes = 50 * 1024 * 1024,
  }) : _transport = transport ?? SafeHttpTransport(client: client);

  final SafeHttpTransport _transport;
  final Duration timeout;
  final int maxBytes;

  @override
  Future<String> load(Uri source) async {
    try {
      final response = await _transport.send(
        HttpTransportRequest(
          method: 'GET',
          uri: source,
          timeout: timeout,
          maxBytes: maxBytes,
          maxRetries: 0,
          followRedirects: false,
        ),
      );
      if (!response.isSuccess) {
        throw ProviderNetworkFailure(
          'M3U source returned HTTP ${response.statusCode}.',
        );
      }
      return utf8.decode(response.bodyBytes);
    } on HttpTransportFailure catch (error) {
      throw ProviderNetworkFailure(
        'M3U source request failed (${error.kind}; ${error.requestId}).',
      );
    } on AppFailure {
      rethrow;
    } on FormatException catch (error) {
      throw ProviderProtocolFailure('M3U source was not valid UTF-8: $error');
    } catch (error) {
      throw ProviderNetworkFailure('M3U source request failed: $error');
    }
  }
}

final class HttpXtreamTransport implements XtreamTransport {
  HttpXtreamTransport({
    http.Client? client,
    SafeHttpTransport? transport,
    this.maxBytes = 5 * 1024 * 1024,
  }) : _transport = transport ?? SafeHttpTransport(client: client);

  final SafeHttpTransport _transport;
  final int maxBytes;

  @override
  Future<Object?> request(
    Uri endpoint, {
    Duration timeout = const Duration(seconds: 15),
  }) async {
    try {
      final response = await _transport.send(
        HttpTransportRequest(
          method: 'GET',
          uri: endpoint,
          timeout: timeout,
          maxBytes: maxBytes,
          maxRetries: 0,
          followRedirects: false,
        ),
      );
      if (!response.isSuccess) {
        throw ProviderNetworkFailure(
          'Xtream endpoint returned HTTP ${response.statusCode}.',
        );
      }
      if (response.bodyBytes.isEmpty) return const <String, Object?>{};
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on HttpTransportFailure catch (error) {
      throw ProviderNetworkFailure(
        'Xtream request failed (${error.kind}; ${error.requestId}).',
      );
    } on AppFailure {
      rethrow;
    } on FormatException catch (error) {
      throw ProviderProtocolFailure(
        'Xtream response was not valid JSON: $error',
      );
    } catch (error) {
      throw ProviderNetworkFailure('Xtream request failed: $error');
    }
  }
}

/// A deliberately explicit MAG boundary. Stalker portals vary by vendor and
/// require an authorized, portal-specific trace before production requests can
/// be implemented safely. It never pretends to validate a portal.
final class EvidenceBoundedMagTransport implements MagTransport {
  const EvidenceBoundedMagTransport();

  ProviderNetworkFailure get _unsupported => const ProviderNetworkFailure(
    'MAG/Stalker transport requires an authorized portal-specific implementation; production compatibility is not verified.',
  );

  @override
  Future<Map<String, Object?>> handshake({
    required Uri portal,
    required String macAddress,
  }) async {
    throw _unsupported;
  }

  @override
  Future<List<Map<String, Object?>>> liveCategories({
    required Uri portal,
    required String token,
  }) async {
    throw _unsupported;
  }

  @override
  Future<List<Map<String, Object?>>> liveChannels({
    required Uri portal,
    required String token,
  }) async {
    throw _unsupported;
  }

  @override
  Future<List<Map<String, Object?>>> epg({
    required Uri portal,
    required String token,
    required String channelId,
  }) async {
    throw _unsupported;
  }

  @override
  Future<String> streamUrl({
    required Uri portal,
    required String token,
    required String channelId,
  }) async {
    throw _unsupported;
  }
}

final class M3uProviderAdapter implements IptvProviderAdapter {
  M3uProviderAdapter({
    required this.provider,
    required this.source,
    required this.sourceAdapter,
  });

  @override
  final Provider provider;
  final Uri source;
  final M3uSourceAdapter sourceAdapter;
  M3uParsedPlaylist? _playlist;

  @override
  Set<ProviderCapability> get capabilities => const {
    ProviderCapability.liveTv,
    ProviderCapability.categories,
    ProviderCapability.search,
  };

  @override
  Future<ProviderSession> authenticate(ProviderCredentials credentials) async {
    _playlist = await sourceAdapter.load(source, providerId: provider.id);
    return ProviderSession(
      providerId: provider.id,
      sessionId: 'm3u:${provider.id}',
    );
  }

  @override
  Future<ProviderHealth> healthCheck() async {
    try {
      if (_playlist == null) {
        await authenticate(const ProviderCredentials());
      }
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
  Future<List<Category>> getCategories() async {
    final playlist = await _ensurePlaylist();
    final names = <String>{
      for (final channel in playlist.channels)
        if (channel.categoryId != null) channel.categoryId!,
    };
    return List.unmodifiable(
      names.map((name) => Category(id: name, name: name)),
    );
  }

  @override
  Future<List<Channel>> getLiveChannels({String? categoryId}) async {
    final channels = (await _ensurePlaylist()).channels;
    if (categoryId == null || categoryId.trim().isEmpty) {
      return channels;
    }
    return List.unmodifiable(
      channels.where((channel) => channel.categoryId == categoryId),
    );
  }

  @override
  Future<List<Movie>> getMovies({String? categoryId}) async =>
      _unsupportedCatalog(
        'M3U playlists do not expose a typed movie catalogue.',
      );

  @override
  Future<List<Series>> getSeries({String? categoryId}) async =>
      _unsupportedCatalog(
        'M3U playlists do not expose a typed series catalogue.',
      );

  @override
  Future<List<Season>> getSeasons(String seriesId) async =>
      _unsupportedCatalog('M3U playlists do not expose seasons.');

  @override
  Future<List<Episode>> getEpisodes(String seasonId) async =>
      _unsupportedCatalog('M3U playlists do not expose episodes.');

  @override
  Future<List<EpgEntry>> getEpg(
    String channelId, {
    DateTime? from,
    DateTime? to,
  }) async => const [];

  @override
  Future<ResolvedPlayback> resolveStream(PlaybackRequest request) async {
    final playlist = await _ensurePlaylist();
    final channel = playlist.channels.where(
      (item) => item.id == request.contentId,
    );
    if (channel.isEmpty || channel.first.stream == null) {
      throw const ProviderProtocolFailure('M3U channel was not found.');
    }
    final sourceStream = channel.first.stream!;
    final sourceUrl = sourceStream.url;
    if (sourceUrl == null) {
      throw const ProviderProtocolFailure(
        'M3U stream has not been resolved to a media URL.',
      );
    }
    final metadata = playlist.transportMetadata[sourceStream.id];
    final stream = Stream(
      id: sourceStream.id,
      url: sourceUrl,
      userAgent: metadata?.userAgent ?? sourceStream.userAgent,
      referer: metadata?.referer ?? sourceStream.referer,
    );
    return ResolvedPlayback(
      providerId: provider.id,
      contentId: request.contentId,
      stream: stream,
      itemType: request.itemType,
      resolvedStream: const ResolvedStreamResolver().resolve(
        providerId: provider.id,
        contentId: request.contentId,
        stream: stream,
        streamType: streamTypeForItemType(request.itemType),
        providerType: ProviderType.m3u,
      ),
    );
  }

  @override
  Future<void> logout() async {
    _playlist = null;
  }

  Future<M3uParsedPlaylist> _ensurePlaylist() async {
    final current = _playlist;
    if (current != null) return current;
    await authenticate(const ProviderCredentials());
    return _playlist!;
  }

  Future<List<T>> _unsupportedCatalog<T>(String message) async {
    throw ProviderProtocolFailure(message);
  }
}

final class HttpProviderFactory implements ProviderFactory {
  HttpProviderFactory({http.Client? client})
    : _client = client ?? http.Client();

  final http.Client _client;

  @override
  IptvProviderAdapter create(ProviderConfiguration configuration) {
    final provider = configuration.asProvider;
    return switch (configuration.type) {
      ProviderType.m3u => M3uProviderAdapter(
        provider: provider,
        source: configuration.baseUrl,
        sourceAdapter: M3uSourceAdapter(
          loader: HttpM3uSourceLoader(client: _client),
        ),
      ),
      ProviderType.xtream => XtreamAdapter(
        provider: provider,
        transport: HttpXtreamTransport(client: _client),
      ),
      ProviderType.magStalker => MagAdapter(
        provider: provider,
        profile: MagPortalProfile.create(configuration.baseUrl.toString()),
        transport: const EvidenceBoundedMagTransport(),
      ),
      ProviderType.ministra ||
      ProviderType.trustedPlugin => throw UnsupportedPlatformFailure(
        'This provider type has no verified production adapter.',
      ),
    };
  }
}
