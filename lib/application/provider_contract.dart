import '../core/failures.dart';
import '../domain/domain.dart';

abstract interface class ProviderInformationSource {
  ServerInfo? get serverInfo;
  AccountInfo? get accountInfo;
}

abstract interface class IptvProviderAdapter {
  Provider get provider;
  Set<ProviderCapability> get capabilities;

  Future<ProviderHealth> healthCheck();

  Future<ProviderSession> authenticate(ProviderCredentials credentials);

  Future<List<Category>> getCategories();

  Future<List<Channel>> getLiveChannels({String? categoryId});

  Future<List<Movie>> getMovies({String? categoryId});

  Future<List<Series>> getSeries({String? categoryId});

  Future<List<Season>> getSeasons(String seriesId);

  Future<List<Episode>> getEpisodes(String seasonId);

  Future<List<EpgEntry>> getEpg(
    String channelId, {
    DateTime? from,
    DateTime? to,
  });

  Future<ResolvedPlayback> resolveStream(PlaybackRequest request);

  Future<void> logout();
}

abstract interface class ProviderRegistry {
  List<Provider> get providers;

  void register(IptvProviderAdapter adapter);

  IptvProviderAdapter? find(String providerId);

  void remove(String providerId);
}

final class StreamUrlValidator {
  const StreamUrlValidator();

  Uri validate(String rawUrl) {
    final uri = Uri.tryParse(rawUrl.trim());
    if (uri == null ||
        uri.host.isEmpty ||
        (uri.scheme != 'http' && uri.scheme != 'https')) {
      throw const InvalidStreamFailure(
        'Only valid HTTP(S) stream URLs are supported.',
      );
    }
    if (uri.userInfo.isNotEmpty) {
      throw const InvalidStreamFailure(
        'Credential-bearing stream URLs are not accepted.',
      );
    }
    return uri;
  }
}
