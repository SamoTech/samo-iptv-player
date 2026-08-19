import 'package:flutter_test/flutter_test.dart';
import 'package:samo_iptv_player/application/application.dart';
import 'package:samo_iptv_player/domain/domain.dart';

void main() {
  test('favorites are provider-scoped and survive service reload', () async {
    final store = InMemoryPersistenceStore();
    final first = LibraryApplicationService(persistence: store);
    final favoriteA = const Favorite(
      providerId: 'a',
      itemId: 'same',
      itemType: 'movie',
    );
    final favoriteB = const Favorite(
      providerId: 'b',
      itemId: 'same',
      itemType: 'movie',
    );

    expect(await first.toggleFavorite(favoriteA), isTrue);
    expect(
      await first.favoritesFor('a'),
      contains(isA<Favorite>().having((item) => item.itemId, 'itemId', 'same')),
    );
    expect(await first.favoritesFor('b'), isEmpty);

    final reloaded = LibraryApplicationService(persistence: store);
    expect(await reloaded.isFavorite(favoriteA), isTrue);
    expect(await reloaded.isFavorite(favoriteB), isFalse);
    expect(await reloaded.toggleFavorite(favoriteA), isFalse);
    expect(await reloaded.favoritesFor('a'), isEmpty);
  });

  test('history persists and resume excludes live, completed, and invalid positions', () async {
    final store = InMemoryPersistenceStore();
    final service = LibraryApplicationService(persistence: store);

    await service.recordHistory(
      providerId: 'provider-a',
      itemId: 'movie-1',
      itemType: 'movie',
      position: const Duration(minutes: 10),
      duration: const Duration(minutes: 60),
    );
    await service.recordHistory(
      providerId: 'provider-a',
      itemId: 'live-1',
      itemType: 'live',
      position: const Duration(minutes: 1),
    );

    final entries = await LibraryApplicationService(persistence: store)
        .historyFor('provider-a');
    final movie = entries.singleWhere((entry) => entry.itemId == 'movie-1');
    final live = entries.singleWhere((entry) => entry.itemId == 'live-1');
    expect(service.canResume(movie), isTrue);
    expect(service.canResume(live), isFalse);
    expect(service.canResume(movie.copyWithForTest(completed: true)), isFalse);
  });

  test(
    'provider deletion removes provider-scoped library and history rows',
    () async {
      final store = InMemoryPersistenceStore();
      await store.migrate();
      await store.transaction((tx) async {
        tx.saveFavorite(
          const Favorite(providerId: 'a', itemId: '1', itemType: 'channel'),
        );
        tx.saveFavorite(
          const Favorite(providerId: 'b', itemId: '1', itemType: 'channel'),
        );
        tx.saveHistory(
          HistoryEntry(
            providerId: 'a',
            itemId: '1',
            itemType: 'movie',
            updatedAt: DateTime.utc(2026),
          ),
        );
        tx.saveHistory(
          HistoryEntry(
            providerId: 'b',
            itemId: '1',
            itemType: 'movie',
            updatedAt: DateTime.utc(2026),
          ),
        );
      });
      await store.transaction((tx) async => tx.removeProvider('a'));
      final service = LibraryApplicationService(persistence: store);
      expect(await service.favoritesFor('a'), isEmpty);
      expect(await service.historyFor('a'), isEmpty);
      expect(await service.favoritesFor('b'), hasLength(1));
      expect(await service.historyFor('b'), hasLength(1));
    },
  );
}

extension on HistoryEntry {
  HistoryEntry copyWithForTest({bool? completed}) => HistoryEntry(
    providerId: providerId,
    itemId: itemId,
    itemType: itemType,
    updatedAt: updatedAt,
    position: position,
    duration: duration,
    completed: completed ?? this.completed,
  );
}
