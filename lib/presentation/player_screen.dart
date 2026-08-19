import 'dart:async';

import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/application.dart';
import '../core/failures.dart';
import '../domain/models.dart' as domain;
import '../infrastructure/playback_session.dart';
import 'playback_surface.dart';

final class PlayerScreen extends ConsumerStatefulWidget {
  const PlayerScreen({required this.media, super.key});

  final domain.ResolvedPlayback media;

  @override
  ConsumerState<PlayerScreen> createState() => _PlayerScreenState();
}

final class _PlayerScreenState extends ConsumerState<PlayerScreen> {
  late final PlaybackSession _session;
  late final PlaybackController _playback;
  late final AppLifecycleListener _lifecycleListener;
  var _disposed = false;
  AppFailure? _error;
  PlaybackState? _playbackState;

  @override
  void initState() {
    super.initState();
    _session = createPlaybackSession(widget.media);
    _playback = PlaybackController(
      engine: _session.engine,
      historySink: ref.read(libraryApplicationServiceProvider),
      runtimeSource: _session.runtimeSource,
      onState: (state) {
        if (!mounted) return;
        setState(() {
          _playbackState = state;
          _error = state.error;
        });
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
              child: Center(child: buildPlaybackSurface(_session.surface)),
            ),
          ),
          if (_playbackState case final state?)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: Text(
                _runtimeSummary(state),
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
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
          Builder(
            builder: (context) {
              final playing = _playbackState?.status == PlaybackStatus.playing;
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

  String _runtimeSummary(PlaybackState state) {
    final dimensions = state.videoWidth != null && state.videoHeight != null
        ? ' · ${state.videoWidth}×${state.videoHeight}'
        : '';
    return 'State: ${state.health.name} · frames: ${state.decodedFrameCount}$dimensions';
  }

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } on AppFailure catch (error) {
      if (mounted) setState(() => _error = error);
    }
  }
}
