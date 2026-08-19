import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:samo_iptv_player/main.dart';

void main() {
  registerTask41WidgetTests();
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

  testWidgets('Settings diagnostics exposes safe runtime state and refresh', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: SamoIptvApp()));

    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle();
    expect(find.text('Diagnostics'), findsOneWidget);
    await tester.tap(find.text('Diagnostics'));
    await tester.pumpAndSettle();

    expect(find.text('Connection state'), findsOneWidget);
    expect(find.text('Backend'), findsOneWidget);
    expect(find.text('Web persistence assets'), findsOneWidget);
    expect(
      find.text(
        'Sensitive provider URLs, credentials, cookies, authorization headers, and signed URLs are intentionally omitted.',
      ),
      findsOneWidget,
    );
    expect(find.text('Refresh diagnostics'), findsOneWidget);
  });

  testWidgets('Smart Import detects a pasted M3U URL before add', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: SamoIptvApp()));

    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Smart Import'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Paste a provider URL or an extended M3U playlist.'),
      findsOneWidget,
    );
    await tester.enterText(
      find.byType(TextField).first,
      'https://example.com/channels.m3u',
    );
    await tester.tap(find.text('Detect source'));
    await tester.pumpAndSettle();

    expect(find.text('Detected: M3U playlist'), findsOneWidget);
    expect(find.text('m3u:example.com · example.com'), findsOneWidget);
    expect(find.text('Validate and add'), findsOneWidget);
  });
}

void registerTask41WidgetTests() {
  testWidgets('Settings opens the provider manager screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: SamoIptvApp()));

    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Provider manager'));
    await tester.pumpAndSettle();

    expect(find.text('Provider manager'), findsOneWidget);
    expect(
      find.text(
        'No providers registered. Use Add provider to start Smart Import.',
      ),
      findsOneWidget,
    );
    expect(find.text('Add provider'), findsOneWidget);
  });
}
