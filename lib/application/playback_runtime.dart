import 'playback_diagnostics.dart';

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
    'timestampUtc': timestampUtc.toIso8601String(),
  };
}

abstract interface class PlaybackRuntimeSource {
  Stream<PlaybackRuntimeEvent> get runtimeEvents;
}
