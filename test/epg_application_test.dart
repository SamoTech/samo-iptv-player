import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:samo_iptv_player/application/epg_application.dart';
import 'package:samo_iptv_player/infrastructure/xmltv.dart';

final class _FakeXmltvLoader implements XmltvSourceLoader {
  _FakeXmltvLoader(this.content);

  final String content;

  @override
  Future<String> load(Uri source) async => content;
}

void main() {
  const xml =
      '''<?xml version="1.0"?><tv><programme channel="source-1" start="20260101090000 +0000" stop="20260101100000 +0000"><title>Morning</title><desc>News</desc></programme></tv>''';
  final source = Uri.file('/tmp/guide.xml');

  test('refreshes XMLTV through the application boundary', () async {
    final service = EpgApplicationService(
      adapter: XmltvSourceAdapter(loader: _FakeXmltvLoader(xml)),
    );
    final stateChanges = <EpgState>[];
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final subscription = container.listen(
      epgControllerProvider,
      (_, next) => stateChanges.add(next),
      fireImmediately: true,
    );
    addTearDown(subscription.close);

    await container
        .read(epgControllerProvider.notifier)
        .refresh(
          service,
          source,
          channelMapping: const {'source-1': 'channel-1'},
        );

    final state = container.read(epgControllerProvider);
    expect(state.phase, EpgPhase.ready);
    expect(state.entries.single.channelId, 'channel-1');
    expect(state.entries.single.title, 'Morning');
    expect(stateChanges, isNotEmpty);
  });

  test('translates malformed XMLTV into application error state', () async {
    final service = EpgApplicationService(
      adapter: XmltvSourceAdapter(loader: _FakeXmltvLoader('<bad')),
    );
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await expectLater(
      container
          .read(epgControllerProvider.notifier)
          .refresh(
            service,
            source,
            channelMapping: const {'source-1': 'channel-1'},
          ),
      throwsA(isA<Exception>()),
    );
    expect(container.read(epgControllerProvider).phase, EpgPhase.error);
  });
}
