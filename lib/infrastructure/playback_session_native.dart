import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../application/playback_contract.dart' as app;
import '../domain/models.dart';
import 'media_kit_playback.dart';
import 'playback_session_base.dart';

PlaybackSession createPlaybackSession(ResolvedPlayback media) {
  final player = Player();
  final videoController = VideoController(player);
  final engine = MediaKitPlaybackEngine(player: player);
  return PlaybackSession(
    engine: engine,
    surface: NativePlaybackSurface(videoController),
    runtimeSource: engine,
  );
}

final class NativePlaybackSurface implements app.PlaybackSurface {
  const NativePlaybackSurface(this.nativeView);

  @override
  final VideoController nativeView;
}
