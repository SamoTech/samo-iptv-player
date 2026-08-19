import '../domain/models.dart';
import 'playback_session_base.dart';

PlaybackSession createPlaybackSession(ResolvedPlayback media) =>
    throw UnsupportedError(
      'No playback backend is available on this platform.',
    );
