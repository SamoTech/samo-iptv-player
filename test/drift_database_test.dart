import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:samo_iptv_player/application/storage_contract.dart';
import 'package:samo_iptv_player/core/failures.dart';
import 'package:samo_iptv_player/domain/domain.dart';
import 'package:samo_iptv_player/infrastructure/drift_database.dart';

void main() {
  late AppDatabase database;
  late DriftPersistenceStore store;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    store = DriftPersistenceStore(database);
    await store.migrate();
  });

  tearDown(() async {
    await database.close();
  });

  test(
    'persists providers, libraries, history, and settings transactionally',
    () async {
      final now = DateTime.utc(2026, 1, 1);
      final provider = Provider.create(
        id: 'drift',
        name: 'Drift Test',
        type: ProviderType.xtream,
        baseUrl: 'https://drift.example.test',
        capabilities: {ProviderCapability.liveTv, ProviderCapability.epg},
      );
      final favorite = const Favorite(
        providerId: 'drift',
        itemId: 'channel-1',
        itemType: 'channel',
      );
      final history = HistoryEntry(
        providerId: 'drift',
        itemId: 'movie-1',
        itemType: 'movie',
        updatedAt: now,
        position: const Duration(minutes: 2),
        duration: const Duration(minutes: 100),
      );

      await store.transaction((tx) async {
        tx.saveProvider(
          PersistedProvider(provider: provider, createdAt: now, updatedAt: now),
        );
        tx.saveFavorite(favorite);
        tx.saveHistory(history);
        tx.setSetting('theme', 'dark');
      });

      await store.transaction((tx) async {
        expect(tx.providers.single.provider.id, 'drift');
        expect(
          tx.providers.single.provider.capabilities,
          contains(ProviderCapability.epg),
        );
        expect(tx.favorites.single.providerId, favorite.providerId);
        expect(tx.favorites.single.itemId, favorite.itemId);
        expect(tx.favorites.single.itemType, favorite.itemType);
        expect(tx.history.single.position, const Duration(minutes: 2));
        expect(tx.setting('theme'), 'dark');
      });
    },
  );

  test(
    'does not persist credentials and rolls back failed transactions',
    () async {
      final now = DateTime.utc(2026, 1, 1);
      final provider = Provider.create(
        id: 'safe',
        name: 'Safe',
        type: ProviderType.m3u,
        baseUrl: 'https://safe.example.test',
      );
      final favorite = const Favorite(
        providerId: 'safe',
        itemId: 'channel-1',
        itemType: 'channel',
      );
      await expectLater(
        store.transaction((tx) async {
          tx.saveProvider(
            PersistedProvider(
              provider: provider,
              createdAt: now,
              updatedAt: now,
            ),
          );
          tx.saveFavorite(favorite);
          throw StateError('synthetic rollback');
        }),
        throwsA(isA<StorageFailure>()),
      );
      await store.transaction((tx) async {
        expect(tx.providers, isEmpty);
        expect(tx.favorites, isEmpty);
        expect(tx.setting('password'), isNull);
      });
    },
  );
}
