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
  serverInfo,
  accountInfo,
  expiration,
  multipleConnections,
  archive,
  radio,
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
  const Stream({required this.id, this.url, this.userAgent, this.referer});

  final String id;
  final Uri? url;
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

  factory Stream.unresolved({
    required String id,
    String? userAgent,
    String? referer,
  }) => Stream(
    id: _required(id, 'id'),
    userAgent: userAgent?.trim().isEmpty == true ? null : userAgent?.trim(),
    referer: referer?.trim().isEmpty == true ? null : referer?.trim(),
  );
}

final class Channel {
  const Channel({
    required this.id,
    required this.providerId,
    required this.name,
    this.categoryId,
    this.logoUrl,
    this.stream,
    this.tvgUrl,
    this.tvgCountry,
    this.tvgLanguage,
    this.catchup,
    this.catchupSource,
    this.isRadio = false,
  });

  final String id;
  final String providerId;
  final String name;
  final String? categoryId;
  final Uri? logoUrl;
  final Stream? stream;
  final Uri? tvgUrl;
  final String? tvgCountry;
  final String? tvgLanguage;
  final String? catchup;
  final Uri? catchupSource;
  final bool isRadio;

  Uri? get epgUrl => tvgUrl;
  bool get radio => isRadio;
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
    this.resolvedStream,
  });

  final String providerId;
  final String contentId;
  final Stream stream;
  final String itemType;
  final ResolvedStream? resolvedStream;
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

enum StreamProtocol {
  http,
  https,
  hls,
  m3u8,
  mpegTs,
  rtsp,
  rtmp,
  rtp,
  udp,
  srt,
  m3u,
  unknown,
}

enum ProviderProtocol { m3u, xtream, magStalker, ministra, trustedPlugin }

enum StreamType { live, vod, unknown }

enum StreamContainer { hls, mpegTs, mp4, fmp4, mkv, flv, webm, unknown }

enum VideoCodec { h264, h265, mpeg2, mpeg4, vp8, vp9, av1, unknown }

enum AudioCodec { aac, heaac, mp3, ac3, eac3, opus, vorbis, mp2, pcm, unknown }

enum StreamSecurityClassification {
  public,
  providerResolved,
  authorizedExternal,
  localFixture,
  restricted,
  unknown,
}

final class StreamTransportMetadata {
  const StreamTransportMetadata({this.userAgent, this.referer});

  final String? userAgent;
  final String? referer;

  Map<String, String> get safeHeaders => {
    if (userAgent != null && userAgent!.trim().isNotEmpty)
      'User-Agent': userAgent!.trim(),
    if (referer != null && referer!.trim().isNotEmpty)
      'Referer': referer!.trim(),
  };
}

final class StreamAuthenticationReference {
  const StreamAuthenticationReference({
    required this.kind,
    required this.referenceId,
  });

  final String kind;
  final String referenceId;

  @override
  String toString() =>
      'StreamAuthenticationReference(kind: $kind, referenceId: redacted)';
}

final class StreamSubtitleMetadata {
  const StreamSubtitleMetadata({required this.uri, this.format, this.language});

  final Uri uri;
  final String? format;
  final String? language;
}

final class StreamAudioMetadata {
  const StreamAudioMetadata({
    this.codec,
    this.language,
    this.channels,
    this.label,
  });

  final AudioCodec? codec;
  final String? language;
  final int? channels;
  final String? label;
}

final class StreamVideoMetadata {
  const StreamVideoMetadata({
    this.codec,
    this.width,
    this.height,
    this.frameRate,
    this.label,
  });

  final VideoCodec? codec;
  final int? width;
  final int? height;
  final double? frameRate;
  final String? label;
}

final class StreamCapabilities {
  const StreamCapabilities({
    this.adaptiveBitrate = false,
    this.live = false,
    this.vod = false,
    this.seek = false,
    this.multipleAudioTracks = false,
    this.subtitles = false,
    this.hardwareAcceleration = false,
  });

  final bool adaptiveBitrate;
  final bool live;
  final bool vod;
  final bool seek;
  final bool multipleAudioTracks;
  final bool subtitles;
  final bool hardwareAcceleration;
}

final class ResolvedStream {
  ResolvedStream({
    required this.uri,
    required this.protocol,
    required this.mediaContainer,
    required this.streamType,
    required this.providerIdentity,
    required this.contentIdentity,
    this.transport = const StreamTransportMetadata(),
    this.subtitle,
    this.audio,
    this.video,
    this.authentication,
    this.capabilities = const StreamCapabilities(),
    this.security = StreamSecurityClassification.unknown,
  }) {
    if (uri.userInfo.isNotEmpty) {
      throw ArgumentError('Credential-bearing stream URIs are not accepted.');
    }
    if (providerIdentity.trim().isEmpty) {
      throw ArgumentError('Provider identity must not be empty.');
    }
    if (contentIdentity.trim().isEmpty) {
      throw ArgumentError('Content identity must not be empty.');
    }
  }

  final Uri uri;
  final StreamProtocol protocol;
  final StreamContainer mediaContainer;
  final StreamType streamType;
  final String providerIdentity;
  final String contentIdentity;
  final StreamTransportMetadata transport;
  final StreamSubtitleMetadata? subtitle;
  final StreamAudioMetadata? audio;
  final StreamVideoMetadata? video;
  final StreamAuthenticationReference? authentication;
  final StreamCapabilities capabilities;
  final StreamSecurityClassification security;

  /// Returns an origin-only URI safe for diagnostics. Provider paths can
  /// contain credentials or signed-resource material, so they are omitted.
  Uri get redactedUri => Uri(
    scheme: uri.scheme,
    host: uri.host,
    port: uri.hasPort ? uri.port : null,
  );

  @override
  String toString() =>
      'ResolvedStream(protocol: $protocol, uri: $redactedUri, '
      'providerIdentity: $providerIdentity, contentIdentity: $contentIdentity, '
      'authentication: ${authentication == null ? 'none' : 'redacted'})';
}
