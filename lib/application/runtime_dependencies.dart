import 'package:flutter_riverpod/flutter_riverpod.dart' as riverpod;

import 'storage_contract.dart';

final persistenceStoreProvider = riverpod.Provider<PersistenceStore>(
  (ref) => InMemoryPersistenceStore(),
);
final credentialStoreProvider = riverpod.Provider<CredentialStore>(
  (ref) => InMemoryCredentialStore(),
);
final sessionStoreProvider = riverpod.Provider<SessionStore>(
  (ref) => VolatileSessionStore(),
);
