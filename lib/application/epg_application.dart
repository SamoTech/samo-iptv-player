import 'package:flutter_riverpod/flutter_riverpod.dart' as riverpod;

import '../core/failures.dart';
import '../domain/models.dart';
import '../infrastructure/xmltv.dart';

final epgControllerProvider =
    riverpod.NotifierProvider<EpgController, EpgState>(EpgController.new);

enum EpgPhase { idle, loading, ready, error }

final class EpgState {
  const EpgState({
    this.phase = EpgPhase.idle,
    this.entries = const [],
    this.lastError,
  });

  final EpgPhase phase;
  final List<EpgEntry> entries;
  final AppFailure? lastError;

  EpgEntry? currentFor(String channelId, DateTime at) {
    final instant = at.toUtc();
    for (final entry in entries) {
      if (entry.channelId == channelId &&
          !instant.isBefore(entry.startsAt.toUtc()) &&
          instant.isBefore(entry.endsAt.toUtc())) {
        return entry;
      }
    }
    return null;
  }

  EpgEntry? nextFor(String channelId, DateTime at) {
    final instant = at.toUtc();
    final upcoming =
        entries
            .where(
              (entry) =>
                  entry.channelId == channelId &&
                  entry.startsAt.toUtc().isAfter(instant),
            )
            .toList()
          ..sort((a, b) => a.startsAt.toUtc().compareTo(b.startsAt.toUtc()));
    return upcoming.isEmpty ? null : upcoming.first;
  }

  EpgState copyWith({
    EpgPhase? phase,
    List<EpgEntry>? entries,
    AppFailure? lastError,
    bool clearError = false,
  }) => EpgState(
    phase: phase ?? this.phase,
    entries: entries ?? this.entries,
    lastError: clearError ? null : lastError ?? this.lastError,
  );
}

final class EpgApplicationService {
  const EpgApplicationService({required this.adapter});

  final XmltvSourceAdapter adapter;

  Future<List<EpgEntry>> refresh(
    Uri source, {
    required Map<String, String> channelMapping,
  }) => adapter.load(source, channelMapping: channelMapping);
}

typedef EpgEntriesLoader = Future<List<EpgEntry>> Function();

enum EpgSourceKind { xtream, xmltv, m3uTvgUrl, custom }

final class EpgSource {
  const EpgSource({
    required this.kind,
    required this.loader,
    this.channelMapping = const {},
  });

  final EpgSourceKind kind;
  final EpgEntriesLoader loader;
  final Map<String, String> channelMapping;
}

/// Provider-independent EPG cache and query service.
///
/// Provider adapters and source loaders are injected as closures, keeping
/// provider protocol and source transport details outside the application
/// service while preserving deterministic refresh and stale-result guards.
final class EpgService {
  EpgService({required this.source, DateTime Function()? clock})
    : _clock = clock ?? (() => DateTime.now().toUtc()),
      _channelMapping = Map.unmodifiable(source.channelMapping);

  factory EpgService.xtream({
    required EpgEntriesLoader loader,
    Map<String, String> channelMapping = const {},
    DateTime Function()? clock,
  }) => EpgService(
    source: EpgSource(
      kind: EpgSourceKind.xtream,
      loader: loader,
      channelMapping: channelMapping,
    ),
    clock: clock,
  );

  factory EpgService.xmltv({
    required XmltvSourceAdapter adapter,
    required Uri source,
    required Map<String, String> channelMapping,
    DateTime Function()? clock,
  }) => EpgService(
    source: EpgSource(
      kind: EpgSourceKind.xmltv,
      loader: () => adapter.load(source, channelMapping: channelMapping),
      channelMapping: channelMapping,
    ),
    clock: clock,
  );

  factory EpgService.m3uTvgUrl({
    required XmltvSourceAdapter adapter,
    required Uri source,
    required Map<String, String> channelMapping,
    DateTime Function()? clock,
  }) => EpgService(
    source: EpgSource(
      kind: EpgSourceKind.m3uTvgUrl,
      loader: () => adapter.load(source, channelMapping: channelMapping),
      channelMapping: channelMapping,
    ),
    clock: clock,
  );

  final EpgSource source;
  final DateTime Function() _clock;
  final Map<String, String> _channelMapping;
  List<EpgEntry>? _entries;
  var _generation = 0;

  EpgEntry? currentProgramme(String channelId, {DateTime? at}) {
    final instant = (at ?? _clock()).toUtc();
    for (final entry in _entries ?? const <EpgEntry>[]) {
      if (entry.channelId == channelId &&
          !instant.isBefore(entry.startsAt.toUtc()) &&
          instant.isBefore(entry.endsAt.toUtc())) {
        return entry;
      }
    }
    return null;
  }

  EpgEntry? nextProgramme(String channelId, {DateTime? at}) {
    final instant = (at ?? _clock()).toUtc();
    final upcoming =
        (_entries ?? const <EpgEntry>[])
            .where(
              (entry) =>
                  entry.channelId == channelId &&
                  entry.startsAt.toUtc().isAfter(instant),
            )
            .toList()
          ..sort((a, b) => a.startsAt.toUtc().compareTo(b.startsAt.toUtc()));
    return upcoming.isEmpty ? null : upcoming.first;
  }

  Future<List<EpgEntry>> refresh() async {
    final generation = ++_generation;
    final values = await source.loader();
    if (generation != _generation) {
      throw const ProviderProtocolFailure('EPG refresh became stale.');
    }
    _entries = List.unmodifiable(values);
    return _entries!;
  }

  void invalidate() {
    _generation++;
    _entries = null;
  }

  List<EpgEntry> cache() => List.unmodifiable(_entries ?? const <EpgEntry>[]);

  Map<String, String> channelMapping() => Map.unmodifiable(_channelMapping);
}

class EpgController extends riverpod.Notifier<EpgState> {
  EpgApplicationService? _service;

  @override
  EpgState build() => const EpgState();

  Future<void> refresh(
    EpgApplicationService service,
    Uri source, {
    required Map<String, String> channelMapping,
  }) async {
    _service = service;
    state = state.copyWith(phase: EpgPhase.loading, clearError: true);
    try {
      final entries = await _service!.refresh(
        source,
        channelMapping: channelMapping,
      );
      state = state.copyWith(
        phase: EpgPhase.ready,
        entries: entries,
        clearError: true,
      );
    } on AppFailure catch (error) {
      state = state.copyWith(phase: EpgPhase.error, lastError: error);
      rethrow;
    } on XmltvParserException catch (error) {
      final failure = ProviderProtocolFailure(error.message);
      state = state.copyWith(phase: EpgPhase.error, lastError: failure);
      throw failure;
    } catch (error) {
      final failure = ProviderProtocolFailure(error.toString());
      state = state.copyWith(phase: EpgPhase.error, lastError: failure);
      throw failure;
    }
  }
}
