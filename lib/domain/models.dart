import '../core/failures.dart';

String _required(String value, String field) {
  final normalized = value.trim();
  if (normalized.isEmpty) {
    throw ArgumentError('$field must not be empty.');
  }
  return normalized;
}

Uri _httpUri(String value, String field) {
  final uri = Uri.tryParse(_required(value, field));
  if (uri == null ||
      (uri.scheme != 'http' && uri.scheme != 'https') ||
      uri.host.isEmpty) {
    throw ArgumentError('$field must be a valid HTTP(S) URL.');
  }
  return uri;
}

enum ProviderType { m3u, xtream, magStalker, ministra, trustedPlugin }

enum ProviderCapability {
  liveTv,
  movies,
  series,
  epg,
  catchup,
  subtitles,
  recording,
  timeshift,
  search,
  categories,
}

final class Provider {
  const Provider({
    required this.id,
    required this.name,
    required this.type,
    required this.baseUrl,
    this.capabilities = const {},
    this.isEnabled = true,
  });

  final String id;
  final String name;
  final ProviderType type;
  final Uri baseUrl;
  final Set<ProviderCapability> capabilities;
  final bool isEnabled;

  factory Provider.create({
    required String id,
    required String name,
    required ProviderType type,
    required String baseUrl,
    Set<ProviderCapability> capabilities = const {},
    bool isEnabled = true,
  }) {
    return Provider(
      id: _required(id, 'id'),
      name: _required(name, 'name'),
      type: type,
      baseUrl: _httpUri(baseUrl, 'baseUrl'),
      capabilities: Set.unmodifiable(capabilities),
      isEnabled: isEnabled,
    );
  }

  bool supports(ProviderCapability capability) =>
      capabilities.contains(capability);
}

final class ProviderCredentials {
  const ProviderCredentials({this.username, this.password, this.macAddress});

  final String? username;
  final String? password;
  final String? macAddress;

  bool get hasSecret =>
      (password?.isNotEmpty ?? false) || (macAddress?.isNotEmpty ?? false);

  @override
  String toString() =>
      'ProviderCredentials(username: ${username == null ? 'none' : 'present'}, '
      'password: ${password == null ? 'none' : 'redacted'}, '
      'macAddress: ${macAddress == null ? 'none' : 'redacted'})';
}

final class ProviderSession {
  const ProviderSession({
    required this.providerId,
    required this.sessionId,
    this.expiresAt,
  });

  final String providerId;
  final String sessionId;
  final DateTime? expiresAt;

  bool get isExpired =>
      expiresAt != null && !expiresAt!.isAfter(DateTime.now().toUtc());

  @override
  String toString() =>
      'ProviderSession(providerId: $providerId, sessionId: redacted)';
}

final class Category {
  const Category({required this.id, required this.name, this.parentId});

  final String id;
  final String name;
  final String? parentId;
}

final class Stream {
  const Stream({
    required this.id,
    required this.url,
    this.userAgent,
    this.referer,
  });

  final String id;
  final Uri url;
  final String? userAgent;
  final String? referer;

  factory Stream.create({
    required String id,
    required String url,
    String? userAgent,
    String? referer,
  }) {
    final parsed = _httpUri(url, 'url');
    return Stream(
      id: _required(id, 'id'),
      url: parsed,
      userAgent: userAgent?.trim().isEmpty == true ? null : userAgent?.trim(),
      referer: referer?.trim().isEmpty == true ? null : referer?.trim(),
    );
  }
}

final class Channel {
  const Channel({
    required this.id,
    required this.providerId,
    required this.name,
    this.categoryId,
    this.logoUrl,
    this.stream,
  });

  final String id;
  final String providerId;
  final String name;
  final String? categoryId;
  final Uri? logoUrl;
  final Stream? stream;
}

final class Movie {
  const Movie({
    required this.id,
    required this.providerId,
    required this.title,
    this.year,
    this.rating,
    this.plot,
    this.artworkUrl,
    this.stream,
  });

  final String id;
  final String providerId;
  final String title;
  final int? year;
  final double? rating;
  final String? plot;
  final Uri? artworkUrl;
  final Stream? stream;
}

final class Series {
  const Series({
    required this.id,
    required this.providerId,
    required this.title,
    this.year,
    this.rating,
    this.plot,
    this.artworkUrl,
  });

  final String id;
  final String providerId;
  final String title;
  final int? year;
  final double? rating;
  final String? plot;
  final Uri? artworkUrl;
}

final class Season {
  const Season({
    required this.id,
    required this.seriesId,
    required this.number,
    this.name,
  });

  final String id;
  final String seriesId;
  final int number;
  final String? name;
}

final class Episode {
  const Episode({
    required this.id,
    required this.seriesId,
    required this.seasonId,
    required this.number,
    required this.title,
    this.stream,
  });

  final String id;
  final String seriesId;
  final String seasonId;
  final int number;
  final String title;
  final Stream? stream;
}

final class EpgEntry {
  const EpgEntry({
    required this.id,
    required this.channelId,
    required this.title,
    required this.startsAt,
    required this.endsAt,
    this.description,
    this.category,
  });

  final String id;
  final String channelId;
  final String title;
  final DateTime startsAt;
  final DateTime endsAt;
  final String? description;
  final String? category;

  bool get isValidRange => endsAt.isAfter(startsAt);
}

final class Favorite {
  const Favorite({
    required this.providerId,
    required this.itemId,
    required this.itemType,
  });

  final String providerId;
  final String itemId;
  final String itemType;
}

final class HistoryEntry {
  const HistoryEntry({
    required this.providerId,
    required this.itemId,
    required this.itemType,
    required this.updatedAt,
    this.position = Duration.zero,
    this.duration,
    this.completed = false,
  });

  final String providerId;
  final String itemId;
  final String itemType;
  final DateTime updatedAt;
  final Duration position;
  final Duration? duration;
  final bool completed;
}

final class PlaybackRequest {
  const PlaybackRequest({
    required this.providerId,
    required this.contentId,
    required this.stream,
    this.itemType = 'unknown',
  });

  final String providerId;
  final String contentId;
  final Stream stream;
  final String itemType;
}

final class ResolvedPlayback {
  const ResolvedPlayback({
    required this.providerId,
    required this.contentId,
    required this.stream,
    this.itemType = 'unknown',
  });

  final String providerId;
  final String contentId;
  final Stream stream;
  final String itemType;
}

final class Subtitle {
  const Subtitle({required this.uri, required this.format, this.language});

  final Uri uri;
  final String format;
  final String? language;
}

final class AppSettings {
  const AppSettings({
    this.darkMode = true,
    this.locale = 'en',
    this.volume = 1.0,
  });

  final bool darkMode;
  final String locale;
  final double volume;
}

final class SearchQuery {
  const SearchQuery(this.text, {this.categoryId});

  final String text;
  final String? categoryId;

  bool get isEmpty => text.trim().isEmpty;
}

final class ProviderHealth {
  const ProviderHealth({
    required this.providerId,
    required this.isHealthy,
    this.message,
  });

  final String providerId;
  final bool isHealthy;
  final String? message;
}

enum PlaybackState {
  idle,
  loading,
  buffering,
  playing,
  paused,
  stopped,
  completed,
  error,
}

final class PlaybackSnapshot {
  const PlaybackSnapshot({
    required this.state,
    this.position = Duration.zero,
    this.duration,
    this.error,
  });

  final PlaybackState state;
  final Duration position;
  final Duration? duration;
  final AppFailure? error;
}
