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
