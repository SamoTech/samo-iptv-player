import 'models.dart';

enum DecoderMode { hardware, software, unknown }

final class VideoCodecInfo {
  const VideoCodecInfo({
    required this.codec,
    this.profile,
    this.level,
    this.bitDepth,
    this.pixelFormat,
    this.decoder = DecoderMode.unknown,
    this.supported = false,
  });

  final VideoCodec codec;
  final String? profile;
  final String? level;
  final int? bitDepth;
  final String? pixelFormat;
  final DecoderMode decoder;
  final bool supported;
}

final class AudioCodecInfo {
  const AudioCodecInfo({
    required this.codec,
    this.profile,
    this.language,
    this.channels,
    this.sampleRate,
    this.bitrate,
    this.decoder = DecoderMode.unknown,
    this.supported = false,
  });

  final AudioCodec codec;
  final String? profile;
  final String? language;
  final int? channels;
  final int? sampleRate;
  final int? bitrate;
  final DecoderMode decoder;
  final bool supported;
}
