import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:media_kit/media_kit.dart';

import 'application/application.dart';
import 'infrastructure/drift_database.dart';
import 'infrastructure/network_transports.dart';
import 'infrastructure/secure_storage.dart';
import 'presentation/iptv_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();
  final secureStore = FlutterSecureKeyValueStore();
  runApp(
    ProviderScope(
      overrides: [
        providerFactoryProvider.overrideWithValue(HttpProviderFactory()),
        persistenceStoreProvider.overrideWithValue(
          DriftPersistenceStore(AppDatabase.defaults()),
        ),
        credentialStoreProvider.overrideWithValue(
          SecureCredentialStore(store: secureStore),
        ),
        sessionStoreProvider.overrideWithValue(
          SecureSessionStore(store: secureStore),
        ),
      ],
      child: const SamoIptvApp(),
    ),
  );
}

final class SamoIptvApp extends StatelessWidget {
  const SamoIptvApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Samo IPTV Player',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4F8CFF),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const IptvShellScreen(),
    );
  }
}

final class MigrationFoundationScreen extends StatelessWidget {
  const MigrationFoundationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Samo IPTV Player')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Flutter migration foundation',
                  style: theme.textTheme.headlineMedium,
                ),
                const SizedBox(height: 16),
                const Text(
                  'The multiplatform Flutter project, provider application layer, structured HLS parsing, '
                  'production persistence contracts, and secure-storage boundary are in place. '
                  'Platform playback and full feature UI remain later migration tasks and are not represented '
                  'as complete here.',
                ),
                const SizedBox(height: 24),
                const _FoundationStatus(
                  label: 'Toolchain',
                  value: 'Flutter 3.47.0 / Dart 3.13.0',
                ),
                const _FoundationStatus(
                  label: 'Targets',
                  value: 'Android · iOS · Windows · macOS · Linux · Web',
                ),
                const _FoundationStatus(
                  label: 'Verified locally',
                  value: 'Analysis · 43 tests · Web release bundle',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

final class _FoundationStatus extends StatelessWidget {
  const _FoundationStatus({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
