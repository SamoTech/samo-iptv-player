import 'playback_diagnostics.dart';
import 'playback_tracks.dart';

enum PlaybackRecoveryCategory {
  network,
  timeout,
  manifest,
  segment,
  decoder,
  codec,
  backend,
  authentication,
  unsupported,
  provider,
}

final class PlaybackRecoveryAttempt {
  const PlaybackRecoveryAttempt({
    required this.attempt,
    required this.reason,
    required this.timestampUtc,
    this.outcome,
  });

  final int attempt;
  final PlaybackRecoveryCategory reason;
  final DateTime timestampUtc;
  final String? outcome;
}

final class PlaybackRecoveryPolicy {
  const PlaybackRecoveryPolicy({this.maxAttempts = 3});

  final int maxAttempts;

  bool canRetry(PlaybackRecoveryCategory category, int attempt) {
    if (attempt >= maxAttempts) return false;
    return switch (category) {
      PlaybackRecoveryCategory.network ||
      PlaybackRecoveryCategory.timeout ||
      PlaybackRecoveryCategory.segment => true,
      PlaybackRecoveryCategory.manifest ||
      PlaybackRecoveryCategory.decoder ||
      PlaybackRecoveryCategory.codec ||
      PlaybackRecoveryCategory.backend ||
      PlaybackRecoveryCategory.authentication ||
      PlaybackRecoveryCategory.unsupported ||
      PlaybackRecoveryCategory.provider => false,
    };
  }
}

abstract interface class PlaybackTrackEngine {
  Future<void> selectAudioTrack(PlaybackTrack track);
  Future<void> selectSubtitleTrack(PlaybackTrack track);
  Future<void> selectVideoTrack(PlaybackTrack track);
}

final class PlaybackBufferState {
  const PlaybackBufferState({
    this.buffering = false,
    this.duration,
    this.position,
    this.rebufferCount = 0,
    this.networkStall = false,
    this.decoderStall = false,
  });

  final bool buffering;
  final Duration? duration;
  final Duration? position;
  final int rebufferCount;
  final bool networkStall;
  final bool decoderStall;

  PlaybackBufferState copyWith({
    bool? buffering,
    Duration? duration,
    Duration? position,
    int? rebufferCount,
    bool? networkStall,
    bool? decoderStall,
  }) => PlaybackBufferState(
    buffering: buffering ?? this.buffering,
    duration: duration ?? this.duration,
    position: position ?? this.position,
    rebufferCount: rebufferCount ?? this.rebufferCount,
    networkStall: networkStall ?? this.networkStall,
    decoderStall: decoderStall ?? this.decoderStall,
  );
}

/// Observable events emitted by a concrete playback backend.
///
/// Events contain only sanitized runtime facts. They never carry stream URLs,
/// credentials, cookies, authorization headers, signed URLs, or raw backend
/// exception text.
enum PlaybackRuntimeEventKind {
  openRequested,
  openCompleted,
  manifestLoading,
  manifestParsed,
  variantSelected,
  segmentLoading,
  demuxing,
  bufferingStarted,
  bufferingEnded,
  videoParameters,
  audioInitialized,
  position,
  playingChanged,
  decodedFrame,
  completed,
  error,
  stopped,
  tracksUpdated,
}

final class PlaybackRuntimeEvent {
  PlaybackRuntimeEvent({
    required this.kind,
    required this.stage,
    this.message,
    this.position,
    this.duration,
    this.width,
    this.height,
    this.frameBytes,
    this.frameSequence,
    this.bufferDuration,
    this.bufferPosition,
    this.rebufferCount,
    this.recoveryAttempt,
    this.recoveryCategory,
    this.recoveryOutcome,
    this.tracks,
    DateTime? timestampUtc,
  }) : timestampUtc = (timestampUtc ?? DateTime.now().toUtc()).toUtc();

  final PlaybackRuntimeEventKind kind;
  final StreamHealthState stage;
  final String? message;
  final Duration? position;
  final Duration? duration;
  final int? width;
  final int? height;
  final int? frameBytes;
  final int? frameSequence;
  final Duration? bufferDuration;
  final Duration? bufferPosition;
  final int? rebufferCount;
  final int? recoveryAttempt;
  final PlaybackRecoveryCategory? recoveryCategory;
  final String? recoveryOutcome;
  final PlaybackTrackSet? tracks;
  final DateTime timestampUtc;

  bool get hasDecodedFrame =>
      kind == PlaybackRuntimeEventKind.decodedFrame &&
      (frameBytes ?? 0) > 0 &&
      (width ?? 0) > 0 &&
      (height ?? 0) > 0;

  Map<String, Object?> toSafeMap() => {
    'kind': kind.name,
    'stage': stage.name,
    if (message != null) 'message': message,
    if (position != null) 'positionMs': position!.inMilliseconds,
    if (duration != null) 'durationMs': duration!.inMilliseconds,
    if (width != null) 'width': width,
    if (height != null) 'height': height,
    if (frameBytes != null) 'frameBytes': frameBytes,
    if (frameSequence != null) 'frameSequence': frameSequence,
    if (bufferDuration != null)
      'bufferDurationMs': bufferDuration!.inMilliseconds,
    if (bufferPosition != null)
      'bufferPositionMs': bufferPosition!.inMilliseconds,
    if (rebufferCount != null) 'rebufferCount': rebufferCount,
    if (recoveryAttempt != null) 'recoveryAttempt': recoveryAttempt,
    if (recoveryCategory != null) 'recoveryCategory': recoveryCategory!.name,
    if (recoveryOutcome != null) 'recoveryOutcome': recoveryOutcome,
    if (tracks != null) 'trackCount': tracks!.all.length,
    'timestampUtc': timestampUtc.toIso8601String(),
  };
}

abstract interface class PlaybackRuntimeSource {
  Stream<PlaybackRuntimeEvent> get runtimeEvents;
}
