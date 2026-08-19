import 'package:flutter_test/flutter_test.dart';
import 'package:samo_iptv_player/core/failures.dart';
import 'package:samo_iptv_player/domain/domain.dart';
import 'package:samo_iptv_player/infrastructure/secure_storage.dart';

void main() {
  late InMemorySecureKeyValueStore keyValue;
  late SecureCredentialStore credentials;
  late SecureSessionStore sessions;

  setUp(() {
    keyValue = InMemorySecureKeyValueStore();
    credentials = SecureCredentialStore(store: keyValue);
    sessions = SecureSessionStore(store: keyValue);
  });

  test('stores and retrieves provider-scoped credentials without exposing values in keys', () async {
    const input = ProviderCredentials(
      username: 'alice',
      password: 'secret',
      macAddress: '00:11:22:33:44:55',
    );
    await credentials.write('provider-1', input);
    final output = await credentials.read('provider-1');
    expect(output!.username, 'alice');
    expect(output.password, 'secret');
    expect(output.macAddress, '00:11:22:33:44:55');
    expect(keyValue.values.keys, everyElement(isNot(contains('secret'))));
    await credentials.delete('provider-1');
    expect(await credentials.read('provider-1'), isNull);
  });

  test(
    'stores sessions, deletes one provider, and clears all sessions',
    () async {
      final expiry = DateTime.utc(2026, 1, 1);
      await sessions.write(
        ProviderSession(
          providerId: 'provider-1',
          sessionId: 'token-1',
          expiresAt: expiry,
        ),
      );
      expect((await sessions.read('provider-1'))!.expiresAt, expiry);
      await sessions.delete('provider-1');
      expect(await sessions.read('provider-1'), isNull);
      await sessions.write(
        const ProviderSession(providerId: 'provider-2', sessionId: 'token-2'),
      );
      await sessions.clear();
      expect(await sessions.read('provider-2'), isNull);
    },
  );

  test('rejects malformed stored sessions', () async {
    await keyValue.write(
      key: 'samo_iptv/provider/provider-1/session',
      value: 'not-json',
    );
    expect(() => sessions.read('provider-1'), throwsA(isA<StorageFailure>()));
  });
}
