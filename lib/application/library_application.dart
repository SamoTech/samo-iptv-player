import 'package:flutter_riverpod/flutter_riverpod.dart' as riverpod;

import '../core/failures.dart';
import '../domain/models.dart' hide PlaybackState;
import 'playback_contract.dart';
import 'runtime_dependencies.dart';
import 'storage_contract.dart';

final libraryApplicationServiceProvider =
    riverpod.Provider<LibraryApplicationService>((ref) {
      return LibraryApplicationService(
        persistence: ref.read(persistenceStoreProvider),
      );
    });

final favoritesControllerProvider =
    riverpod.NotifierProvider<FavoritesController, FavoritesState>(
      FavoritesController.new,
    );

final historyControllerProvider =
    riverpod.NotifierProvider<HistoryController, HistoryState>(
      HistoryController.new,
    );

final class LibraryApplicationService implements PlaybackHistorySink {
  LibraryApplicationService({required this.persistence});

  final PersistenceStore persistence;
  bool _ready = false;

  Future<List<Favorite>> favoritesFor(String providerId) async {
    await _ensureReady();
    return persistence.transaction(
      (tx) async => tx.favorites
          .where((favorite) => favorite.providerId == providerId)
          .toList(growable: false),
    );
  }

  Future<bool> isFavorite(Favorite favorite) async {
    await _ensureReady();
    return persistence.transaction(
      (tx) async =>
          tx.favorites.any((candidate) => _sameFavorite(candidate, favorite)),
    );
  }

  Future<bool> toggleFavorite(Favorite favorite) async {
    await _ensureReady();
    return persistence.transaction((tx) async {
      final exists = tx.favorites.any(
        (candidate) => _sameFavorite(candidate, favorite),
      );
      if (exists) {
        tx.removeFavorite(favorite);
        return false;
      }
      tx.saveFavorite(favorite);
      return true;
    });
  }

  Future<List<HistoryEntry>> historyFor(String providerId) async {
    await _ensureReady();
    final entries = await persistence.transaction(
      (tx) async => tx.history
          .where((entry) => entry.providerId == providerId)
          .toList(growable: false),
    );
    entries.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return entries;
  }

  Future<HistoryEntry?> findHistory({
    required String providerId,
    required String itemId,
    required String itemType,
  }) async {
    final entries = await historyFor(providerId);
    for (final entry in entries) {
      if (entry.itemId == itemId && entry.itemType == itemType) return entry;
    }
    return null;
  }

  @override
  Future<void> record(PlaybackState playback) async {
    final media = playback.media;
    if (media == null || media.itemType == 'unknown') return;
    await recordHistory(
      providerId: media.providerId,
      itemId: media.contentId,
      itemType: media.itemType,
      position: playback.position,
      duration: playback.duration,
      completed:
          playback.duration != null && playback.position >= playback.duration!,
    );
  }

  Future<void> recordHistory({
    required String providerId,
    required String itemId,
    required String itemType,
    required Duration position,
    Duration? duration,
    bool completed = false,
  }) async {
    if (position.isNegative) {
      throw const StorageFailure('History position cannot be negative.');
    }
    if (duration != null && duration.isNegative) {
      throw const StorageFailure('History duration cannot be negative.');
    }
    await _ensureReady();
    await persistence.transaction((tx) async {
      tx.saveHistory(
        HistoryEntry(
          providerId: providerId,
          itemId: itemId,
          itemType: itemType,
          updatedAt: DateTime.now().toUtc(),
          position: position,
          duration: duration,
          completed: completed,
        ),
      );
    });
  }

  Future<void> clearHistory(String providerId) async {
    await _ensureReady();
    final entries = await historyFor(providerId);
    await persistence.transaction((tx) async {
      for (final entry in entries) {
        tx.saveHistory(
          HistoryEntry(
            providerId: entry.providerId,
            itemId: entry.itemId,
            itemType: entry.itemType,
            updatedAt: entry.updatedAt,
            position: Duration.zero,
            duration: entry.duration,
            completed: true,
          ),
        );
      }
    });
  }

  bool canResume(HistoryEntry entry) {
    if (entry.itemType == 'live') return false;
    if (entry.completed) return false;
    if (entry.duration == null || entry.duration == Duration.zero) return false;
    return entry.position > Duration.zero && entry.position < entry.duration!;
  }

  bool _sameFavorite(Favorite left, Favorite right) =>
      left.providerId == right.providerId &&
      left.itemId == right.itemId &&
      left.itemType == right.itemType;

  Future<void> _ensureReady() async {
    if (_ready) return;
    await persistence.migrate();
    _ready = true;
  }
}

final class FavoritesState {
  const FavoritesState({
    this.loading = false,
    this.items = const [],
    this.error,
  });
  final bool loading;
  final List<Favorite> items;
  final AppFailure? error;
  FavoritesState copyWith({
    bool? loading,
    List<Favorite>? items,
    AppFailure? error,
    bool clearError = false,
  }) => FavoritesState(
    loading: loading ?? this.loading,
    items: items ?? this.items,
    error: clearError ? null : error ?? this.error,
  );
}

class FavoritesController extends riverpod.Notifier<FavoritesState> {
  late LibraryApplicationService _service;
  @override
  FavoritesState build() {
    _service = ref.read(libraryApplicationServiceProvider);
    return const FavoritesState();
  }

  Future<void> load(String providerId) async => _run(() async {
    state = state.copyWith(items: await _service.favoritesFor(providerId));
  });

  Future<void> toggle(Favorite favorite) async => _run(() async {
    await _service.toggleFavorite(favorite);
    state = state.copyWith(
      items: await _service.favoritesFor(favorite.providerId),
    );
  });

  Future<void> _run(Future<void> Function() action) async {
    state = state.copyWith(loading: true, clearError: true);
    try {
      await action();
      state = state.copyWith(loading: false);
    } on AppFailure catch (error) {
      state = state.copyWith(loading: false, error: error);
      rethrow;
    }
  }
}

final class HistoryState {
  const HistoryState({this.loading = false, this.items = const [], this.error});
  final bool loading;
  final List<HistoryEntry> items;
  final AppFailure? error;
  HistoryState copyWith({
    bool? loading,
    List<HistoryEntry>? items,
    AppFailure? error,
    bool clearError = false,
  }) => HistoryState(
    loading: loading ?? this.loading,
    items: items ?? this.items,
    error: clearError ? null : error ?? this.error,
  );
}

class HistoryController extends riverpod.Notifier<HistoryState> {
  late LibraryApplicationService _service;
  @override
  HistoryState build() {
    _service = ref.read(libraryApplicationServiceProvider);
    return const HistoryState();
  }

  Future<void> load(String providerId) async {
    state = state.copyWith(loading: true, clearError: true);
    try {
      state = state.copyWith(
        loading: false,
        items: await _service.historyFor(providerId),
      );
    } on AppFailure catch (error) {
      state = state.copyWith(loading: false, error: error);
      rethrow;
    }
  }
}
