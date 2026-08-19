import 'dart:async';

import '../core/failures.dart';
import '../domain/models.dart';
import 'operation_control.dart';
import 'provider_application.dart';
import 'provider_architecture.dart';

/// The single application-level owner of provider connection lifecycle.
enum ProviderConnectionState {
  disconnected,
  connecting,
  authenticating,
  authenticated,
  loading,
  ready,
  degraded,
  reconnecting,
  authFailed,
  networkError,
  expired,
}

final class ProviderConnectionSnapshot {
  const ProviderConnectionSnapshot({
    required this.providerId,
    required this.state,
    this.health,
    this.session,
    this.diagnostic,
  });

  final String providerId;
  final ProviderConnectionState state;
  final ProviderHealth? health;
  final ProviderSession? session;
  final String? diagnostic;
}

final class ProviderConnectionManager {
  ProviderConnectionManager({required this.service, this.loadProvider});

  final ProviderApplicationService service;
  final Future<void> Function(String providerId)? loadProvider;
  final Map<String, ProviderConnectionSnapshot> _snapshots = {};
  final Map<String, int> _generations = {};
  final Map<String, Future<void>> _operations = {};
  final Map<String, CancellationToken> _cancellations = {};

  ProviderConnectionSnapshot snapshot(String providerId) =>
      _snapshots[providerId] ??
      ProviderConnectionSnapshot(
        providerId: providerId,
        state: ProviderConnectionState.disconnected,
      );

  List<ProviderConnectionSnapshot> get snapshots =>
      List.unmodifiable(_snapshots.values);

  Future<ProviderConnectionSnapshot> connect(
    String providerId, {
    ProviderCredentials? credentials,
  }) => _serialize(providerId, () async {
    final generation = _begin(providerId, ProviderConnectionState.connecting);
    final token = _token(providerId);
    try {
      final effective =
          credentials ?? await service.credentialStore.read(providerId);
      token.throwIfCancelled();
      _set(providerId, ProviderConnectionState.authenticating);
      final session = effective == null
          ? null
          : await service.refreshProviderSession(providerId, effective);
      token.throwIfCancelled();
      _set(providerId, ProviderConnectionState.authenticated, session: session);
      _set(providerId, ProviderConnectionState.loading);
      await (loadProvider?.call(providerId) ?? Future<void>.value());
      token.throwIfCancelled();
      final health = await service.checkProviderHealth(providerId);
      token.throwIfCancelled();
      if (!_isCurrent(providerId, generation)) {
        throw const ProviderProtocolFailure(
          'Provider connection became stale before completion.',
        );
      }
      final nextState = health.isHealthy
          ? ProviderConnectionState.ready
          : ProviderConnectionState.degraded;
      return _set(providerId, nextState, health: health, session: session);
    } on OperationCancelledFailure {
      _set(providerId, ProviderConnectionState.disconnected);
      rethrow;
    } on ProviderAuthenticationFailure catch (error) {
      _set(
        providerId,
        ProviderConnectionState.authFailed,
        diagnostic: error.code,
      );
      rethrow;
    } on TimeoutFailure catch (error) {
      _set(
        providerId,
        ProviderConnectionState.networkError,
        diagnostic: error.code,
      );
      rethrow;
    } on AppFailure catch (error) {
      _set(
        providerId,
        ProviderConnectionState.networkError,
        diagnostic: error.code,
      );
      rethrow;
    } finally {
      _finish(providerId);
    }
  });

  Future<ProviderConnectionSnapshot> authenticate(
    String providerId,
    ProviderCredentials credentials,
  ) => _serialize(providerId, () async {
    final generation = _begin(
      providerId,
      ProviderConnectionState.authenticating,
    );
    final token = _token(providerId);
    try {
      final session = await service.refreshProviderSession(
        providerId,
        credentials,
      );
      token.throwIfCancelled();
      if (!_isCurrent(providerId, generation)) {
        throw const ProviderProtocolFailure(
          'Provider authentication became stale.',
        );
      }
      return _set(
        providerId,
        ProviderConnectionState.authenticated,
        session: session,
      );
    } on ProviderAuthenticationFailure catch (error) {
      _set(
        providerId,
        ProviderConnectionState.authFailed,
        diagnostic: error.code,
      );
      rethrow;
    } finally {
      _finish(providerId);
    }
  });

  Future<ProviderConnectionSnapshot> load(String providerId) =>
      _serialize(providerId, () async {
        final generation = _begin(providerId, ProviderConnectionState.loading);
        final token = _token(providerId);
        try {
          await (loadProvider?.call(providerId) ?? Future<void>.value());
          token.throwIfCancelled();
          if (!_isCurrent(providerId, generation)) {
            throw const ProviderProtocolFailure('Provider load became stale.');
          }
          return _set(providerId, ProviderConnectionState.ready);
        } finally {
          _finish(providerId);
        }
      });

  Future<ProviderConnectionSnapshot> refresh(
    String providerId, {
    ProviderCredentials? credentials,
  }) => connect(providerId, credentials: credentials);

  Future<ProviderConnectionSnapshot> healthCheck(String providerId) =>
      _serialize(providerId, () async {
        final generation = _begin(providerId, ProviderConnectionState.loading);
        final token = _token(providerId);
        try {
          final health = await service.checkProviderHealth(providerId);
          token.throwIfCancelled();
          if (!_isCurrent(providerId, generation)) {
            throw const ProviderProtocolFailure(
              'Provider health became stale.',
            );
          }
          return _set(
            providerId,
            health.isHealthy
                ? ProviderConnectionState.ready
                : ProviderConnectionState.degraded,
            health: health,
          );
        } finally {
          _finish(providerId);
        }
      });

  Future<ProviderConnectionSnapshot> reconnect(
    String providerId, {
    ProviderCredentials? credentials,
  }) {
    _cancel(providerId);
    _set(providerId, ProviderConnectionState.reconnecting);
    return connect(providerId, credentials: credentials);
  }

  Future<void> disconnect(String providerId) async {
    _cancel(providerId);
    await _serialize(providerId, () async {
      try {
        await service.disconnectProvider(providerId);
      } finally {
        _set(providerId, ProviderConnectionState.disconnected);
        _finish(providerId);
      }
    });
  }

  Future<void> activate(String providerId) async {
    await service.activateProvider(providerId);
    _set(providerId, snapshot(providerId).state);
  }

  Future<void> deactivate(String providerId) async {
    _cancel(providerId);
    await service.deactivateProvider(providerId);
    _set(providerId, ProviderConnectionState.disconnected);
  }

  Future<ProviderSession?> replace({
    required String providerId,
    required ProviderConfiguration configuration,
    required ProviderFactory factory,
    ProviderCredentials? credentials,
  }) async {
    _cancel(providerId);
    final session = await service.updateProvider(
      providerId: providerId,
      configuration: configuration,
      factory: factory,
      credentials: credentials,
    );
    _set(
      configuration.identity.value,
      ProviderConnectionState.authenticated,
      session: session,
    );
    return session;
  }

  Future<void> remove(String providerId) async {
    _cancel(providerId);
    await service.removeProvider(providerId);
    _snapshots.remove(providerId);
    _generations[providerId] = (_generations[providerId] ?? 0) + 1;
  }

  int _begin(String providerId, ProviderConnectionState state) {
    final generation = (_generations[providerId] ?? 0) + 1;
    _generations[providerId] = generation;
    _cancellations[providerId]?.cancel();
    _cancellations[providerId] = CancellationToken();
    _set(providerId, state);
    return generation;
  }

  CancellationToken _token(String providerId) =>
      _cancellations[providerId] ??= CancellationToken();

  void _cancel(String providerId) => _cancellations[providerId]?.cancel();

  bool _isCurrent(String providerId, int generation) =>
      _generations[providerId] == generation;

  ProviderConnectionSnapshot _set(
    String providerId,
    ProviderConnectionState state, {
    ProviderHealth? health,
    ProviderSession? session,
    String? diagnostic,
  }) {
    final next = ProviderConnectionSnapshot(
      providerId: providerId,
      state: state,
      health: health ?? snapshot(providerId).health,
      session: session ?? snapshot(providerId).session,
      diagnostic: diagnostic,
    );
    _snapshots[providerId] = next;
    return next;
  }

  Future<T> _serialize<T>(
    String providerId,
    Future<T> Function() action,
  ) async {
    final previous = (_operations[providerId] ?? Future<void>.value())
        .catchError((_) {});
    final completer = Completer<void>();
    final queued = previous.then((_) => completer.future);
    _operations[providerId] = queued;
    try {
      await previous;
      return await action();
    } finally {
      if (!completer.isCompleted) completer.complete();
      if (identical(_operations[providerId], queued)) {
        _operations.remove(providerId);
      }
    }
  }

  void _finish(String providerId) {
    _cancellations.remove(providerId);
  }
}
