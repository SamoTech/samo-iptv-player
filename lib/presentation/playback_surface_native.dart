import 'package:flutter/material.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../application/playback_contract.dart';
import '../infrastructure/playback_session_native.dart';

Widget buildPlaybackSurface(PlaybackSurface surface) {
  final native = surface as NativePlaybackSurface;
  return Video(controller: native.nativeView);
}
