import 'package:flutter_riverpod/flutter_riverpod.dart' as riverpod;

import '../core/failures.dart';
import '../domain/domain.dart';
import 'provider_architecture.dart';
import 'runtime_dependencies.dart';
import 'storage_contract.dart';
import 'provider_contract.dart';

final providerRegistryProvider = riverpod.Provider<InMemoryProviderRegistry>((
  ref,
) {
  return InMemoryProviderRegistry();
});

final providerApplicationServiceProvider =
    riverpod.Provider<ProviderApplicationService>((ref) {
      return ProviderApplicationService(
        registry: ref.read(providerRegistryProvider),
        persistence: ref.read(persistenceStoreProvider),
        credentialStore: ref.read(credentialStoreProvider),
        sessionStore: ref.read(sessionStoreProvider),
      );
    });

final providerControllerProvider =
    riverpod.NotifierProvider<ProviderController, ProviderApplicationState>(
      ProviderController.new,
    );

enum ProviderApplicationPhase { idle, loading, ready, error }

final class ProviderApplicationState {
  const ProviderApplicationState({
    this.phase = ProviderApplicationPhase.idle,
    this.providers = const [],
    this.activeProviderId,
    this.capabilities = const {},
    this.providerCapabilities,
    this.serverInfo,
    this.accountInfo,
    this.health,
    this.lastError,
  });

  final ProviderApplicationPhase phase;
  final List<Provider> providers;
  final String? activeProviderId;
  final Set<ProviderCapability> capabilities;
  final ProviderCapabilities? providerCapabilities;
  final ServerInfo? serverInfo;
  final AccountInfo? accountInfo;
  final ProviderHealth? health;
  final AppFailure? lastError;

  ProviderApplicationState copyWith({
    ProviderApplicationPhase? phase,
    List<Provider>? providers,
    String? activeProviderId,
    Set<ProviderCapability>? capabilities,
    ProviderCapabilities? providerCapabilities,
    ServerInfo? serverInfo,
    AccountInfo? accountInfo,
    ProviderHealth? health,
    AppFailure? lastError,
    bool clearActiveProvider = false,
    bool clearProviderSnapshot = false,
    bool clearHealth = false,
    bool clearError = false,
  }) => ProviderApplicationState(
    phase: phase ?? this.phase,
    providers: providers ?? this.providers,
    activeProviderId: clearActiveProvider
        ? null
        : activeProviderId ?? this.activeProviderId,
    capabilities: capabilities ?? this.capabilities,
    providerCapabilities: clearProviderSnapshot
        ? null
        : providerCapabilities ?? this.providerCapabilities,
    serverInfo: clearProviderSnapshot ? null : serverInfo ?? this.serverInfo,
    accountInfo: clearProviderSnapshot ? null : accountInfo ?? this.accountInfo,
    health: clearHealth ? null : health ?? this.health,
    lastError: clearError ? null : lastError ?? this.lastError,
  );
}

final class ProviderApplicationSnapshot {
  const ProviderApplicationSnapshot({
    required this.capabilities,
    this.serverInfo,
    this.accountInfo,
  });

  final ProviderCapabilities capabilities;
  final ServerInfo? serverInfo;
  final AccountInfo? accountInfo;
}

final class ProviderApplicationService {
  ProviderApplicationService({
    required this.registry,
    PersistenceStore? persistence,
    CredentialStore? credentialStore,
    SessionStore? sessionStore,
  }) : _guard = ProviderResultGuard(registry),
       persistence = persistence ?? InMemoryPersistenceStore(),
       credentialStore = credentialStore ?? InMemoryCredentialStore(),
       sessionStore = sessionStore ?? VolatileSessionStore();

  final InMemoryProviderRegistry registry;
  final PersistenceStore persistence;
  final CredentialStore credentialStore;
  final SessionStore sessionStore;
  final ProviderResultGuard _guard;
  bool _persistenceReady = false;
  bool _hydrated = false;

  List<Provider> get providers => registry.providers;

  Provider validateProvider(ProviderConfiguration configuration) {
    if (configuration.baseUrl.host.isEmpty ||
        (configuration.baseUrl.scheme != 'http' &&
            configuration.baseUrl.scheme != 'https')) {
      throw const InvalidStreamFailure(
        'Provider base URL must be a valid HTTP(S) URL.',
      );
    }
    return configuration.asProvider;
  }

  Future<ProviderSession?> registerProvider({
    required ProviderConfiguration configuration,
    required ProviderFactory factory,
    ProviderCredentials? credentials,
  }) async {
    validateProvider(configuration);
    await _ensurePersistence();
    final providerId = configuration.identity.value;
    final alreadyRegistered = registry.find(providerId) != null;
    final alreadyPersisted = await persistence.transaction(
      (tx) async =>
          tx.providers.any((entry) => entry.provider.id == providerId),
    );
    if (alreadyRegistered || alreadyPersisted) {
      throw const ProviderProtocolFailure(
        'A provider with this identity is already registered.',
      );
    }
    final adapter = factory.create(configuration);
    registry.register(adapter);
    try {
      final session = credentials == null
          ? null
          : await adapter.authenticate(credentials);
      final now = DateTime.now().toUtc();
      await persistence.transaction((tx) async {
        tx.saveProvider(
          PersistedProvider(
            provider: configuration.asProvider,
            createdAt: now,
            updatedAt: now,
          ),
        );
      });
      if (credentials != null) {
        await credentialStore.write(configuration.identity.value, credentials);
        if (session != null) await sessionStore.write(session);
      }
      registry.activate(configuration.identity.value);
      return session;
    } catch (_) {
      registry.remove(configuration.identity.value);
      rethrow;
    }
  }

  Future<void> hydrateProviders({required ProviderFactory factory}) async {
    if (_hydrated) return;
    await _ensurePersistence();
    final persisted = await persistence.transaction(
      (tx) async => List<PersistedProvider>.unmodifiable(tx.providers),
    );
    AppFailure? firstFailure;
    for (final entry in persisted) {
      if (registry.find(entry.provider.id) != null) continue;
      try {
        registry.register(
          factory.create(
            ProviderConfiguration(
              identity: ProviderIdentity.create(entry.provider.id),
              type: entry.provider.type,
              baseUrl: entry.provider.baseUrl,
              displayName: entry.provider.name,
              isEnabled: entry.provider.isEnabled,
            ),
          ),
        );
      } on AppFailure catch (error) {
        firstFailure ??= error;
      } catch (error) {
        firstFailure ??= ProviderProtocolFailure(error.toString());
      }
    }
    if (registry.activeProviderId == null) {
      for (final provider in registry.providers) {
        if (provider.isEnabled) {
          registry.activate(provider.id);
          break;
        }
      }
    }
    _hydrated = true;
    if (firstFailure != null && registry.providers.isEmpty) {
      throw firstFailure;
    }
  }

  Future<void> removeProvider(String providerId) async {
    await _ensurePersistence();
    final adapter = registry.find(providerId);
    if (adapter != null) await adapter.logout();
    await credentialStore.delete(providerId);
    await sessionStore.delete(providerId);
    await persistence.transaction((tx) async => tx.removeProvider(providerId));
    registry.remove(providerId);
  }

  Future<ProviderSession?> updateProvider({
    required String providerId,
    required ProviderConfiguration configuration,
    required ProviderFactory factory,
    ProviderCredentials? credentials,
  }) async {
    validateProvider(configuration);
    await _ensurePersistence();
    final oldAdapter = _adapter(providerId);
    final newProviderId = configuration.identity.value;
    if (newProviderId != providerId) {
      final duplicateRegistry = registry.find(newProviderId) != null;
      final duplicatePersistence = await persistence.transaction(
        (tx) async =>
            tx.providers.any((entry) => entry.provider.id == newProviderId),
      );
      if (duplicateRegistry || duplicatePersistence) {
        throw const ProviderProtocolFailure(
          'A provider with this identity is already registered.',
        );
      }
    }
    final wasActive = registry.activeProviderId == providerId;
    final newAdapter = factory.create(configuration);
    final effectiveCredentials =
        credentials ??
        await credentialStore.read(providerId) ??
        const ProviderCredentials();
    final session = await newAdapter.authenticate(effectiveCredentials);
    final now = DateTime.now().toUtc();
    await persistence.transaction((tx) async {
      tx.removeProvider(providerId);
      tx.saveProvider(
        PersistedProvider(
          provider: configuration.asProvider,
          createdAt: now,
          updatedAt: now,
        ),
      );
    });
    if (newProviderId != providerId) {
      await credentialStore.delete(providerId);
      await sessionStore.delete(providerId);
    }
    await credentialStore.write(newProviderId, effectiveCredentials);
    await sessionStore.write(session);
    registry.replace(providerId, newAdapter);
    if (wasActive) {
      registry.activate(newProviderId);
    } else {
      registry.deactivate(newProviderId);
    }
    await oldAdapter.logout();
    return session;
  }

  Future<void> switchProvider(String providerId) async {
    if (registry.find(providerId) == null) {
      throw const ProviderProtocolFailure(
        'The selected provider is not registered.',
      );
    }
    await registry.switchTo(providerId);
  }

  Future<void> activateProvider(String providerId) =>
      switchProvider(providerId);

  Future<void> disconnectProvider(String providerId) async {
    final adapter = _adapter(providerId);
    await adapter.logout();
    await sessionStore.delete(providerId);
    registry.deactivate(providerId);
  }

  Future<void> deactivateProvider(String providerId) async {
    if (registry.find(providerId) == null) {
      throw const ProviderProtocolFailure(
        'The selected provider is not registered.',
      );
    }
    registry.deactivate(providerId);
  }

  Set<ProviderCapability> getProviderCapabilities(String providerId) {
    final adapter = _adapter(providerId);
    return Set.unmodifiable(adapter.capabilities);
  }

  ProviderApplicationSnapshot snapshot(String providerId) {
    final adapter = _adapter(providerId);
    final information = adapter is ProviderInformationSource
        ? adapter as ProviderInformationSource
        : null;
    return ProviderApplicationSnapshot(
      capabilities: ProviderCapabilities(
        Set.unmodifiable(adapter.capabilities),
      ),
      serverInfo: information?.serverInfo,
      accountInfo: information?.accountInfo,
    );
  }

  Future<ProviderHealth> checkProviderHealth(String providerId) async {
    final adapter = _adapter(providerId);
    final generation = _guard.capture(providerId);
    final health = await adapter.healthCheck();
    return _guard.accept(providerId, generation, health);
  }

  Future<ProviderSession> refreshProviderSession(
    String providerId,
    ProviderCredentials credentials,
  ) async {
    final adapter = _adapter(providerId);
    final generation = _guard.capture(providerId);
    final session = await adapter.authenticate(credentials);
    final accepted = _guard.accept(providerId, generation, session);
    await credentialStore.write(providerId, credentials);
    await sessionStore.write(accepted);
    return accepted;
  }

  Future<ResolvedPlayback> resolveProviderStream(
    PlaybackRequest request,
  ) async {
    final adapter = _adapter(request.providerId);
    final generation = _guard.capture(request.providerId);
    final resolved = await adapter.resolveStream(request);
    return _guard.accept(request.providerId, generation, resolved);
  }

  Future<void> _ensurePersistence() async {
    if (_persistenceReady) return;
    await persistence.migrate();
    _persistenceReady = true;
  }

  IptvProviderAdapter _adapter(String providerId) {
    final adapter = registry.find(providerId);
    if (adapter == null) {
      throw const ProviderProtocolFailure('The provider is not registered.');
    }
    return adapter;
  }
}

class ProviderController extends riverpod.Notifier<ProviderApplicationState> {
  late ProviderApplicationService _service;

  @override
  ProviderApplicationState build() {
    _service = ref.read(providerApplicationServiceProvider);
    return const ProviderApplicationState();
  }

  Future<void> registerProvider({
    required ProviderConfiguration configuration,
    required ProviderFactory factory,
    ProviderCredentials? credentials,
  }) async {
    await _run(() async {
      await _service.registerProvider(
        configuration: configuration,
        factory: factory,
        credentials: credentials,
      );
      _syncProviderState(configuration.identity.value);
    });
  }

  Future<void> updateProvider({
    required String providerId,
    required ProviderConfiguration configuration,
    required ProviderFactory factory,
    ProviderCredentials? credentials,
  }) async {
    await _run(() async {
      await _service.updateProvider(
        providerId: providerId,
        configuration: configuration,
        factory: factory,
        credentials: credentials,
      );
      _syncProviderState(_service.registry.activeProviderId);
    });
  }

  Future<void> removeProvider(String providerId) async {
    await _run(() async {
      await _service.removeProvider(providerId);
      final removedActive = state.activeProviderId == providerId;
      if (removedActive) {
        _syncProviderState(null);
      } else {
        state = state.copyWith(
          phase: ProviderApplicationPhase.ready,
          providers: _service.providers,
          clearError: true,
        );
      }
    });
  }

  Future<void> switchProvider(String providerId) async {
    await _run(() async {
      await _service.switchProvider(providerId);
      _syncProviderState(providerId);
    });
  }

  Future<void> deactivateProvider(String providerId) async {
    await _run(() async {
      await _service.deactivateProvider(providerId);
      if (state.activeProviderId == providerId) {
        _syncProviderState(null);
      } else {
        state = state.copyWith(
          phase: ProviderApplicationPhase.ready,
          clearError: true,
        );
      }
    });
  }

  Future<void> hydrateProviders({required ProviderFactory factory}) async {
    await _run(() async {
      await _service.hydrateProviders(factory: factory);
      _syncProviderState(_service.registry.activeProviderId);
    });
  }

  Future<void> refreshSession(
    String providerId,
    ProviderCredentials credentials,
  ) async {
    await _run(() async {
      await _service.refreshProviderSession(providerId, credentials);
      _syncProviderState(providerId, clearHealth: true);
    });
  }

  Future<void> checkHealth(String providerId) async {
    await _run(() async {
      final health = await _service.checkProviderHealth(providerId);
      _syncProviderState(providerId, health: health);
    });
  }

  void loadCapabilities(String providerId) {
    _syncProviderState(providerId, phase: state.phase);
  }

  void _syncProviderState(
    String? providerId, {
    ProviderApplicationPhase phase = ProviderApplicationPhase.ready,
    ProviderHealth? health,
    bool clearHealth = false,
  }) {
    if (providerId == null) {
      state = state.copyWith(
        phase: phase,
        providers: _service.providers,
        capabilities: const {},
        clearActiveProvider: true,
        clearProviderSnapshot: true,
        health: health,
        clearHealth: clearHealth,
        clearError: true,
      );
      return;
    }
    final snapshot = _service.snapshot(providerId);
    state = state.copyWith(
      phase: phase,
      providers: _service.providers,
      activeProviderId: providerId,
      capabilities: snapshot.capabilities.asSet,
      providerCapabilities: snapshot.capabilities,
      serverInfo: snapshot.serverInfo,
      accountInfo: snapshot.accountInfo,
      health: health,
      clearHealth: clearHealth,
      clearError: true,
    );
  }

  Future<void> _run(Future<void> Function() action) async {
    state = state.copyWith(
      phase: ProviderApplicationPhase.loading,
      clearError: true,
    );
    try {
      await action();
    } on AppFailure catch (error) {
      state = state.copyWith(
        phase: ProviderApplicationPhase.error,
        lastError: error,
      );
      rethrow;
    } catch (error) {
      final failure = ProviderProtocolFailure(error.toString());
      state = state.copyWith(
        phase: ProviderApplicationPhase.error,
        lastError: failure,
      );
      throw failure;
    }
  }
}
