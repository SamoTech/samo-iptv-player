import 'package:flutter_test/flutter_test.dart';
import 'package:samo_iptv_player/application/application.dart';
import 'package:samo_iptv_player/core/failures.dart';
import 'package:samo_iptv_player/domain/domain.dart';

void main() {
  final provider = Provider.create(
    id: 'provider-1',
    name: 'Provider One',
    type: ProviderType.m3u,
    baseUrl: 'https://provider.example.test',
  );

  test('requires migration and commits provider, library, history, and settings transactionally', () async {
    final store = InMemoryPersistenceStore();
    expect(
      () => store.transaction((_) async => null),
      throwsA(isA<StorageFailure>()),
    );
    await store.migrate();
    final now = DateTime.utc(2026, 1, 1);

    await store.transaction((transaction) async {
      transaction.saveProvider(
        PersistedProvider(provider: provider, createdAt: now, updatedAt: now),
      );
      transaction.saveFavorite(
        const Favorite(
          providerId: 'provider-1',
          itemId: 'channel-1',
          itemType: 'channel',
        ),
      );
      transaction.saveHistory(
        HistoryEntry(
          providerId: 'provider-1',
          itemId: 'channel-1',
          itemType: 'channel',
          updatedAt: now,
          position: const Duration(minutes: 2),
        ),
      );
      transaction.setSetting('theme', 'dark');
      expect(transaction.providers.single.provider.id, 'provider-1');
      expect(transaction.favorites.single.itemId, 'channel-1');
      expect(transaction.history.single.position, const Duration(minutes: 2));
      expect(transaction.setting('theme'), 'dark');
    });

    expect(
      (await store.transaction((transaction) async => transaction.providers))
          .single
          .provider
          .name,
      'Provider One',
    );
  });

  test('rolls back a failed transaction', () async {
    final store = InMemoryPersistenceStore()..migrate();
    await store.migrate();
    try {
      await store.transaction((transaction) async {
        transaction.saveProvider(
          PersistedProvider(
            provider: provider,
            createdAt: DateTime.now().toUtc(),
            updatedAt: DateTime.now().toUtc(),
          ),
        );
        throw StateError('synthetic rollback');
      });
    } on StorageFailure catch (error) {
      expect(error.code, 'storage');
    }
    expect(
      await store.transaction((transaction) async => transaction.providers),
      isEmpty,
    );
  });

  test(
    'keeps credentials and sessions in volatile stores with explicit cleanup',
    () async {
      final credentials = const ProviderCredentials(
        username: 'user',
        password: 'secret',
      );
      final credentialStore = InMemoryCredentialStore();
      final sessionStore = VolatileSessionStore();
      await credentialStore.write('provider-1', credentials);
      await sessionStore.write(
        const ProviderSession(
          providerId: 'provider-1',
          sessionId: 'redacted-session',
        ),
      );

      expect(
        (await credentialStore.read('provider-1'))!.toString(),
        isNot(contains('secret')),
      );
      expect(
        (await sessionStore.read('provider-1'))!.toString(),
        isNot(contains('redacted-session')),
      );
      await credentialStore.delete('provider-1');
      await sessionStore.clear();
      expect(await credentialStore.read('provider-1'), isNull);
      expect(await sessionStore.read('provider-1'), isNull);
    },
  );
}
