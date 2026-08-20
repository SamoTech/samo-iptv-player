import 'models.dart';

enum AccountStatus { active, disabled, expired, unknown }

enum SubscriptionStatus { active, expiringSoon, expired, unknown }

final class ExpirationInfo {
  const ExpirationInfo({
    required this.status,
    this.expiresAt,
    this.timezone,
    this.daysRemaining,
    this.hoursRemaining,
    this.isTrial = false,
  });

  factory ExpirationInfo.from({
    DateTime? expiresAt,
    String? timezone,
    bool isTrial = false,
    DateTime? now,
    Duration warningWindow = const Duration(days: 7),
  }) {
    final expiry = expiresAt?.toUtc();
    if (expiry == null) {
      return ExpirationInfo(
        status: SubscriptionStatus.unknown,
        timezone: _clean(timezone),
        isTrial: isTrial,
      );
    }
    final current = (now ?? DateTime.now()).toUtc();
    final remaining = expiry.difference(current);
    final status = remaining.isNegative || remaining == Duration.zero
        ? SubscriptionStatus.expired
        : remaining <= warningWindow
        ? SubscriptionStatus.expiringSoon
        : SubscriptionStatus.active;
    return ExpirationInfo(
      status: status,
      expiresAt: expiry,
      timezone: _clean(timezone),
      daysRemaining: remaining.isNegative ? 0 : remaining.inDays,
      hoursRemaining: remaining.isNegative ? 0 : remaining.inHours,
      isTrial: isTrial,
    );
  }

  static const notAvailable = ExpirationInfo(
    status: SubscriptionStatus.unknown,
  );

  final SubscriptionStatus status;
  final DateTime? expiresAt;
  final String? timezone;
  final int? daysRemaining;
  final int? hoursRemaining;
  final bool isTrial;

  bool get isAvailable => expiresAt != null;
  bool get isNotAvailable => !isAvailable;
  bool get isExpired => status == SubscriptionStatus.expired;
  bool get isActive =>
      status == SubscriptionStatus.active ||
      status == SubscriptionStatus.expiringSoon;
}

final class AccountInfo {
  AccountInfo({
    required this.providerId,
    required this.status,
    this.username,
    this.expiresAt,
    this.activeConnections,
    this.maxConnections,
    this.expirationTimezone,
    this.isTrial = false,
    this.createdAt,
    AccountStatus? accountStatus,
    ExpirationInfo? expiration,
  }) : accountStatus = accountStatus ?? _parseAccountStatus(status),
       expiration =
           expiration ??
           ExpirationInfo.from(
             expiresAt: expiresAt,
             timezone: expirationTimezone,
             isTrial: isTrial,
           );

  final String providerId;
  final String? username;

  /// Retained as the provider's raw status for compatibility and diagnostics.
  final String status;
  final AccountStatus accountStatus;
  final DateTime? expiresAt;
  final String? expirationTimezone;
  final ExpirationInfo expiration;
  final int? activeConnections;
  final int? maxConnections;
  final bool isTrial;
  final DateTime? createdAt;

  bool get isActive => accountStatus == AccountStatus.active;
  bool get isExpired =>
      accountStatus == AccountStatus.expired || expiration.isExpired;
  bool get isDisabled => accountStatus == AccountStatus.disabled;

  int? get daysRemaining => expiration.daysRemaining;
  int? get hoursRemaining => expiration.hoursRemaining;

  bool get hasConnectionLimit => maxConnections != null;
  bool get hasActiveConnectionCount => activeConnections != null;
}

final class ServerInfo {
  const ServerInfo({
    required this.providerId,
    this.serverUrl,
    this.hostname,
    this.port,
    this.name,
    this.version,
    this.timezone,
    this.serverTimestamp,
    this.message,
    this.status,
    this.protocol,
    this.httpsAvailable = false,
    this.allowedConnections,
    this.activeConnections,
    this.maxConnections,
    this.capabilities = const {},
  });

  final String providerId;
  final Uri? serverUrl;
  final String? hostname;
  final int? port;
  final String? name;
  final String? version;
  final String? timezone;
  final DateTime? serverTimestamp;
  final String? message;
  final String? status;
  final String? protocol;
  final bool httpsAvailable;
  final int? allowedConnections;
  final int? activeConnections;
  final int? maxConnections;
  final Set<String> capabilities;

  bool get hasConnectionData =>
      allowedConnections != null ||
      activeConnections != null ||
      maxConnections != null;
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

AccountStatus _parseAccountStatus(String? raw) {
  switch (raw?.trim().toLowerCase()) {
    case 'active':
    case 'enabled':
    case '1':
      return AccountStatus.active;
    case 'disabled':
    case 'inactive':
    case 'banned':
      return AccountStatus.disabled;
    case 'expired':
      return AccountStatus.expired;
    default:
      return AccountStatus.unknown;
  }
}

String? _clean(String? value) {
  final normalized = value?.trim();
  return normalized == null || normalized.isEmpty ? null : normalized;
}
