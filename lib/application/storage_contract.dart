import '../core/failures.dart';
import '../domain/models.dart';

final class PersistedProvider {
  const PersistedProvider({
    required this.provider,
    required this.createdAt,
    required this.updatedAt,
  });

  final Provider provider;
  final DateTime createdAt;
  final DateTime updatedAt;
}

abstract interface class PersistenceTransaction {
  List<PersistedProvider> get providers;
  List<Favorite> get favorites;
  List<HistoryEntry> get history;
  String? setting(String key);

  void saveProvider(PersistedProvider provider);
  void removeProvider(String providerId);
  void saveFavorite(Favorite favorite);
  void removeFavorite(Favorite favorite);
  void saveHistory(HistoryEntry entry);
  void setSetting(String key, String value);
}

abstract interface class PersistenceStore {
  int get schemaVersion;
  Future<void> migrate();
  Future<T> transaction<T>(
    Future<T> Function(PersistenceTransaction transaction) action,
  );
}

final class InMemoryPersistenceStore implements PersistenceStore {
  InMemoryPersistenceStore({this.targetSchemaVersion = 1});

  @override
  int get schemaVersion => _version;

  final int targetSchemaVersion;
  int _version = 0;
  _StorageState _state = _StorageState.empty();

  @override
  Future<void> migrate() async {
    if (targetSchemaVersion < _version) {
      throw const StorageFailure(
        'Storage migration cannot downgrade the schema.',
      );
    }
    _version = targetSchemaVersion;
  }

  @override
  Future<T> transaction<T>(
    Future<T> Function(PersistenceTransaction transaction) action,
  ) async {
    if (_version == 0) {
      throw const StorageFailure('Storage schema has not been migrated.');
    }
    final working = _state.copy();
    try {
      final result = await action(working);
      _state = working;
      return result;
    } catch (error) {
      if (error is AppFailure) rethrow;
      throw StorageFailure('Storage transaction rolled back: $error');
    }
  }
}

final class _StorageState implements PersistenceTransaction {
  _StorageState({
    required this.providerMap,
    required this.favoriteSet,
    required this.historyMap,
    required this.settings,
  });

  factory _StorageState.empty() => _StorageState(
    providerMap: {},
    favoriteSet: {},
    historyMap: {},
    settings: {},
  );

  final Map<String, PersistedProvider> providerMap;
  final Set<String> favoriteSet;
  final Map<String, HistoryEntry> historyMap;
  final Map<String, String> settings;

  _StorageState copy() => _StorageState(
    providerMap: Map.of(providerMap),
    favoriteSet: Set.of(favoriteSet),
    historyMap: Map.of(historyMap),
    settings: Map.of(settings),
  );

  @override
  List<PersistedProvider> get providers =>
      List.unmodifiable(providerMap.values);

  @override
  List<Favorite> get favorites => List.unmodifiable(
    favoriteSet.map((key) {
      final parts = key.split('|');
      return Favorite(
        providerId: parts[0],
        itemId: parts[1],
        itemType: parts[2],
      );
    }),
  );

  @override
  List<HistoryEntry> get history => List.unmodifiable(historyMap.values);

  @override
  String? setting(String key) => settings[key];

  @override
  void saveProvider(PersistedProvider provider) =>
      providerMap[provider.provider.id] = provider;

  @override
  void removeProvider(String providerId) {
    providerMap.remove(providerId);
    favoriteSet.removeWhere((key) => key.startsWith('$providerId|'));
    historyMap.removeWhere((key, _) => key.startsWith('$providerId|'));
  }

  String _favoriteKey(Favorite favorite) =>
      '${favorite.providerId}|${favorite.itemId}|${favorite.itemType}';

  @override
  void saveFavorite(Favorite favorite) =>
      favoriteSet.add(_favoriteKey(favorite));

  @override
  void removeFavorite(Favorite favorite) =>
      favoriteSet.remove(_favoriteKey(favorite));

  @override
  void saveHistory(HistoryEntry entry) =>
      historyMap['${entry.providerId}|${entry.itemId}|${entry.itemType}'] =
          entry;

  @override
  void setSetting(String key, String value) => settings[key] = value;
}

abstract interface class CredentialStore {
  Future<void> write(String providerId, ProviderCredentials credentials);
  Future<ProviderCredentials?> read(String providerId);
  Future<void> delete(String providerId);
}

abstract interface class SessionStore {
  Future<void> write(ProviderSession session);
  Future<ProviderSession?> read(String providerId);
  Future<void> delete(String providerId);
  Future<void> clear();
}

/// Test-only volatile credential store. It must not be used as a production persistence backend.
final class InMemoryCredentialStore implements CredentialStore {
  final Map<String, ProviderCredentials> _values = {};

  @override
  Future<void> write(
    String providerId,
    ProviderCredentials credentials,
  ) async => _values[providerId] = credentials;

  @override
  Future<ProviderCredentials?> read(String providerId) async =>
      _values[providerId];

  @override
  Future<void> delete(String providerId) async => _values.remove(providerId);
}

final class VolatileSessionStore implements SessionStore {
  final Map<String, ProviderSession> _values = {};

  @override
  Future<void> write(ProviderSession session) async =>
      _values[session.providerId] = session;

  @override
  Future<ProviderSession?> read(String providerId) async => _values[providerId];

  @override
  Future<void> delete(String providerId) async => _values.remove(providerId);

  @override
  Future<void> clear() async => _values.clear();
}
