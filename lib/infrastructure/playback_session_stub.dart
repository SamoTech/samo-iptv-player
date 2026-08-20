import '../application/playback_contract.dart';
import '../domain/models.dart' hide PlaybackState;
import 'playback_session_base.dart';

PlaybackSession createPlaybackSession(
  ResolvedPlayback media, {
  PlaybackHistorySink? historySink,
  void Function(PlaybackState state)? onState,
  String platform = 'unknown',
  String commit = 'unknown',
  String appVersion = 'unknown',
}) => throw UnsupportedError(
  'No playback backend is available on this platform.',
);
