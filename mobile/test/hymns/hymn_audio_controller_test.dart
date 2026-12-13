import 'package:al7an_app/features/hymns/audio/hymn_audio_controller.dart';
import 'package:al7an_app/features/hymns/audio/hymn_playback_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_hymn_remote.dart';
import '../support/fake_playback_engine.dart';

void main() {
  late FakePlaybackEngine engine;
  late FakeAudioResolver resolver;
  late HymnAudioController controller;

  setUp(() {
    engine = FakePlaybackEngine();
    resolver = FakeAudioResolver();
    controller = HymnAudioController(engine: engine, resolver: resolver);
  });

  tearDown(() async {
    controller.dispose();
    await Future<void>.delayed(Duration.zero);
  });

  test('loading a hymn without audio reports it as unavailable', () async {
    await controller.loadHymn(hymn('hymn-1'));

    expect(controller.audioUnavailable, isTrue);
    expect(controller.isPrepared, isFalse);
    expect(engine.loadedUri, isNull);
  });

  test('loading resolves the source and prepares the player', () async {
    final value = hymn('hymn-1', title: 'لحن القداس', audioPath: 'seed/1.wav');

    await controller.loadHymn(value);

    expect(controller.isPrepared, isTrue);
    expect(controller.isLoading, isFalse);
    expect(controller.hasError, isFalse);
    expect(controller.duration, const Duration(minutes: 3));
    expect(engine.loadedUri, resolver.uri);
    expect(engine.speed, 1);
    expect(engine.nowPlayingId, 'hymn-1');
    expect(engine.nowPlayingTitle, 'لحن القداس');
  });

  test('a resolution failure surfaces an error and allows a retry', () async {
    resolver.error = const AudioResultFailure();

    await controller.loadHymn(hymn('hymn-1', audioPath: 'seed/1.wav'));

    expect(controller.hasError, isTrue);
    expect(controller.isPrepared, isFalse);

    resolver.error = null;
    await controller.loadHymn(
      hymn('hymn-1', audioPath: 'seed/1.wav'),
      autoplay: true,
    );

    expect(controller.hasError, isFalse);
    expect(controller.isPrepared, isTrue);
    expect(engine.playCalls, 1);
  });

  test('play, pause and seek are forwarded to the engine', () async {
    await controller.loadHymn(hymn('hymn-1', audioPath: 'seed/1.wav'));
    expect(controller.isPlaying, isFalse);

    await controller.togglePlay();
    expect(engine.playCalls, 1);
    expect(controller.isPlaying, isTrue);

    await controller.togglePlay();
    expect(engine.pauseCalls, 1);
    expect(controller.isPlaying, isFalse);

    await controller.seek(const Duration(seconds: 42));
    expect(engine.position, const Duration(seconds: 42));
    expect(controller.position, const Duration(seconds: 42));
  });

  test('seek clamps to the recording duration', () async {
    await controller.loadHymn(hymn('hymn-1', audioPath: 'seed/1.wav'));

    await controller.seek(const Duration(minutes: 10));
    expect(controller.position, const Duration(minutes: 3));

    await controller.seek(const Duration(seconds: -4));
    expect(controller.position, Duration.zero);
  });

  test('only the three documented playback speeds are accepted', () async {
    await controller.loadHymn(hymn('hymn-1', audioPath: 'seed/1.wav'));

    for (final speed in HymnAudioController.supportedSpeeds) {
      await controller.setSpeed(speed);
      expect(controller.speed, speed);
      expect(engine.speed, speed);
    }

    await expectLater(controller.setSpeed(1.5), throwsA(isA<ArgumentError>()));
    expect(controller.speed, 1.25);
  });

  test('whole-hymn looping toggles the engine loop mode', () async {
    await controller.loadHymn(hymn('hymn-1', audioPath: 'seed/1.wav'));

    await controller.setLoopMode(HymnLoopMode.whole);
    expect(controller.loopMode, HymnLoopMode.whole);
    expect(engine.looping, isTrue);

    await controller.setLoopMode(HymnLoopMode.off);
    expect(controller.loopMode, HymnLoopMode.off);
    expect(engine.looping, isFalse);
  });

  test(
    'segment mode rejects invalid bounds and keeps the previous state',
    () async {
      await controller.loadHymn(hymn('hymn-1', audioPath: 'seed/1.wav'));

      expect(
        await controller.applySegment(
          start: const Duration(seconds: 20),
          end: const Duration(seconds: 10),
        ),
        isFalse,
      );
      expect(controller.segmentInvalid, isTrue);
      expect(controller.loopMode, HymnLoopMode.off);

      expect(
        await controller.applySegment(
          start: const Duration(seconds: 10),
          end: const Duration(minutes: 5),
        ),
        isFalse,
      );
      expect(controller.segmentInvalid, isTrue);
      expect(controller.hasSegment, isFalse);

      expect(
        await controller.applySegment(
          start: const Duration(seconds: 12),
          end: const Duration(seconds: 30),
        ),
        isTrue,
      );
      expect(controller.segmentInvalid, isFalse);
      expect(controller.loopMode, HymnLoopMode.segment);
      expect(controller.segmentStart, const Duration(seconds: 12));
      expect(controller.segmentEnd, const Duration(seconds: 30));
    },
  );

  test('segment mode loops back to the start at the segment end', () async {
    await controller.loadHymn(hymn('hymn-1', audioPath: 'seed/1.wav'));
    await controller.applySegment(
      start: const Duration(seconds: 10),
      end: const Duration(seconds: 20),
    );

    expect(controller.loopMode, HymnLoopMode.segment);
    expect(controller.segmentStart, const Duration(seconds: 10));
    expect(controller.segmentEnd, const Duration(seconds: 20));
    expect(engine.position, const Duration(seconds: 10));
    expect(engine.looping, isFalse);

    engine.emitPosition(const Duration(seconds: 20));
    await Future<void>.delayed(Duration.zero);

    expect(engine.position, const Duration(seconds: 10));
    expect(controller.position, const Duration(seconds: 10));
  });

  test('segment seek stays inside the selected bounds', () async {
    await controller.loadHymn(hymn('hymn-1', audioPath: 'seed/1.wav'));
    await controller.applySegment(
      start: const Duration(seconds: 30),
      end: const Duration(seconds: 60),
    );

    await controller.seek(const Duration(seconds: 5));
    expect(controller.position, const Duration(seconds: 30));

    await controller.seek(const Duration(seconds: 90));
    // Segment looping snaps a seek that reaches the segment end back to its
    // start, so playback never runs past the chosen segment.
    expect(controller.position, const Duration(seconds: 30));
  });

  test(
    'segment loop restarts when playback completes at the segment end',
    () async {
      await controller.loadHymn(hymn('hymn-1', audioPath: 'seed/1.wav'));
      await controller.applySegment(
        start: const Duration(seconds: 4),
        end: const Duration(minutes: 3),
      );

      engine.emitProcessingState(HymnProcessingState.completed);
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      expect(engine.position, const Duration(seconds: 4));
      expect(engine.playCalls, greaterThanOrEqualTo(1));
    },
  );

  test('whole-hymn completion restarts from zero', () async {
    await controller.loadHymn(hymn('hymn-1', audioPath: 'seed/1.wav'));
    await controller.setLoopMode(HymnLoopMode.whole);

    engine.emitProcessingState(HymnProcessingState.completed);
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);

    expect(engine.position, Duration.zero);
    expect(engine.playCalls, greaterThanOrEqualTo(1));
  });

  test('loading another hymn clears the previous segment', () async {
    await controller.loadHymn(hymn('hymn-1', audioPath: 'seed/1.wav'));
    await controller.applySegment(
      start: const Duration(seconds: 10),
      end: const Duration(seconds: 20),
    );

    await controller.loadHymn(hymn('hymn-2', audioPath: 'seed/2.wav'));

    expect(controller.loopMode, HymnLoopMode.off);
    expect(controller.hasSegment, isFalse);
    expect(controller.segmentInvalid, isFalse);
    expect(controller.hymn?.id, 'hymn-2');
  });
}

class AudioResultFailure implements Exception {
  const AudioResultFailure();
}
