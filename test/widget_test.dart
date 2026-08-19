import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:samo_iptv_player/main.dart';

void main() {
  testWidgets('shell renders Live TV and truthful empty-provider state', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: SamoIptvApp()));

    expect(find.text('Samo IPTV Player'), findsOneWidget);
    expect(find.text('Live TV'), findsWidgets);
    expect(
      find.text('Register a provider to load Live TV channels.'),
      findsOneWidget,
    );
    expect(find.text('Movies'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });

  testWidgets('shell navigates to catalogue and settings destinations', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: SamoIptvApp()));

    await tester.tap(find.text('Movies').last);
    await tester.pumpAndSettle();
    expect(find.text('Register a provider to load Movies.'), findsOneWidget);

    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle();
    expect(find.text('Targets'), findsOneWidget);
    expect(find.textContaining('0 provider(s) registered'), findsOneWidget);
    expect(find.text('Smart Import'), findsOneWidget);
  });
}
