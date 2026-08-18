import 'package:flutter_test/flutter_test.dart';
import 'package:samo_iptv_player/infrastructure/hls.dart';

void main() {
  const parser = HlsParser();

  test('distinguishes a master playlist and resolves variant metadata', () {
    const manifest = '''#EXTM3U
#EXT-X-INDEPENDENT-SEGMENTS
#EXT-X-STREAM-INF:BANDWIDTH=1280000,AVERAGE-BANDWIDTH=1100000,RESOLUTION=1280x720,CODECS="avc1.4d401f,mp4a.40.2",FRAME-RATE=29.97
video/720p.m3u8
#EXT-X-STREAM-INF:BANDWIDTH=2560000,RESOLUTION=1920x1080,CODECS="avc1.640028"
https://cdn.example.test/video/1080p.m3u8
''';
    final result = parser.parse(
      manifest,
      baseUri: Uri.parse('https://cdn.example.test/master/playlist.m3u8'),
    );

    expect(result.kind, HlsPlaylistKind.master);
    expect(result.independentSegments, isTrue);
    expect(result.variants, hasLength(2));
    expect(result.variants.first.uri.path, '/master/video/720p.m3u8');
    expect(result.variants.first.bandwidth, 1280000);
    expect(result.variants.first.width, 1280);
    expect(result.variants.first.height, 720);
    expect(result.variants.first.codecs, contains('avc1'));
  });

  test('distinguishes a media playlist and resolves segments with sequence metadata', () {
    const manifest = '''#EXTM3U
#EXT-X-TARGETDURATION:6
#EXT-X-MEDIA-SEQUENCE:42
#EXTINF:5.5,Opening
segment-42.ts
#EXTINF:6.0,
https://cdn.example.test/live/segment-43.ts
#EXT-X-ENDLIST
''';
    final result = parser.parse(
      manifest,
      baseUri: Uri.parse('https://cdn.example.test/live/index.m3u8'),
    );

    expect(result.kind, HlsPlaylistKind.media);
    expect(result.targetDuration, 6);
    expect(result.mediaSequence, 42);
    expect(result.endList, isTrue);
    expect(result.isLive, isFalse);
    expect(result.segments.first.sequence, 42);
    expect(result.segments.first.uri.path, '/live/segment-42.ts');
    expect(result.segments.first.title, 'Opening');
    expect(result.segments.last.sequence, 43);
  });

  test('rejects missing headers, malformed directives, credentials, and mixed playlist types', () {
    expect(() => parser.parse('not hls'), throwsA(isA<HlsParserException>()));
    expect(
      () => parser.parse('#EXTM3U\n#EXT-X-STREAM-INF:BANDWIDTH=1\n'),
      throwsA(isA<HlsParserException>()),
    );
    expect(
      () => parser.parse('#EXTM3U\n#EXT-X-TARGETDURATION:0\n'),
      throwsA(isA<HlsParserException>()),
    );
    expect(
      () => parser.parse('#EXTM3U\n#EXTINF:1,One\nrelative.ts\n'),
      throwsA(isA<HlsParserException>()),
    );
    expect(
      () => parser.parse(
        '#EXTM3U\n#EXT-X-STREAM-INF:BANDWIDTH=1\nhttps://user:pass@example.test/a.m3u8\n',
      ),
      throwsA(isA<HlsParserException>()),
    );
    expect(
      () => parser.parse(
        '#EXTM3U\n#EXT-X-STREAM-INF:BANDWIDTH=1\na.m3u8\n#EXTINF:1,One\nb.ts\n',
        baseUri: Uri.parse('https://example.test/'),
      ),
      throwsA(isA<HlsParserException>()),
    );
  });

  test('enforces configured manifest size and segment limits', () {
    expect(
      () => HlsParser(maxCharacters: 5).parse('#EXTM3U'),
      throwsA(isA<HlsParserException>()),
    );
    expect(
      () => HlsParser(maxSegments: 1).parse(
        '#EXTM3U\n#EXTINF:1\na.ts\n#EXTINF:1\nb.ts\n',
        baseUri: Uri.parse('https://example.test/'),
      ),
      throwsA(isA<HlsParserException>()),
    );
  });
}
