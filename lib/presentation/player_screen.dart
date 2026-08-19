import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../application/application.dart';
import '../core/failures.dart';
import '../domain/models.dart' as domain;
import '../infrastructure/media_kit_playback.dart';

final class PlayerScreen extends ConsumerStatefulWidget {
  const PlayerScreen({required this.media, super.key});

  final domain.ResolvedPlayback media;

  @override
  ConsumerState<PlayerScreen> createState() => _PlayerScreenState();
}

final class _PlayerScreenState extends ConsumerState<PlayerScreen> {
  late final Player _player;
  late final VideoController _videoController;
  late final MediaKitPlaybackEngine _engine;
  late final PlaybackController _playback;
  late final AppLifecycleListener _lifecycleListener;
  var _disposed = false;
  AppFailure? _error;

  @override
  void initState() {
    super.initState();
    _player = Player();
    _videoController = VideoController(_player);
    _engine = MediaKitPlaybackEngine(player: _player);
    _playback = PlaybackController(
      engine: _engine,
      historySink: ref.read(libraryApplicationServiceProvider),
      onState: (state) {
        if (mounted && state.error != null) {
          setState(() => _error = state.error);
        }
      },
    );
    _lifecycleListener = AppLifecycleListener(
      onInactive: _pauseForLifecycle,
      onHide: _pauseForLifecycle,
      onPause: _pauseForLifecycle,
      onDetach: _pauseForLifecycle,
    );
    unawaited(_openAndPlay());
  }

  Future<void> _openAndPlay() async {
    try {
      await _playback.open(widget.media);
      await _playback.play();
    } on AppFailure catch (error) {
      if (mounted) setState(() => _error = error);
    }
  }

  void _pauseForLifecycle() {
    if (_disposed) return;
    unawaited(_run(_playback.pause));
  }

  @override
  void dispose() {
    _disposed = true;
    _lifecycleListener.dispose();
    unawaited(_playback.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final error = _error;
    return Scaffold(
      appBar: AppBar(title: Text(widget.media.contentId)),
      body: Column(
        children: [
          Expanded(
            child: ColoredBox(
              color: Colors.black,
              child: Center(child: Video(controller: _videoController)),
            ),
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                error.message,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          StreamBuilder<bool>(
            stream: _player.stream.playing,
            initialData: _player.state.playing,
            builder: (context, snapshot) {
              final playing = snapshot.data ?? false;
              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    tooltip: playing ? 'Pause' : 'Play',
                    icon: Icon(playing ? Icons.pause : Icons.play_arrow),
                    onPressed: () =>
                        playing ? _run(_playback.pause) : _run(_playback.play),
                  ),
                  IconButton(
                    tooltip: 'Stop',
                    icon: const Icon(Icons.stop),
                    onPressed: () => _run(_playback.stop),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } on AppFailure catch (error) {
      if (mounted) setState(() => _error = error);
    }
  }
}
