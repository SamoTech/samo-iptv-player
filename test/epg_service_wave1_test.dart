import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:samo_iptv_player/application/application.dart';
import 'package:samo_iptv_player/core/failures.dart';
import 'package:samo_iptv_player/domain/domain.dart';
import 'package:samo_iptv_player/infrastructure/xmltv.dart';

final class _WaveXmltvLoader implements XmltvSourceLoader {
  const _WaveXmltvLoader(this.text);

  final String text;

  @override
  Future<String> load(Uri source) async => text;
}

final _epgEntries = [
  EpgEntry(
    id: 'programme-1',
    channelId: 'channel-1',
    title: 'Current Programme',
    startsAt: DateTime.utc(2026, 1, 1, 12),
    endsAt: DateTime.utc(2026, 1, 1, 13),
  ),
  EpgEntry(
    id: 'programme-2',
    channelId: 'channel-1',
    title: 'Next Programme',
    startsAt: DateTime.utc(2026, 1, 1, 13),
    endsAt: DateTime.utc(2026, 1, 1, 14),
  ),
];

void main() {
  test(
    'Xtream-style EPG service refreshes and queries current and next',
    () async {
      final service = EpgService.xtream(
        loader: () async => _epgEntries,
        channelMapping: const {'source-1': 'channel-1'},
        clock: () => DateTime.utc(2026, 1, 1, 12, 30),
      );

      expect(service.source.kind, EpgSourceKind.xtream);
      expect(service.channelMapping(), {'source-1': 'channel-1'});
      expect(service.cache(), isEmpty);
      await service.refresh();
      expect(service.cache(), hasLength(2));
      expect(service.currentProgramme('channel-1')?.title, 'Current Programme');
      expect(service.nextProgramme('channel-1')?.title, 'Next Programme');
      expect(service.currentProgramme('missing'), isNull);
    },
  );

  test('XMLTV and M3U tvg-url factories preserve source boundaries', () async {
    const xml = '''<?xml version="1.0"?>
<tv>
  <programme channel="source-1" start="20260101120000 +0000" stop="20260101130000 +0000">
    <title>XMLTV Programme</title>
  </programme>
</tv>''';
    final loader = _WaveXmltvLoader(xml);
    final adapter = XmltvSourceAdapter(loader: loader);
    final source = Uri.parse('file:///tmp/guide.xml');

    final xmltv = EpgService.xmltv(
      adapter: adapter,
      source: source,
      channelMapping: const {'source-1': 'channel-1'},
    );
    await xmltv.refresh();
    expect(xmltv.source.kind, EpgSourceKind.xmltv);
    expect(xmltv.cache().single.channelId, 'channel-1');

    final m3u = EpgService.m3uTvgUrl(
      adapter: adapter,
      source: source,
      channelMapping: const {'source-1': 'channel-1'},
    );
    await m3u.refresh();
    expect(m3u.source.kind, EpgSourceKind.m3uTvgUrl);
    expect(m3u.cache().single.title, 'XMLTV Programme');
  });

  test(
    'invalidate clears cache and rejects stale refresh completion',
    () async {
      final first = Completer<List<EpgEntry>>();
      var calls = 0;
      final service = EpgService.xtream(
        loader: () {
          calls++;
          return calls == 1
              ? first.future
              : Future<List<EpgEntry>>.value(_epgEntries);
        },
      );

      final stale = service.refresh();
      await Future<void>.delayed(Duration.zero);
      service.invalidate();
      final fresh = service.refresh();
      first.complete(_epgEntries);
      await fresh;
      await expectLater(stale, throwsA(isA<ProviderProtocolFailure>()));
      expect(service.cache(), hasLength(2));

      service.invalidate();
      expect(service.cache(), isEmpty);
    },
  );
}
