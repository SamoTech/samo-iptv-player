enum HlsPlaylistKind { master, media }

final class HlsParserException extends FormatException {
  HlsParserException(super.message);
}

final class HlsVariant {
  const HlsVariant({
    required this.uri,
    this.bandwidth,
    this.averageBandwidth,
    this.width,
    this.height,
    this.codecs,
    this.frameRate,
  });

  final Uri uri;
  final int? bandwidth;
  final int? averageBandwidth;
  final int? width;
  final int? height;
  final String? codecs;
  final double? frameRate;
}

final class HlsSegment {
  const HlsSegment({
    required this.uri,
    required this.duration,
    this.title,
    required this.sequence,
  });

  final Uri uri;
  final double duration;
  final String? title;
  final int sequence;
}

final class HlsPlaylist {
  const HlsPlaylist({
    required this.kind,
    required this.variants,
    required this.segments,
    this.targetDuration,
    this.mediaSequence = 0,
    this.endList = false,
    this.independentSegments = false,
  });

  final HlsPlaylistKind kind;
  final List<HlsVariant> variants;
  final List<HlsSegment> segments;
  final double? targetDuration;
  final int mediaSequence;
  final bool endList;
  final bool independentSegments;

  bool get isLive => kind == HlsPlaylistKind.media && !endList;
}

final class HlsParser {
  const HlsParser({
    this.maxCharacters = 5_000_000,
    this.maxVariants = 256,
    this.maxSegments = 100_000,
  });

  final int maxCharacters;
  final int maxVariants;
  final int maxSegments;

  HlsPlaylist parse(String text, {Uri? baseUri}) {
    if (text.length > maxCharacters) {
      throw HlsParserException(
        'HLS manifest exceeds the configured size limit.',
      );
    }
    final lines = text
        .replaceFirst('\ufeff', '')
        .split(RegExp(r'\r?\n'))
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
    if (lines.isEmpty || lines.first.toUpperCase() != '#EXTM3U') {
      throw HlsParserException('HLS manifest must start with #EXTM3U.');
    }

    final variants = <HlsVariant>[];
    final segments = <HlsSegment>[];
    double? targetDuration;
    var mediaSequence = 0;
    var endList = false;
    var independentSegments = false;
    Map<String, String>? pendingVariant;
    double? pendingDuration;
    String? pendingTitle;
    var sawMasterDirective = false;
    var sawMediaDirective = false;

    for (var index = 1; index < lines.length; index++) {
      final line = lines[index];
      if (line == '#EXT-X-INDEPENDENT-SEGMENTS') {
        independentSegments = true;
        continue;
      }
      if (line.startsWith('#EXT-X-STREAM-INF:')) {
        pendingVariant = _attributes(
          line.substring('#EXT-X-STREAM-INF:'.length),
        );
        sawMasterDirective = true;
        continue;
      }
      if (pendingVariant != null && !line.startsWith('#')) {
        variants.add(
          HlsVariant(
            uri: _resolve(line, baseUri),
            bandwidth: _int(pendingVariant['BANDWIDTH']),
            averageBandwidth: _int(pendingVariant['AVERAGE-BANDWIDTH']),
            width: _resolution(pendingVariant['RESOLUTION']).$1,
            height: _resolution(pendingVariant['RESOLUTION']).$2,
            codecs: _text(pendingVariant['CODECS']),
            frameRate: double.tryParse(pendingVariant['FRAME-RATE'] ?? ''),
          ),
        );
        if (variants.length > maxVariants) {
          throw HlsParserException('HLS manifest exceeds the variant limit.');
        }
        pendingVariant = null;
        continue;
      }
      if (line.startsWith('#EXT-X-TARGETDURATION:')) {
        targetDuration = double.tryParse(
          line.substring('#EXT-X-TARGETDURATION:'.length),
        );
        if (targetDuration == null || targetDuration <= 0) {
          throw HlsParserException('HLS target duration is invalid.');
        }
        sawMediaDirective = true;
        continue;
      }
      if (line.startsWith('#EXT-X-MEDIA-SEQUENCE:')) {
        mediaSequence =
            int.tryParse(line.substring('#EXT-X-MEDIA-SEQUENCE:'.length)) ??
            (throw HlsParserException('HLS media sequence is invalid.'));
        if (mediaSequence < 0) {
          throw HlsParserException('HLS media sequence cannot be negative.');
        }
        sawMediaDirective = true;
        continue;
      }
      if (line.startsWith('#EXTINF:')) {
        final payload = line.substring('#EXTINF:'.length);
        final comma = payload.indexOf(',');
        final durationText = comma < 0 ? payload : payload.substring(0, comma);
        pendingDuration = double.tryParse(durationText);
        if (pendingDuration == null || pendingDuration < 0) {
          throw HlsParserException('HLS segment duration is invalid.');
        }
        pendingTitle = comma < 0 ? null : _text(payload.substring(comma + 1));
        sawMediaDirective = true;
        continue;
      }
      if (line == '#EXT-X-ENDLIST') {
        endList = true;
        sawMediaDirective = true;
        continue;
      }
      if (pendingDuration != null && !line.startsWith('#')) {
        segments.add(
          HlsSegment(
            uri: _resolve(line, baseUri),
            duration: pendingDuration,
            title: pendingTitle,
            sequence: mediaSequence + segments.length,
          ),
        );
        if (segments.length > maxSegments) {
          throw HlsParserException('HLS manifest exceeds the segment limit.');
        }
        pendingDuration = null;
        pendingTitle = null;
      }
    }
    if (pendingVariant != null) {
      throw HlsParserException('HLS variant is missing a URI.');
    }
    if (pendingDuration != null) {
      throw HlsParserException('HLS segment is missing a URI.');
    }
    if (sawMasterDirective && sawMediaDirective) {
      throw HlsParserException(
        'HLS master and media directives cannot be mixed.',
      );
    }
    if (!sawMasterDirective && !sawMediaDirective) {
      throw HlsParserException(
        'HLS manifest contains no supported playlist directives.',
      );
    }
    final kind = sawMasterDirective
        ? HlsPlaylistKind.master
        : HlsPlaylistKind.media;
    return HlsPlaylist(
      kind: kind,
      variants: List.unmodifiable(variants),
      segments: List.unmodifiable(segments),
      targetDuration: targetDuration,
      mediaSequence: mediaSequence,
      endList: endList,
      independentSegments: independentSegments,
    );
  }

  Uri _resolve(String raw, Uri? baseUri) {
    final parsed = Uri.tryParse(raw.trim());
    if (parsed == null) {
      throw HlsParserException('HLS URI is invalid.');
    }
    final resolved = parsed.hasScheme ? parsed : baseUri?.resolveUri(parsed);
    if (resolved == null ||
        resolved.host.isEmpty ||
        (resolved.scheme != 'http' && resolved.scheme != 'https')) {
      throw HlsParserException('HLS URI must resolve to HTTP(S).');
    }
    if (resolved.userInfo.isNotEmpty) {
      throw HlsParserException('HLS URI must not contain credentials.');
    }
    return resolved;
  }

  Map<String, String> _attributes(String raw) {
    final result = <String, String>{};
    final pattern = RegExp(r'([A-Z0-9-]+)=((?:"[^"]*")|[^,]*)');
    for (final match in pattern.allMatches(raw)) {
      final value = match.group(2)!.trim();
      result[match.group(1)!] = value.startsWith('"') && value.endsWith('"')
          ? value.substring(1, value.length - 1)
          : value;
    }
    return result;
  }

  String? _text(String? value) =>
      value?.trim().isEmpty == true ? null : value?.trim();

  int? _int(String? value) => int.tryParse(value ?? '');

  (int?, int?) _resolution(String? raw) {
    final match = RegExp(r'^(\d+)x(\d+)$').firstMatch(raw ?? '');
    return (
      int.tryParse(match?.group(1) ?? ''),
      int.tryParse(match?.group(2) ?? ''),
    );
  }
}
