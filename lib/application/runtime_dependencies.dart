import 'package:flutter_riverpod/flutter_riverpod.dart' as riverpod;

import 'storage_contract.dart';
import 'playback_contract.dart';
import 'provider_architecture.dart';
import 'provider_contract.dart';
import '../core/failures.dart';

final persistenceStoreProvider = riverpod.Provider<PersistenceStore>(
  (ref) => InMemoryPersistenceStore(),
);
final credentialStoreProvider = riverpod.Provider<CredentialStore>(
  (ref) => InMemoryCredentialStore(),
);
final sessionStoreProvider = riverpod.Provider<SessionStore>(
  (ref) => VolatileSessionStore(),
);

final providerFactoryProvider = riverpod.Provider<ProviderFactory>(
  (ref) => const UnconfiguredProviderFactory(),
);

/// Last sanitized playback snapshot for diagnostics UI.
/// The PlaybackSession remains the sole lifecycle owner; this is observation only.
final playbackDiagnosticsProvider =
    riverpod.NotifierProvider<PlaybackDiagnosticsNotifier, PlaybackState?>(
      PlaybackDiagnosticsNotifier.new,
    );

final class PlaybackDiagnosticsNotifier
    extends riverpod.Notifier<PlaybackState?> {
  @override
  PlaybackState? build() => null;

  void publish(PlaybackState value) => state = value;
}

final class UnconfiguredProviderFactory implements ProviderFactory {
  const UnconfiguredProviderFactory();

  @override
  IptvProviderAdapter create(ProviderConfiguration configuration) {
    throw UnsupportedPlatformFailure(
      'No production provider factory was configured for this runtime.',
    );
  }
}
