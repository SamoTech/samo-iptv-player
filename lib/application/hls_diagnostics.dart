import 'package:flutter/foundation.dart';

import '../core/failures.dart';

/// Safe categories for HLS investigation and user-facing diagnostics.
enum HlsErrorCategory {
  manifest,
  network,
  cors,
  authentication,
  geoBlocked,
  codecUnsupported,
  segment,
  redirect,
  backendUnsupported,
  providerUnavailable,
  unknown,
}

enum HlsContentType {
  manifest,
  transportStreamSegment,
  fragmentedMp4Segment,
  unknown,
}

HlsContentType classifyHlsContentType(String? rawContentType) {
  final contentType = rawContentType?.split(';').first.trim().toLowerCase();
  return switch (contentType) {
    'application/vnd.apple.mpegurl' ||
    'application/x-mpegurl' ||
    'audio/mpegurl' ||
    'audio/x-mpegurl' ||
    'text/plain' => HlsContentType.manifest,
    'video/mp2t' => HlsContentType.transportStreamSegment,
    'video/mp4' || 'application/mp4' => HlsContentType.fragmentedMp4Segment,
    _ => HlsContentType.unknown,
  };
}

extension HlsErrorCategoryCode on HlsErrorCategory {
  String get code => switch (this) {
    HlsErrorCategory.manifest => 'HLS_MANIFEST_ERROR',
    HlsErrorCategory.network => 'HLS_NETWORK_ERROR',
    HlsErrorCategory.cors => 'HLS_CORS_ERROR',
    HlsErrorCategory.authentication => 'HLS_AUTH_ERROR',
    HlsErrorCategory.geoBlocked => 'HLS_GEO_BLOCKED',
    HlsErrorCategory.codecUnsupported => 'HLS_CODEC_UNSUPPORTED',
    HlsErrorCategory.segment => 'HLS_SEGMENT_ERROR',
    HlsErrorCategory.redirect => 'HLS_REDIRECT_ERROR',
    HlsErrorCategory.backendUnsupported => 'HLS_BACKEND_UNSUPPORTED',
    HlsErrorCategory.providerUnavailable => 'HLS_PROVIDER_UNAVAILABLE',
    HlsErrorCategory.unknown => 'HLS_UNKNOWN_ERROR',
  };
}

final class HlsDiagnostic {
  HlsDiagnostic({
    required this.category,
    required this.operation,
    required this.message,
    DateTime? timestampUtc,
    String? platform,
  }) : timestampUtc = (timestampUtc ?? DateTime.now().toUtc()).toUtc(),
       platform = platform ?? _platformName();

  final HlsErrorCategory category;
  final String operation;
  final String message;
  final DateTime timestampUtc;
  final String platform;

  String get code => category.code;

  Map<String, Object?> toSafeMap({
    required String commit,
    String? appVersion,
  }) => {
    'category': code,
    'operation': operation,
    'message': message,
    'timestampUtc': timestampUtc.toIso8601String(),
    'platform': platform,
    'commit': commit,
    'appVersion': appVersion,
  };
}

final class HlsFailureClassifier {
  const HlsFailureClassifier._();

  static HlsDiagnostic classify({
    required String operation,
    required Object error,
    int? statusCode,
    bool cors = false,
    bool redirected = false,
    String? platform,
  }) {
    final message = _safeMessage(error);
    final lower = message.toLowerCase();
    late final HlsErrorCategory category;
    if (cors || lower.contains('cors')) {
      category = HlsErrorCategory.cors;
    } else if (statusCode == 401 ||
        statusCode == 403 ||
        lower.contains('unauthorized')) {
      category = HlsErrorCategory.authentication;
    } else if (lower.contains('geo') || lower.contains('region')) {
      category = HlsErrorCategory.geoBlocked;
    } else if (redirected && lower.contains('redirect')) {
      category = HlsErrorCategory.redirect;
    } else if (lower.contains('codec') ||
        lower.contains('demux') ||
        lower.contains('decode')) {
      category = HlsErrorCategory.codecUnsupported;
    } else if (lower.contains('segment')) {
      category = HlsErrorCategory.segment;
    } else if (lower.contains('manifest') ||
        lower.contains('playlist') ||
        error is HlsParserFailure) {
      category = HlsErrorCategory.manifest;
    } else if (statusCode != null && statusCode >= 500) {
      category = HlsErrorCategory.providerUnavailable;
    } else if (error is TimeoutFailure ||
        lower.contains('timeout') ||
        lower.contains('network')) {
      category = HlsErrorCategory.network;
    } else if (error is UnsupportedPlatformFailure ||
        lower.contains('backend')) {
      category = HlsErrorCategory.backendUnsupported;
    } else {
      category = HlsErrorCategory.unknown;
    }
    return HlsDiagnostic(
      category: category,
      operation: operation,
      message: message,
      platform: platform,
    );
  }

  static String _safeMessage(Object error) {
    if (error is AppFailure) return error.message;
    if (error is HlsParserFailure) return error.message;
    return 'The HLS operation could not be completed.';
  }
}

final class HlsParserFailure implements Exception {
  const HlsParserFailure(this.message);

  final String message;
}

String _platformName() => kIsWeb ? 'web' : defaultTargetPlatform.name;
