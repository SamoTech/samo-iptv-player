import 'package:flutter_riverpod/flutter_riverpod.dart' as riverpod;

import 'storage_contract.dart';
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

final class UnconfiguredProviderFactory implements ProviderFactory {
  const UnconfiguredProviderFactory();

  @override
  IptvProviderAdapter create(ProviderConfiguration configuration) {
    throw UnsupportedPlatformFailure(
      'No production provider factory was configured for this runtime.',
    );
  }
}
