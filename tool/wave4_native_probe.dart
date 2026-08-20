import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();

  final source = Platform.environment['WAVE4_MEDIA_PATH'];
  final output = Platform.environment['WAVE4_OUTPUT'];
  if (source == null || source.isEmpty || output == null || output.isEmpty) {
    stderr.writeln('WAVE4_MEDIA_PATH and WAVE4_OUTPUT are required.');
    exitCode = 64;
    return;
  }

  final player = Player();
  final videoController = VideoController(player);
  runApp(
    Directionality(
      textDirection: TextDirection.ltr,
      child: SizedBox(
        width: 320,
        height: 180,
        child: Video(controller: videoController),
      ),
    ),
  );
  await Future<void>.delayed(const Duration(milliseconds: 500));
  final started = DateTime.now().toUtc();
  final observations = <String, Object?>{
    'sourceBasename': source.split(Platform.pathSeparator).last,
    'startedAtUtc': started.toIso8601String(),
    'openCompleted': false,
    'playCompleted': false,
    'pauseCompleted': false,
    'resumeCompleted': false,
    'seekCompleted': false,
    'stopCompleted': false,
    'disposed': false,
    'decodedFrameCount': 0,
    'audioInitialized': false,
    'bufferingEvents': <String>[],
    'errors': <String>[],
    'trackSnapshots': <Object?>[],
    'videoParameters': <Object?>[],
    'positionsMs': <Object?>[],
  };
  final subscriptions = <StreamSubscription<Object?>>[];
  final bufferingEvents = observations['bufferingEvents']! as List<String>;
  final errors = observations['errors']! as List<String>;
  final trackSnapshots = observations['trackSnapshots']! as List<Object?>;
  final videoParameters = observations['videoParameters']! as List<Object?>;
  final positionsMs = observations['positionsMs']! as List<Object?>;
  var frameCount = 0;
  var frameProbeInFlight = false;
  String? firstFrameAtUtc;
  String? firstAudioAtUtc;

  Future<void> probeFrame() async {
    if (frameProbeInFlight) {
      return;
    }
    if (player.state.width == null || player.state.height == null) {
      return;
    }
    if ((player.state.width ?? 0) <= 0 || (player.state.height ?? 0) <= 0) {
      return;
    }
    frameProbeInFlight = true;
    try {
      final bytes = await player.screenshot(format: 'image/jpeg');
      if (bytes != null && bytes.isNotEmpty) {
        frameCount += 1;
        observations['decodedFrameCount'] = frameCount;
        firstFrameAtUtc ??= DateTime.now().toUtc().toIso8601String();
      }
    } catch (error) {
      errors.add('screenshot:${error.runtimeType}');
    } finally {
      frameProbeInFlight = false;
    }
  }

  subscriptions.add(
    player.stream.videoParams.listen((params) {
      videoParameters.add({
        'width': params.w,
        'height': params.h,
        'rotate': params.rotate,
        'aspect': params.aspect,
      });
      unawaited(probeFrame());
    }),
  );
  subscriptions.add(
    player.stream.audioParams.listen((params) {
      observations['audioInitialized'] = true;
      firstAudioAtUtc ??= DateTime.now().toUtc().toIso8601String();
      observations['audio'] = {
        'format': params.format,
        'channels': params.channels,
        'channelCount': params.channelCount,
        'sampleRate': params.sampleRate,
        'hrChannels': params.hrChannels,
      };
    }),
  );
  subscriptions.add(
    player.stream.buffering.listen((value) {
      bufferingEvents.add(value ? 'started' : 'ended');
    }),
  );
  subscriptions.add(
    player.stream.tracks.listen((tracks) {
      trackSnapshots.add({
        'video': tracks.video
            .map(
              (track) => {
                'id': track.id,
                'codec': track.codec,
                'width': track.w,
                'height': track.h,
              },
            )
            .toList(),
        'audio': tracks.audio
            .map(
              (track) => {
                'id': track.id,
                'codec': track.codec,
                'channels': track.channelscount,
              },
            )
            .toList(),
        'subtitle': tracks.subtitle
            .map(
              (track) => {
                'id': track.id,
                'codec': track.codec,
                'language': track.language,
              },
            )
            .toList(),
      });
    }),
  );
  subscriptions.add(
    player.stream.error.listen((value) {
      errors.add('player:$value');
    }),
  );
  subscriptions.add(
    player.stream.position.listen((position) {
      positionsMs.add(position.inMilliseconds);
      unawaited(probeFrame());
    }),
  );

  try {
    final mediaUri =
        source.startsWith('http://') || source.startsWith('https://')
        ? Uri.parse(source)
        : Uri.file(source);
    await player.open(Media(mediaUri.toString()), play: false);
    observations['openCompleted'] = true;
    await player.play();
    observations['playCompleted'] = true;
    final deadline = DateTime.now().add(const Duration(seconds: 4));
    while (DateTime.now().isBefore(deadline)) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      await probeFrame();
    }
    await player.pause();
    observations['pauseCompleted'] = true;
    await player.seek(const Duration(seconds: 1));
    observations['seekCompleted'] = true;
    await player.play();
    observations['resumeCompleted'] = true;
    await Future<void>.delayed(const Duration(milliseconds: 750));
    await probeFrame();
    await player.stop();
    observations['stopCompleted'] = true;
  } catch (error) {
    errors.add('operation:${error.runtimeType}');
  } finally {
    for (final subscription in subscriptions) {
      await subscription.cancel();
    }
    await player.dispose();
    observations['disposed'] = true;
  }

  observations['finishedAtUtc'] = DateTime.now().toUtc().toIso8601String();
  observations['firstFrameAtUtc'] = firstFrameAtUtc;
  observations['firstAudioAtUtc'] = firstAudioAtUtc;
  await File(output)
      .writeAsString(const JsonEncoder.withIndent('  ').convert(observations));
  exit(0);
}
