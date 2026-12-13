import 'dart:async';

import 'package:al7an_app/features/hymns/audio/hymn_audio_resolver.dart';
import 'package:al7an_app/features/hymns/audio/hymn_playback_engine.dart';
import 'package:al7an_app/features/hymns/domain/hymn.dart';

class FakePlaybackEngine implements HymnPlaybackEngine {
  final _positionController = StreamController<Duration>.broadcast();
  final _durationController = StreamController<Duration?>.broadcast();
  final _playingController = StreamController<bool>.broadcast();
  final _processingController =
      StreamController<HymnProcessingState>.broadcast();

  Duration? loadDuration = const Duration(minutes: 3);
  Object? loadError;
  Uri? loadedUri;
  bool looping = false;
  double speed = 1;
  @override
  bool playing = false;
  HymnProcessingState state = HymnProcessingState.idle;
  Duration positionValue = Duration.zero;
  int playCalls = 0;
  int pauseCalls = 0;
  bool disposed = false;
  String? nowPlayingId;
  String? nowPlayingTitle;

  @override
  Stream<Duration> get positionStream => _positionController.stream;

  @override
  Stream<Duration?> get durationStream => _durationController.stream;

  @override
  Stream<bool> get playingStream => _playingController.stream;

  @override
  Stream<HymnProcessingState> get processingStateStream =>
      _processingController.stream;

  @override
  Duration get position => positionValue;

  @override
  Duration? get duration => loadDuration;

  @override
  HymnProcessingState get processingState => state;

  @override
  Future<Duration?> load(Uri uri) async {
    loadedUri = uri;
    final failure = loadError;
    if (failure != null) {
      state = HymnProcessingState.idle;
      _processingController.add(state);
      throw failure;
    }
    state = HymnProcessingState.ready;
    _processingController.add(state);
    _durationController.add(loadDuration);
    return loadDuration;
  }

  @override
  Future<void> play() async {
    playCalls++;
    playing = true;
    _playingController.add(true);
  }

  @override
  Future<void> pause() async {
    pauseCalls++;
    playing = false;
    _playingController.add(false);
  }

  @override
  Future<void> seek(Duration position) async {
    positionValue = position;
    _positionController.add(position);
  }

  @override
  Future<void> setSpeed(double value) async {
    speed = value;
  }

  @override
  Future<void> setLooping(bool value) async {
    looping = value;
  }

  @override
  void setNowPlaying({
    required String id,
    required String title,
    String? artist,
    Duration? duration,
  }) {
    nowPlayingId = id;
    nowPlayingTitle = title;
  }

  void emitPosition(Duration position) {
    positionValue = position;
    _positionController.add(position);
  }

  void emitProcessingState(HymnProcessingState value) {
    state = value;
    _processingController.add(value);
  }

  @override
  Future<void> dispose() async {
    disposed = true;
    await _positionController.close();
    await _durationController.close();
    await _playingController.close();
    await _processingController.close();
  }
}

class FakeAudioResolver implements HymnAudioResolver {
  Uri uri = Uri.parse('https://example.test/hymn.wav');
  Object? error;

  @override
  Future<Uri> resolve(Hymn hymn) async {
    final failure = error;
    if (failure != null) {
      throw failure;
    }
    return uri;
  }
}
