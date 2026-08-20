enum PlaybackTrackKind { video, audio, subtitle }

final class PlaybackTrack {
  const PlaybackTrack({
    required this.id,
    required this.kind,
    this.label,
    this.language,
    this.codec,
    this.width,
    this.height,
    this.frameRate,
    this.channels,
    this.selected = false,
  });

  final String id;
  final PlaybackTrackKind kind;
  final String? label;
  final String? language;
  final String? codec;
  final int? width;
  final int? height;
  final double? frameRate;
  final int? channels;
  final bool selected;

  PlaybackTrack copyWith({bool? selected}) => PlaybackTrack(
    id: id,
    kind: kind,
    label: label,
    language: language,
    codec: codec,
    width: width,
    height: height,
    frameRate: frameRate,
    channels: channels,
    selected: selected ?? this.selected,
  );
}

final class PlaybackTrackSet {
  const PlaybackTrackSet({
    this.video = const [],
    this.audio = const [],
    this.subtitle = const [],
  });

  final List<PlaybackTrack> video;
  final List<PlaybackTrack> audio;
  final List<PlaybackTrack> subtitle;

  List<PlaybackTrack> get all => [...video, ...audio, ...subtitle];
  bool get hasAudio => audio.isNotEmpty;
  bool get hasVideo => video.isNotEmpty;
  bool get hasSubtitles => subtitle.isNotEmpty;

  PlaybackTrack? byId(String id) {
    for (final track in all) {
      if (track.id == id) return track;
    }
    return null;
  }
}
