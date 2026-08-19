import '../application/playback_contract.dart';
import '../application/playback_runtime.dart';

/// A composition result for a provider-resolved playback request.
///
/// The presentation layer renders [surface] and drives [engine] through the
/// application PlaybackController. It does not inspect protocols or choose a
/// backend.
final class PlaybackSession {
  const PlaybackSession({
    required this.engine,
    required this.surface,
    this.runtimeSource,
  });

  final PlaybackEngine engine;
  final PlaybackSurface surface;
  final PlaybackRuntimeSource? runtimeSource;
}
