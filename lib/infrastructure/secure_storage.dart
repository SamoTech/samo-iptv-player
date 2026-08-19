import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../application/storage_contract.dart';
import '../core/failures.dart';
import '../domain/models.dart';

abstract interface class SecureKeyValueStore {
  Future<void> write({required String key, required String value});
  Future<String?> read({required String key});
  Future<void> delete({required String key});
  Future<void> deleteAll();
}

final class FlutterSecureKeyValueStore implements SecureKeyValueStore {
  FlutterSecureKeyValueStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  @override
  Future<void> write({required String key, required String value}) =>
      _storage.write(key: key, value: value);

  @override
  Future<String?> read({required String key}) => _storage.read(key: key);

  @override
  Future<void> delete({required String key}) => _storage.delete(key: key);

  @override
  Future<void> deleteAll() => _storage.deleteAll();
}

final class SecureCredentialStore implements CredentialStore {
  SecureCredentialStore({required this.store});

  final SecureKeyValueStore store;

  @override
  Future<void> write(String providerId, ProviderCredentials credentials) async {
    try {
      await _writeOptional(_key(providerId, 'username'), credentials.username);
      await _writeOptional(_key(providerId, 'password'), credentials.password);
      await _writeOptional(_key(providerId, 'mac'), credentials.macAddress);
    } catch (error) {
      throw StorageFailure('Secure credential write failed: $error');
    }
  }

  @override
  Future<ProviderCredentials?> read(String providerId) async {
    try {
      final username = await store.read(key: _key(providerId, 'username'));
      final password = await store.read(key: _key(providerId, 'password'));
      final mac = await store.read(key: _key(providerId, 'mac'));
      if (username == null && password == null && mac == null) return null;
      return ProviderCredentials(
        username: username,
        password: password,
        macAddress: mac,
      );
    } catch (error) {
      throw StorageFailure('Secure credential read failed: $error');
    }
  }

  @override
  Future<void> delete(String providerId) async {
    try {
      await Future.wait([
        store.delete(key: _key(providerId, 'username')),
        store.delete(key: _key(providerId, 'password')),
        store.delete(key: _key(providerId, 'mac')),
      ]);
    } catch (error) {
      throw StorageFailure('Secure credential delete failed: $error');
    }
  }

  Future<void> _writeOptional(String key, String? value) async {
    if (value == null || value.isEmpty) {
      await store.delete(key: key);
    } else {
      await store.write(key: key, value: value);
    }
  }
}

final class SecureSessionStore implements SessionStore {
  SecureSessionStore({required this.store});

  final SecureKeyValueStore store;

  @override
  Future<void> write(ProviderSession session) async {
    try {
      await store.write(
        key: _key(session.providerId, 'session'),
        value: jsonEncode({
          'sessionId': session.sessionId,
          'expiresAt': session.expiresAt?.toUtc().toIso8601String(),
        }),
      );
    } catch (error) {
      throw StorageFailure('Secure session write failed: $error');
    }
  }

  @override
  Future<ProviderSession?> read(String providerId) async {
    try {
      final raw = await store.read(key: _key(providerId, 'session'));
      if (raw == null) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        throw const StorageFailure('Stored session is malformed.');
      }
      return ProviderSession(
        providerId: providerId,
        sessionId: decoded['sessionId']?.toString() ?? '',
        expiresAt: DateTime.tryParse(decoded['expiresAt']?.toString() ?? '')
            ?.toUtc(),
      );
    } catch (error) {
      if (error is AppFailure) rethrow;
      throw StorageFailure('Secure session read failed: $error');
    }
  }

  @override
  Future<void> delete(String providerId) =>
      store.delete(key: _key(providerId, 'session'));

  @override
  Future<void> clear() => store.deleteAll();
}

final class InMemorySecureKeyValueStore implements SecureKeyValueStore {
  final Map<String, String> values = {};

  @override
  Future<void> write({required String key, required String value}) async =>
      values[key] = value;

  @override
  Future<String?> read({required String key}) async => values[key];

  @override
  Future<void> delete({required String key}) async => values.remove(key);

  @override
  Future<void> deleteAll() async => values.clear();
}

String _key(String providerId, String field) =>
    'samo_iptv/provider/$providerId/$field';
