import '../core/failures.dart';
import '../domain/domain.dart';
import '../application/provider_contract.dart';
import '../application/resolved_stream_resolver.dart';

enum MagSessionState {
  noSession,
  authenticating,
  authenticated,
  authenticationFailed,
  expired,
}

final class MagPortalProfile {
  const MagPortalProfile({required this.portal, this.userAgent});

  final Uri portal;
  final String? userAgent;

  factory MagPortalProfile.create(String rawPortal, {String? userAgent}) {
    final normalized = rawPortal.trim().replaceFirst(RegExp(r'/+$'), '');
    final uri = Uri.tryParse(normalized);
    if (uri == null ||
        uri.host.isEmpty ||
        (uri.scheme != 'http' && uri.scheme != 'https')) {
      throw ArgumentError('MAG portal must be a valid HTTP(S) URL.');
    }
    return MagPortalProfile(portal: uri, userAgent: userAgent?.trim());
  }
}

final class MagHandshake {
  const MagHandshake({required this.token, required this.expiresAt});

  final String token;
  final DateTime expiresAt;
}

abstract interface class MagTransport {
  Future<Map<String, Object?>> handshake({
    required Uri portal,
    required String macAddress,
  });
  Future<List<Map<String, Object?>>> liveCategories({
    required Uri portal,
    required String token,
  });
  Future<List<Map<String, Object?>>> liveChannels({
    required Uri portal,
    required String token,
  });
  Future<List<Map<String, Object?>>> epg({
    required Uri portal,
    required String token,
    required String channelId,
  });
  Future<String> streamUrl({
    required Uri portal,
    required String token,
    required String channelId,
  });
}

final class MagAdapter implements IptvProviderAdapter {
  MagAdapter({
    required this.provider,
    required this.profile,
    required this.transport,
  });

  @override
  final Provider provider;
  final MagPortalProfile profile;
  final MagTransport transport;
  MagHandshake? _handshake;
  MagSessionState _state = MagSessionState.noSession;

  MagSessionState get sessionState => _state;
  bool get isProductionCompatibilityVerified => false;

  @override
  Set<ProviderCapability> get capabilities => const {
    ProviderCapability.liveTv,
    ProviderCapability.epg,
    ProviderCapability.search,
    ProviderCapability.categories,
  };

  String get _token {
    final handshake = _handshake;
    if (handshake == null ||
        DateTime.now().toUtc().isAfter(handshake.expiresAt)) {
      throw const ProviderAuthenticationFailure(
        'MAG session is not authenticated.',
      );
    }
    return handshake.token;
  }

  @override
  Future<ProviderSession> authenticate(ProviderCredentials credentials) async {
    final mac = credentials.macAddress?.trim();
    if (mac == null || mac.isEmpty) {
      _state = MagSessionState.authenticationFailed;
      throw const ProviderAuthenticationFailure(
        'MAG MAC identity is required.',
      );
    }
    _state = MagSessionState.authenticating;
    try {
      final response = await transport.handshake(
        portal: profile.portal,
        macAddress: mac,
      );
      final token = response['token']?.toString().trim();
      if (token == null || token.isEmpty) {
        throw const ProviderAuthenticationFailure(
          'MAG handshake did not return a token.',
        );
      }
      _handshake = MagHandshake(
        token: token,
        expiresAt: DateTime.now().toUtc().add(const Duration(minutes: 10)),
      );
      _state = MagSessionState.authenticated;
      return ProviderSession(
        providerId: provider.id,
        sessionId: 'mag:${provider.id}',
      );
    } on AppFailure {
      _state = MagSessionState.authenticationFailed;
      rethrow;
    } catch (_) {
      _state = MagSessionState.authenticationFailed;
      throw const ProviderNetworkFailure();
    }
  }

  @override
  Future<ProviderHealth> healthCheck() async {
    try {
      final token = _token;
      await transport.liveCategories(portal: profile.portal, token: token);
      return ProviderHealth(providerId: provider.id, isHealthy: true);
    } on AppFailure catch (error) {
      return ProviderHealth(
        providerId: provider.id,
        isHealthy: false,
        message: error.code,
      );
    } catch (_) {
      return ProviderHealth(
        providerId: provider.id,
        isHealthy: false,
        message: 'network',
      );
    }
  }

  @override
  Future<List<Category>> getCategories() async {
    final records = await transport.liveCategories(
      portal: profile.portal,
      token: _token,
    );
    return List.unmodifiable(
      records.map((record) {
        final id = record['id']?.toString().trim();
        final name =
            record['title']?.toString().trim() ??
            record['name']?.toString().trim();
        if (id == null || id.isEmpty || name == null || name.isEmpty) {
          throw const ProviderProtocolFailure(
            'MAG category record is invalid.',
          );
        }
        return Category(id: id, name: name);
      }),
    );
  }

  @override
  Future<List<Channel>> getLiveChannels({String? categoryId}) async {
    final records = await transport.liveChannels(
      portal: profile.portal,
      token: _token,
    );
    final channels = <Channel>[];
    for (final record in records) {
      final id = record['id']?.toString().trim();
      final name =
          record['name']?.toString().trim() ??
          record['title']?.toString().trim();
      if (id == null || id.isEmpty || name == null || name.isEmpty) continue;
      if (categoryId != null &&
          record['category_id']?.toString() != categoryId) {
        continue;
      }
      channels.add(
        Channel(
          id: '${provider.id}:$id',
          providerId: provider.id,
          name: name,
          categoryId: record['category_id']?.toString(),
          stream: Stream.create(
            id: 'mag:$id',
            url: 'https://unresolved.invalid/mag/$id',
          ),
        ),
      );
    }
    return List.unmodifiable(channels);
  }

  @override
  Future<List<EpgEntry>> getEpg(
    String channelId, {
    DateTime? from,
    DateTime? to,
  }) async {
    final records = await transport.epg(
      portal: profile.portal,
      token: _token,
      channelId: channelId,
    );
    final entries = <EpgEntry>[];
    for (final record in records) {
      final start = DateTime.tryParse(record['start']?.toString() ?? '')
          ?.toUtc();
      final end = DateTime.tryParse(record['end']?.toString() ?? '')?.toUtc();
      final title = record['title']?.toString().trim();
      if (start == null ||
          end == null ||
          title == null ||
          title.isEmpty ||
          !end.isAfter(start)) {
        continue;
      }
      entries.add(
        EpgEntry(
          id: '$channelId:${entries.length}',
          channelId: channelId,
          title: title,
          startsAt: start,
          endsAt: end,
          description: record['description']?.toString(),
        ),
      );
    }
    return List.unmodifiable(entries);
  }

  @override
  Future<List<Movie>> getMovies({String? categoryId}) async =>
      throw const UnsupportedPlatformFailure(
        'MAG VOD is not claimed by the evidence-bounded adapter.',
      );

  @override
  Future<List<Series>> getSeries({String? categoryId}) async =>
      throw const UnsupportedPlatformFailure(
        'MAG Series is not claimed by the evidence-bounded adapter.',
      );

  @override
  Future<List<Season>> getSeasons(String seriesId) async =>
      throw const UnsupportedPlatformFailure('MAG Seasons are not claimed.');

  @override
  Future<List<Episode>> getEpisodes(String seasonId) async =>
      throw const UnsupportedPlatformFailure('MAG Episodes are not claimed.');

  @override
  Future<ResolvedPlayback> resolveStream(PlaybackRequest request) async {
    final channelId = request.stream.id.replaceFirst('mag:', '');
    final url = await transport.streamUrl(
      portal: profile.portal,
      token: _token,
      channelId: channelId,
    );
    final validated = const StreamUrlValidator().validate(url);
    final stream = Stream.create(
      id: request.stream.id,
      url: validated.toString(),
    );
    return ResolvedPlayback(
      providerId: provider.id,
      contentId: request.contentId,
      itemType: request.itemType,
      stream: stream,
      resolvedStream: const ResolvedStreamResolver().resolve(
        providerId: provider.id,
        contentId: request.contentId,
        stream: stream,
        streamType: streamTypeForItemType(request.itemType),
        providerType: ProviderType.magStalker,
      ),
    );
  }

  @override
  Future<void> logout() async {
    _handshake = null;
    _state = MagSessionState.noSession;
  }
}

final class DeterministicMagProtocolLab {
  const DeterministicMagProtocolLab();

  MagHandshake handshake(String macAddress) {
    if (macAddress.trim().isEmpty) {
      throw const ProviderAuthenticationFailure('Fixture MAC is empty.');
    }
    return MagHandshake(token: 'fixture-token', expiresAt: DateTime.utc(2099));
  }

  List<Map<String, Object?>> liveChannels() => const [
    {'id': '100', 'name': 'Fixture News', 'category_id': 'news'},
    {'id': '101', 'name': 'Fixture Culture', 'category_id': 'culture'},
  ];
}
