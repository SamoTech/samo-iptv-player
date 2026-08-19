import '../core/failures.dart';
import '../domain/models.dart';

/// Control-plane capability only. Media playback is intentionally downstream.
enum CatchupSupport { supported, notSupported, notVerified }

enum CatchupMode { catchup, timeshift }

enum ArchiveResolvedState {
  unresolved,
  resolving,
  resolved,
  unavailable,
  unsupported,
  error,
}

final class CatchupCapability {
  const CatchupCapability({
    required this.providerId,
    required this.support,
    this.reason,
  });

  final String providerId;
  final CatchupSupport support;
  final String? reason;
}

final class CatchupRequest {
  const CatchupRequest({
    required this.providerId,
    required this.contentId,
    required this.start,
    required this.end,
    required this.duration,
    required this.mode,
  });

  final String providerId;
  final String contentId;
  final DateTime start;
  final DateTime end;
  final Duration duration;
  final CatchupMode mode;
}

final class TimeshiftRequest {
  const TimeshiftRequest({
    required this.providerId,
    required this.contentId,
    required this.start,
    required this.end,
    required this.duration,
  });

  final String providerId;
  final String contentId;
  final DateTime start;
  final DateTime end;
  final Duration duration;
}

final class ArchiveStreamRequest {
  const ArchiveStreamRequest({
    required this.providerId,
    required this.contentId,
    required this.start,
    required this.end,
    required this.duration,
    required this.mode,
    this.resolvedState = ArchiveResolvedState.unresolved,
    this.resolvedStream,
  });

  final String providerId;
  final String contentId;
  final DateTime start;
  final DateTime end;
  final Duration duration;
  final CatchupMode mode;
  final ArchiveResolvedState resolvedState;
  final ResolvedStream? resolvedStream;
}

final class CatchupCapabilityService {
  const CatchupCapabilityService();

  CatchupCapability capabilityFor(Provider provider) => CatchupCapability(
    providerId: provider.id,
    support: CatchupSupport.notVerified,
    reason: 'Provider-specific catch-up behavior has not been authorized and verified.',
  );

  ArchiveStreamRequest createArchiveRequest({
    required CatchupCapability capability,
    required String contentId,
    required DateTime start,
    required DateTime end,
    required CatchupMode mode,
  }) {
    if (end.isBefore(start)) {
      throw const ProviderProtocolFailure(
        'Catch-up end must not precede start.',
      );
    }
    final duration = end.difference(start);
    if (capability.support != CatchupSupport.supported) {
      throw ProviderProtocolFailure(
        capability.support == CatchupSupport.notSupported
            ? 'Catch-up is not supported by this provider.'
            : 'Catch-up is not verified for this provider.',
      );
    }
    return ArchiveStreamRequest(
      providerId: capability.providerId,
      contentId: contentId,
      start: start,
      end: end,
      duration: duration,
      mode: mode,
      resolvedState: ArchiveResolvedState.resolving,
    );
  }
}
