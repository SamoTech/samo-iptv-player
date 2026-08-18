import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:samo_iptv_player/main.dart';

void main() {
  testWidgets('migration foundation shell reports verified scope', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: SamoIptvApp()));

    expect(find.text('Samo IPTV Player'), findsOneWidget);
    expect(find.text('Flutter migration foundation'), findsOneWidget);
    expect(find.text('Flutter 3.47.0 / Dart 3.13.0'), findsOneWidget);
    expect(
      find.textContaining('Provider adapters, persistence, playback'),
      findsOneWidget,
    );
  });
}
