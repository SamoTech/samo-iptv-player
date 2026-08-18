import 'models.dart';

final class AccountInfo {
  const AccountInfo({
    required this.providerId,
    required this.status,
    this.expiresAt,
    this.activeConnections,
    this.maxConnections,
  });

  final String providerId;
  final String status;
  final DateTime? expiresAt;
  final int? activeConnections;
  final int? maxConnections;
}

final class ServerInfo {
  const ServerInfo({
    required this.providerId,
    this.name,
    this.version,
    this.timezone,
    this.protocol,
  });

  final String providerId;
  final String? name;
  final String? version;
  final String? timezone;
  final String? protocol;
}

final class XtreamCatalogPage {
  const XtreamCatalogPage({
    required this.channels,
    required this.movies,
    required this.series,
  });

  final List<Channel> channels;
  final List<Movie> movies;
  final List<Series> series;
}
