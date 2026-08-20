import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:samo_iptv_player/application/application.dart';
import 'package:samo_iptv_player/core/failures.dart';
import 'package:samo_iptv_player/domain/domain.dart' as domain;
import 'package:samo_iptv_player/infrastructure/playback_session_base.dart';

final class _FakeSurface implements PlaybackSurface {
  @override
  Object get nativeView => this;
}

final class _FakeEngine
    implements PlaybackEngine, PlaybackRuntimeSource, PlaybackTrackEngine {
  final events = StreamController<PlaybackRuntimeEvent>.broadcast();
  final opened = <domain.ResolvedPlayback>[];
  final openStarted = Completer<void>();
  final selectedAudio = <PlaybackTrack>[];
  var disposed = false;
  var playing = false;
  Completer<void>? blockedOpen;

  @override
  Stream<PlaybackRuntimeEvent> get runtimeEvents => events.stream;

  @override
  Future<void> open(domain.ResolvedPlayback media) async {
    opened.add(media);
    if (!openStarted.isCompleted) openStarted.complete();
    final block = blockedOpen;
    if (block != null) {
      blockedOpen = null;
      await block.future;
    }
    events.add(
      PlaybackRuntimeEvent(
        kind: PlaybackRuntimeEventKind.openCompleted,
        stage: StreamHealthState.connected,
      ),
    );
  }

  @override
  Future<void> play() async {
    playing = true;
    events.add(
      PlaybackRuntimeEvent(
        kind: PlaybackRuntimeEventKind.playingChanged,
        stage: StreamHealthState.connected,
      ),
    );
  }

  @override
  Future<void> pause() async => playing = false;

  @override
  Future<void> stop() async => playing = false;

  @override
  Future<void> seek(Duration position) async {}

  @override
  Future<void> setVolume(double volume) async {}

  @override
  Future<void> setFullscreen(bool fullscreen) async {}

  @override
  Future<void> setSubtitle(domain.Subtitle? subtitle) async {}

  @override
  Future<void> recover() async {}

  @override
  Future<void> onLifecycle(PlaybackLifecycle lifecycle) async {}

  @override
  Future<void> dispose() async {
    disposed = true;
    await events.close();
  }

  @override
  Future<void> selectAudioTrack(PlaybackTrack track) async =>
      selectedAudio.add(track);

  @override
  Future<void> selectSubtitleTrack(PlaybackTrack track) async {}

  @override
  Future<void> selectVideoTrack(PlaybackTrack track) async {}
}

domain.ResolvedPlayback _media(String id, {String itemType = 'movie'}) =>
    domain.ResolvedPlayback(
      providerId: 'provider-1',
      contentId: id,
      stream: domain.Stream.create(
        id: 'stream-$id',
        url: 'https://media.example.test/$id.m3u8',
      ),
      itemType: itemType,
    );

void main() {
  test(
    'owns one lifecycle and waits for decoded-frame evidence before playing',
    () async {
      final engine = _FakeEngine();
      final states = <PlaybackState>[];
      final session = PlaybackSession(
        engine: engine,
        surface: _FakeSurface(),
        runtimeSource: engine,
        media: _media('movie-1'),
        onState: states.add,
      );

      await session.openAndPlay();
      expect(session.state.status, PlaybackStatus.loading);
      expect(session.state.contentId, 'movie-1');
      expect(session.state.mediaProtocol, isNull);

      engine.events.add(
        PlaybackRuntimeEvent(
          kind: PlaybackRuntimeEventKind.decodedFrame,
          stage: StreamHealthState.playing,
          width: 320,
          height: 180,
          frameBytes: 120,
          frameSequence: 1,
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(session.state.status, PlaybackStatus.playing);
      expect(session.state.decodedFrameCount, 1);
      expect(states, isNotEmpty);

      await session.dispose();
      expect(session.state.status, PlaybackStatus.disposed);
      expect(engine.disposed, isTrue);
      await expectLater(session.play(), throwsA(isA<PlaybackFailure>()));
    },
  );

  test('tracks buffering and bounded recovery categories separately', () async {
    expect(
      const PlaybackRecoveryPolicy().canRetry(
        PlaybackRecoveryCategory.network,
        0,
      ),
      isTrue,
    );
    expect(
      const PlaybackRecoveryPolicy().canRetry(
        PlaybackRecoveryCategory.segment,
        3,
      ),
      isFalse,
    );
    expect(
      const PlaybackRecoveryPolicy().canRetry(
        PlaybackRecoveryCategory.codec,
        0,
      ),
      isFalse,
    );

    final engine = _FakeEngine();
    final session = PlaybackSession(
      engine: engine,
      surface: _FakeSurface(),
      runtimeSource: engine,
      media: _media('movie-2'),
    );
    await session.openAndPlay();
    await expectLater(
      session.recover(reason: PlaybackRecoveryCategory.codec),
      throwsA(isA<PlaybackFailure>()),
    );
    engine.events.add(
      PlaybackRuntimeEvent(
        kind: PlaybackRuntimeEventKind.bufferingStarted,
        stage: StreamHealthState.buffering,
        bufferDuration: const Duration(seconds: 2),
        recoveryCategory: PlaybackRecoveryCategory.network,
      ),
    );
    await Future<void>.delayed(Duration.zero);
    expect(session.state.status, PlaybackStatus.buffering);
    expect(session.state.buffer?.rebufferCount, 1);
    expect(session.state.buffer?.networkStall, isTrue);

    engine.events.add(
      PlaybackRuntimeEvent(
        kind: PlaybackRuntimeEventKind.bufferingEnded,
        stage: StreamHealthState.connected,
        bufferDuration: const Duration(seconds: 3),
      ),
    );
    await Future<void>.delayed(Duration.zero);
    expect(session.state.buffer?.buffering, isFalse);
    await session.dispose();
  });

  test('switchStream cancels stale generation and leaves the final stream authoritative', () async {
    final gate = Completer<void>();
    final engine = _FakeEngine()..blockedOpen = gate;
    final session = PlaybackSession(
      engine: engine,
      surface: _FakeSurface(),
      runtimeSource: engine,
      media: _media('initial'),
    );

    final first = session.switchStream(_media('first'));
    await engine.openStarted.future;
    final second = session.switchStream(_media('second'));
    gate.complete();
    await first;
    await second;

    expect(engine.opened.map((media) => media.contentId), contains('second'));
    expect(session.generation, 2);
    await session.dispose();
  });

  test('mute and unmute restore the prior volume', () async {
    final engine = _FakeEngine();
    final session = PlaybackSession(
      engine: engine,
      surface: _FakeSurface(),
      runtimeSource: engine,
      media: _media('audio-1'),
    );
    await session.openAndPlay();
    await session.setVolume(.7);
    await session.setMute(true);
    expect(session.state.muted, isTrue);
    expect(session.state.volume, 0);
    await session.setMute(false);
    expect(session.state.muted, isFalse);
    expect(session.state.volume, .7);
    await session.dispose();
  });

  test('track selection is exposed only for backend-reported tracks', () async {
    final engine = _FakeEngine();
    final session = PlaybackSession(
      engine: engine,
      surface: _FakeSurface(),
      runtimeSource: engine,
      media: _media('movie-3'),
    );
    await session.openAndPlay();
    final track = const PlaybackTrack(
      id: 'audio-en',
      kind: PlaybackTrackKind.audio,
      language: 'en',
    );
    engine.events.add(
      PlaybackRuntimeEvent(
        kind: PlaybackRuntimeEventKind.openCompleted,
        stage: StreamHealthState.connected,
        tracks: PlaybackTrackSet(audio: [track]),
      ),
    );
    await Future<void>.delayed(Duration.zero);
    await session.selectAudioTrack(track);
    expect(engine.selectedAudio, [track]);
    await session.dispose();
  });

  test(
    'ten rapid channel changes leave the final channel authoritative',
    () async {
      final engine = _FakeEngine();
      final session = PlaybackSession(
        engine: engine,
        surface: _FakeSurface(),
        runtimeSource: engine,
        media: _media('channel-0', itemType: 'live'),
      );

      final changes = <Future<void>>[];
      for (var index = 1; index <= 10; index++) {
        changes.add(
          session.switchStream(_media('channel-$index', itemType: 'live')),
        );
      }
      await Future.wait(changes);

      expect(session.media.contentId, 'channel-10');
      expect(session.state.contentId, 'channel-10');
      expect(engine.opened.last.contentId, 'channel-10');
      await session.dispose();
    },
  );

  test('live playback never writes a resume history record', () async {
    final engine = _FakeEngine();
    final records = <PlaybackState>[];
    final session = PlaybackSession(
      engine: engine,
      surface: _FakeSurface(),
      runtimeSource: engine,
      media: _media('live-1', itemType: 'live'),
      historySink: _HistorySink(records),
    );
    await session.openAndPlay();
    await session.pause();
    await session.stop();
    expect(records, isEmpty);
    await session.dispose();
  });
}

final class _HistorySink implements PlaybackHistorySink {
  _HistorySink(this.records);

  final List<PlaybackState> records;

  @override
  Future<void> record(PlaybackState state) async => records.add(state);
}
