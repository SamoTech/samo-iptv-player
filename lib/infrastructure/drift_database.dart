import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart';

import '../application/storage_contract.dart';
import '../core/failures.dart';
import '../domain/models.dart' as domain;

part 'drift_database.g.dart';

@TableIndex(name: 'provider_type_idx', columns: {#type})
@TableIndex(name: 'provider_base_url_idx', columns: {#baseUrl})
class ProviderRows extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get type => text()();
  TextColumn get baseUrl => text()();
  TextColumn get capabilities => text().withDefault(const Constant(''))();
  BoolColumn get isEnabled => boolean().withDefault(const Constant(true))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(name: 'favorite_provider_idx', columns: {#providerId})
@TableIndex(name: 'favorite_item_idx', columns: {#itemId})
class FavoriteRows extends Table {
  TextColumn get id => text()();
  TextColumn get providerId => text()();
  TextColumn get itemId => text()();
  TextColumn get itemType => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(name: 'history_provider_idx', columns: {#providerId})
@TableIndex(name: 'history_updated_idx', columns: {#updatedAt})
class HistoryRows extends Table {
  TextColumn get id => text()();
  TextColumn get providerId => text()();
  TextColumn get itemId => text()();
  TextColumn get itemType => text()();
  IntColumn get updatedAt => integer()();
  IntColumn get positionMs => integer().withDefault(const Constant(0))();
  IntColumn get durationMs => integer().nullable()();
  BoolColumn get completed => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

class SettingRows extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(tables: [ProviderRows, FavoriteRows, HistoryRows, SettingRows])
final class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  AppDatabase.defaults()
    : super(
        driftDatabase(
          name: 'samo_iptv_player',
          web: DriftWebOptions(
            sqlite3Wasm: Uri.parse('sqlite3.wasm'),
            driftWorker: Uri.parse('drift_worker.js'),
            onResult: (result) {
              debugPrint(
                'Drift Web persistence: '
                'implementation=${result.chosenImplementation}; '
                'missingFeatures=${result.missingFeatures}',
              );
            },
          ),
        ),
      );

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 1) await m.createAll();
    },
  );
}

final class DriftPersistenceStore implements PersistenceStore {
  DriftPersistenceStore(this.database);

  final AppDatabase database;
  bool _migrated = false;

  @override
  int get schemaVersion => database.schemaVersion;

  @override
  Future<void> migrate() async {
    await database.select(database.providerRows).get();
    _migrated = true;
  }

  @override
  Future<T> transaction<T>(
    Future<T> Function(PersistenceTransaction transaction) action,
  ) async {
    if (!_migrated) {
      throw const StorageFailure('Storage schema has not been migrated.');
    }
    try {
      return await database.transaction(() async {
        final tx = await _DriftTransaction.load(database);
        final result = await action(tx);
        await tx.commit(database);
        return result;
      });
    } on AppFailure {
      rethrow;
    } catch (error) {
      throw StorageFailure('Storage transaction rolled back: $error');
    }
  }
}

final class _DriftTransaction implements PersistenceTransaction {
  _DriftTransaction({
    required Map<String, PersistedProvider> providers,
    required Map<String, domain.Favorite> favorites,
    required Map<String, domain.HistoryEntry> history,
    required Map<String, String> settings,
  }) : _providerMap = providers,
       _favoriteMap = favorites,
       _historyMap = history,
       _settingsMap = settings;

  final Map<String, PersistedProvider> _providerMap;
  final Map<String, domain.Favorite> _favoriteMap;
  final Map<String, domain.HistoryEntry> _historyMap;
  final Map<String, String> _settingsMap;

  static Future<_DriftTransaction> load(AppDatabase database) async {
    final providerRows = await database.select(database.providerRows).get();
    final favoriteRows = await database.select(database.favoriteRows).get();
    final historyRows = await database.select(database.historyRows).get();
    final settingRows = await database.select(database.settingRows).get();
    return _DriftTransaction(
      providers: {
        for (final row in providerRows)
          row.id: PersistedProvider(
            provider: domain.Provider.create(
              id: row.id,
              name: row.name,
              type: domain.ProviderType.values.byName(row.type),
              baseUrl: row.baseUrl,
              capabilities: _decodeCapabilities(row.capabilities),
              isEnabled: row.isEnabled,
            ),
            createdAt: DateTime.fromMillisecondsSinceEpoch(
              row.createdAt,
              isUtc: true,
            ),
            updatedAt: DateTime.fromMillisecondsSinceEpoch(
              row.updatedAt,
              isUtc: true,
            ),
          ),
      },
      favorites: {
        for (final row in favoriteRows)
          _favoriteKey(
            row.providerId,
            row.itemId,
            row.itemType,
          ): domain.Favorite(
            providerId: row.providerId,
            itemId: row.itemId,
            itemType: row.itemType,
          ),
      },
      history: {
        for (final row in historyRows)
          _historyKey(
            row.providerId,
            row.itemId,
            row.itemType,
          ): domain.HistoryEntry(
            providerId: row.providerId,
            itemId: row.itemId,
            itemType: row.itemType,
            updatedAt: DateTime.fromMillisecondsSinceEpoch(
              row.updatedAt,
              isUtc: true,
            ),
            position: Duration(milliseconds: row.positionMs),
            duration: row.durationMs == null
                ? null
                : Duration(milliseconds: row.durationMs!),
            completed: row.completed,
          ),
      },
      settings: {for (final row in settingRows) row.key: row.value},
    );
  }

  @override
  List<PersistedProvider> get providers =>
      List.unmodifiable(_providerMap.values);

  @override
  List<domain.Favorite> get favorites => List.unmodifiable(_favoriteMap.values);

  @override
  List<domain.HistoryEntry> get history =>
      List.unmodifiable(_historyMap.values);

  @override
  String? setting(String key) => _settingsMap[key];

  @override
  void saveProvider(PersistedProvider provider) =>
      _providerMap[provider.provider.id] = provider;

  @override
  void removeProvider(String providerId) {
    _providerMap.remove(providerId);
    _favoriteMap.removeWhere((key, item) => item.providerId == providerId);
    _historyMap.removeWhere((key, item) => item.providerId == providerId);
  }

  @override
  void saveFavorite(domain.Favorite favorite) =>
      _favoriteMap[_favoriteKey(
            favorite.providerId,
            favorite.itemId,
            favorite.itemType,
          )] =
          favorite;

  @override
  void removeFavorite(domain.Favorite favorite) => _favoriteMap.remove(
    _favoriteKey(favorite.providerId, favorite.itemId, favorite.itemType),
  );

  @override
  void saveHistory(domain.HistoryEntry entry) =>
      _historyMap[_historyKey(entry.providerId, entry.itemId, entry.itemType)] =
          entry;

  @override
  void setSetting(String key, String value) => _settingsMap[key] = value;

  Future<void> commit(AppDatabase database) async {
    await database.delete(database.providerRows).go();
    await database.delete(database.favoriteRows).go();
    await database.delete(database.historyRows).go();
    await database.delete(database.settingRows).go();
    await database.batch((batch) {
      batch.insertAll(database.providerRows, [
        for (final item in _providerMap.values)
          ProviderRowsCompanion.insert(
            id: item.provider.id,
            name: item.provider.name,
            type: item.provider.type.name,
            baseUrl: item.provider.baseUrl.toString(),
            capabilities: Value(
              _encodeCapabilities(item.provider.capabilities),
            ),
            isEnabled: Value(item.provider.isEnabled),
            createdAt: item.createdAt.toUtc().millisecondsSinceEpoch,
            updatedAt: item.updatedAt.toUtc().millisecondsSinceEpoch,
          ),
      ]);
      batch.insertAll(database.favoriteRows, [
        for (final item in _favoriteMap.values)
          FavoriteRowsCompanion.insert(
            id: _favoriteKey(item.providerId, item.itemId, item.itemType),
            providerId: item.providerId,
            itemId: item.itemId,
            itemType: item.itemType,
          ),
      ]);
      batch.insertAll(database.historyRows, [
        for (final item in _historyMap.values)
          HistoryRowsCompanion.insert(
            id: _historyKey(item.providerId, item.itemId, item.itemType),
            providerId: item.providerId,
            itemId: item.itemId,
            itemType: item.itemType,
            updatedAt: item.updatedAt.toUtc().millisecondsSinceEpoch,
            positionMs: Value(item.position.inMilliseconds),
            durationMs: Value(item.duration?.inMilliseconds),
            completed: Value(item.completed),
          ),
      ]);
      batch.insertAll(database.settingRows, [
        for (final entry in _settingsMap.entries)
          SettingRowsCompanion.insert(key: entry.key, value: entry.value),
      ]);
    });
  }
}

String _favoriteKey(String providerId, String itemId, String itemType) =>
    '$providerId|$itemId|$itemType';
String _historyKey(String providerId, String itemId, String itemType) =>
    '$providerId|$itemId|$itemType';
String _encodeCapabilities(Set<domain.ProviderCapability> values) {
  final names = values.map((value) => value.name).toList()..sort();
  return names.join(',');
}

Set<domain.ProviderCapability> _decodeCapabilities(String value) => {
  for (final item in value.split(',').where((item) => item.isNotEmpty))
    domain.ProviderCapability.values.byName(item),
};
