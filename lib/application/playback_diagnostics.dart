import '../core/failures.dart';
import '../domain/models.dart';
import 'playback_capabilities.dart';

enum StreamHealthState {
  resolving,
  resolved,
  connecting,
  connected,
  manifestLoading,
  manifestParsed,
  variantSelected,
  segmentLoading,
  buffering,
  demuxing,
  decoding,
  playing,
  noFrame,
  networkError,
  authError,
  corsError,
  codecUnsupported,
  protocolUnsupported,
  backendUnsupported,
  providerUnavailable,
  geoBlocked,
  timeout,
  unknown,
}

final class PlaybackDiagnostic {
  PlaybackDiagnostic({
    required this.protocol,
    required this.backend,
    required this.stage,
    required this.message,
    required this.retryable,
    required this.platform,
    required this.commit,
    required this.appVersion,
    DateTime? timestampUtc,
  }) : timestampUtc = (timestampUtc ?? DateTime.now().toUtc()).toUtc();

  final StreamProtocol? protocol;
  final PlaybackBackend? backend;
  final StreamHealthState stage;
  final String message;
  final bool retryable;
  final String platform;
  final String commit;
  final String appVersion;
  final DateTime timestampUtc;

  Map<String, Object?> toSafeMap() => {
    'protocol': protocol?.name,
    'backend': backend?.name,
    'stage': stage.name,
    'message': message,
    'retryable': retryable,
    'platform': platform,
    'timestampUtc': timestampUtc.toIso8601String(),
    'commit': commit,
    'appVersion': appVersion,
  };

  factory PlaybackDiagnostic.fromFailure({
    required Object error,
    required StreamHealthState stage,
    StreamProtocol? protocol,
    PlaybackBackend? backend,
    required String platform,
    required String commit,
    required String appVersion,
    bool retryable = false,
  }) => PlaybackDiagnostic(
    protocol: protocol,
    backend: backend,
    stage: stage,
    message: _safeFailureMessage(error),
    retryable: retryable,
    platform: platform,
    commit: commit,
    appVersion: appVersion,
  );

  static String _safeFailureMessage(Object error) {
    if (error is AppFailure) return error.message;
    return 'The playback operation could not be completed.';
  }
}
