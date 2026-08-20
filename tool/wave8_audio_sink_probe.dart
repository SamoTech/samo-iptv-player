import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:media_kit/media_kit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();
  final source = Platform.environment['WAVE8_AUDIO_SOURCE'];
  final output = Platform.environment['WAVE8_AUDIO_OUTPUT'];
  if (source == null || source.isEmpty || output == null || output.isEmpty) {
    stderr.writeln('WAVE8_AUDIO_SOURCE and WAVE8_AUDIO_OUTPUT are required.');
    exitCode = 64;
    return;
  }
  final observations = <String, Object?>{
    'sourceBasename': source.split(Platform.pathSeparator).last,
    'openCompleted': false,
    'playCompleted': false,
    'audioInitialized': false,
    'audio': null,
    'errors': <String>[],
    'disposed': false,
  };
  final player = Player();
  StreamSubscription<dynamic>? audioSubscription;
  StreamSubscription<dynamic>? errorSubscription;
  try {
    audioSubscription = player.stream.audioParams.listen((params) {
      observations['audioInitialized'] = true;
      observations['audio'] = {
        'format': params.format,
        'channels': params.channels,
        'channelCount': params.channelCount,
        'sampleRate': params.sampleRate,
        'hrChannels': params.hrChannels,
      };
    });
    errorSubscription = player.stream.error.listen((value) {
      (observations['errors']! as List<String>).add('player:$value');
    });
    await player.open(Media(Uri.file(source).toString()), play: false);
    observations['openCompleted'] = true;
    await player.play();
    observations['playCompleted'] = true;
    await Future<void>.delayed(const Duration(seconds: 4));
  } catch (error) {
    (observations['errors']! as List<String>).add(
      'operation:${error.runtimeType}:$error',
    );
  } finally {
    await audioSubscription?.cancel();
    await errorSubscription?.cancel();
    await player.dispose();
    observations['disposed'] = true;
  }
  observations['finishedAtUtc'] = DateTime.now().toUtc().toIso8601String();
  await File(output)
      .writeAsString(const JsonEncoder.withIndent('  ').convert(observations));
  exit(0);
}
