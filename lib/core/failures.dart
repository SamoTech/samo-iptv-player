sealed class AppFailure implements Exception {
  const AppFailure(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => '$code: $message';
}

final class ProviderAuthenticationFailure extends AppFailure {
  const ProviderAuthenticationFailure([
    String message = 'Provider authentication failed.',
  ]) : super('provider_authentication', message);
}

final class ProviderNetworkFailure extends AppFailure {
  const ProviderNetworkFailure([
    String message = 'The provider network request failed.',
  ]) : super('provider_network', message);
}

final class ProviderProtocolFailure extends AppFailure {
  const ProviderProtocolFailure([
    String message = 'The provider response was invalid.',
  ]) : super('provider_protocol', message);
}

final class InvalidPlaylistFailure extends AppFailure {
  const InvalidPlaylistFailure([String message = 'The playlist is invalid.'])
    : super('invalid_playlist', message);
}

final class InvalidStreamFailure extends AppFailure {
  const InvalidStreamFailure([String message = 'The stream is invalid.'])
    : super('invalid_stream', message);
}

final class PlaybackFailure extends AppFailure {
  const PlaybackFailure([String message = 'Playback failed.'])
    : super('playback', message);
}

final class StorageFailure extends AppFailure {
  const StorageFailure([String message = 'Storage failed.'])
    : super('storage', message);
}

final class SecureStorageFailure extends AppFailure {
  const SecureStorageFailure([String message = 'Secure storage failed.'])
    : super('secure_storage', message);
}

final class UnsupportedPlatformFailure extends AppFailure {
  const UnsupportedPlatformFailure([
    String message = 'This platform is not supported.',
  ]) : super('unsupported_platform', message);
}

final class TimeoutFailure extends AppFailure {
  const TimeoutFailure([String message = 'The operation timed out.'])
    : super('timeout', message);
}

final class OperationCancelledFailure extends AppFailure {
  const OperationCancelledFailure([
    String message = 'The operation was cancelled.',
  ]) : super('cancelled', message);
}

final class HttpTransportFailure extends AppFailure {
  const HttpTransportFailure({
    required this.requestId,
    required this.kind,
    required this.retryable,
    this.statusCode,
    String message = 'The HTTP transport request failed.',
  }) : super('http_transport', message);

  final String requestId;
  final String kind;
  final bool retryable;
  final int? statusCode;
}
