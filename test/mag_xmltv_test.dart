import 'package:flutter_test/flutter_test.dart';
import 'package:samo_iptv_player/core/failures.dart';
import 'package:samo_iptv_player/domain/domain.dart';
import 'package:samo_iptv_player/infrastructure/mag.dart';
import 'package:samo_iptv_player/infrastructure/xmltv.dart';

final class _SyntheticMagTransport implements MagTransport {
  @override
  Future<Map<String, Object?>> handshake({
    required Uri portal,
    required String macAddress,
  }) async => {'token': 'synthetic-token'};

  @override
  Future<List<Map<String, Object?>>> liveCategories({
    required Uri portal,
    required String token,
  }) async => const [
    {'id': 'news', 'title': 'News'},
  ];

  @override
  Future<List<Map<String, Object?>>> liveChannels({
    required Uri portal,
    required String token,
  }) async => const [
    {'id': '100', 'name': 'Synthetic News', 'category_id': 'news'},
  ];

  @override
  Future<List<Map<String, Object?>>> epg({
    required Uri portal,
    required String token,
    required String channelId,
  }) async => const [
    {
      'start': '2026-01-01T12:00:00Z',
      'end': '2026-01-01T13:00:00Z',
      'title': 'Synthetic Programme',
    },
  ];

  @override
  Future<String> streamUrl({
    required Uri portal,
    required String token,
    required String channelId,
  }) async => 'https://media.example.test/$channelId.ts';
}

final class _SyntheticXmltvLoader implements XmltvSourceLoader {
  _SyntheticXmltvLoader(this.text);

  final String text;

  @override
  Future<String> load(Uri source) async => text;
}

void main() {
  test('MAG laboratory and adapter preserve the evidence boundary', () async {
    const lab = DeterministicMagProtocolLab();
    expect(lab.handshake('00:11:22:33:44:55').token, 'fixture-token');
    expect(lab.liveChannels(), hasLength(2));

    final provider = Provider.create(
      id: 'mag',
      name: 'Synthetic MAG',
      type: ProviderType.magStalker,
      baseUrl: 'https://portal.example.test',
    );
    final adapter = MagAdapter(
      provider: provider,
      profile: MagPortalProfile.create('https://portal.example.test/'),
      transport: _SyntheticMagTransport(),
    );
    await adapter.authenticate(
      const ProviderCredentials(macAddress: '00:11:22:33:44:55'),
    );
    expect(adapter.sessionState, MagSessionState.authenticated);
    expect((await adapter.getCategories()).single.name, 'News');
    final channel = (await adapter.getLiveChannels()).single;
    expect(channel.id, 'mag:100');
    expect((await adapter.getEpg('100')).single.title, 'Synthetic Programme');
    final resolved = await adapter.resolveStream(
      PlaybackRequest(
        providerId: 'mag',
        contentId: '100',
        stream: channel.stream!,
      ),
    );
    expect(resolved.stream.url!.host, 'media.example.test');
    expect(resolved.resolvedStream?.protocol, StreamProtocol.mpegTs);
    expect(resolved.resolvedStream?.providerIdentity, 'mag');
    expect(adapter.isProductionCompatibilityVerified, isFalse);
    expect(
      () => adapter.getMovies(),
      throwsA(isA<UnsupportedPlatformFailure>()),
    );
    await adapter.logout();
    expect(adapter.sessionState, MagSessionState.noSession);
  });

  test('MAG rejects missing MAC identity', () async {
    final provider = Provider.create(
      id: 'mag',
      name: 'Synthetic MAG',
      type: ProviderType.magStalker,
      baseUrl: 'https://portal.example.test',
    );
    final adapter = MagAdapter(
      provider: provider,
      profile: MagPortalProfile.create('https://portal.example.test'),
      transport: _SyntheticMagTransport(),
    );
    expect(
      () => adapter.authenticate(const ProviderCredentials()),
      throwsA(isA<ProviderAuthenticationFailure>()),
    );
  });

  test(
    'XMLTV parser maps only explicitly mapped channels and preserves metadata',
    () async {
      const xml = '''<?xml version="1.0"?>
<tv>
  <programme channel="source-1" start="20260101120000 +0000" stop="20260101130000 +0000">
    <title>Synthetic Programme</title><desc>Safe description</desc><category>News</category>
  </programme>
  <programme channel="unmapped" start="20260101120000 +0000" stop="20260101130000 +0000"><title>Ignored</title></programme>
</tv>''';
      const parser = XmltvParser();
      final entries = parser.parse(
        xml,
        channelMapping: const {'source-1': 'provider:channel-1'},
      );
      expect(entries, hasLength(1));
      expect(entries.single.channelId, 'provider:channel-1');
      expect(entries.single.description, 'Safe description');
      expect(entries.single.category, 'News');

      final adapter = XmltvSourceAdapter(loader: _SyntheticXmltvLoader(xml));
      expect(
        await adapter.load(
          Uri.parse('file:///tmp/guide.xml'),
          channelMapping: const {'source-1': 'provider:channel-1'},
        ),
        hasLength(1),
      );
      expect(
        () => adapter.load(
          Uri.parse('https://remote.example.test/guide.xml'),
          channelMapping: const {},
        ),
        throwsA(isA<InvalidPlaylistFailure>()),
      );
    },
  );

  test(
    'XMLTV parser rejects malformed, invalid schedule, and oversized documents',
    () {
      const parser = XmltvParser(maxCharacters: 20);
      expect(
        () => parser.parse(
          '<tv>this document is deliberately oversized</tv>',
          channelMapping: const {},
        ),
        throwsA(isA<XmltvParserException>()),
      );
      expect(
        () => XmltvParser().parse(
          '<tv><programme channel="x" start="bad" stop="bad"><title>x</title></programme></tv>',
          channelMapping: const {'x': 'c'},
        ),
        throwsA(isA<XmltvParserException>()),
      );
    },
  );
}
