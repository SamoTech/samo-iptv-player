import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';

import '../application/playback_contract.dart';
import '../infrastructure/playback_session_web.dart';

Widget buildPlaybackSurface(PlaybackSurface surface) {
  final web = surface as WebPlaybackSurface;
  return HtmlElementView(viewType: web.viewType);
}
