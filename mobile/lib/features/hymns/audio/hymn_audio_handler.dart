import 'dart:async';

import 'package:al7an_app/features/hymns/audio/hymn_playback_engine.dart';
import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:just_audio/just_audio.dart';

/// Owns the `just_audio` player and exposes it to both the app controller and
/// `audio_service`, so playback keeps running with lock-screen controls while
/// the app is in the background.
class HymnAudioHandler extends BaseAudioHandler implements HymnPlaybackEngine {
  HymnAudioHandler() {
    _player.playbackEventStream.listen(
      _broadcast,
      onError: (Object error, StackTrace stackTrace) {
        playbackState.add(
          playbackState.value.copyWith(
            processingState: AudioProcessingState.error,
          ),
        );
      },
    );
    _initializeSession();
  }

  final AudioPlayer _player = AudioPlayer();

  Future<void> _initializeSession() async {
    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.music());
    } catch (_) {
      // Playback still works when the platform session is unavailable.
    }
  }

  @override
  Stream<Duration> get positionStream => _player.positionStream;

  @override
  Stream<Duration?> get durationStream => _player.durationStream;

  @override
  Stream<bool> get playingStream => _player.playingStream;

  @override
  Stream<HymnProcessingState> get processingStateStream =>
      _player.processingStateStream.map(_mapState);

  @override
  Duration get position => _player.position;

  @override
  Duration? get duration => _player.duration;

  @override
  bool get playing => _player.playing;

  @override
  HymnProcessingState get processingState => _mapState(_player.processingState);

  @override
  Future<Duration?> load(Uri uri) {
    return _player.setAudioSource(AudioSource.uri(uri));
  }

  @override
  Future<void> play() => _player.play();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> setSpeed(double speed) => _player.setSpeed(speed);

  @override
  Future<void> setLooping(bool looping) =>
      _player.setLoopMode(looping ? LoopMode.one : LoopMode.off);

  @override
  void setNowPlaying({
    required String id,
    required String title,
    String? artist,
    Duration? duration,
  }) {
    mediaItem.add(
      MediaItem(
        id: id,
        title: title,
        artist: artist,
        duration: duration,
        playable: true,
      ),
    );
  }

  void _broadcast(PlaybackEvent event) {
    final isPlaying = _player.playing;
    playbackState.add(
      playbackState.value.copyWith(
        controls: [
          MediaControl.skipToPrevious,
          if (isPlaying) MediaControl.pause else MediaControl.play,
          MediaControl.stop,
        ],
        systemActions: const {
          MediaAction.seek,
          MediaAction.seekForward,
          MediaAction.seekBackward,
        },
        androidCompactActionIndices: const [0, 1],
        processingState: switch (_player.processingState) {
          ProcessingState.idle => AudioProcessingState.idle,
          ProcessingState.loading => AudioProcessingState.loading,
          ProcessingState.buffering => AudioProcessingState.buffering,
          ProcessingState.ready => AudioProcessingState.ready,
          ProcessingState.completed => AudioProcessingState.completed,
        },
        playing: isPlaying,
        updatePosition: _player.position,
        bufferedPosition: _player.bufferedPosition,
        speed: _player.speed,
        queueIndex: 0,
      ),
    );
  }

  static HymnProcessingState _mapState(ProcessingState state) {
    return switch (state) {
      ProcessingState.idle => HymnProcessingState.idle,
      ProcessingState.loading => HymnProcessingState.loading,
      ProcessingState.buffering => HymnProcessingState.buffering,
      ProcessingState.ready => HymnProcessingState.ready,
      ProcessingState.completed => HymnProcessingState.completed,
    };
  }

  @override
  Future<void> dispose() => _player.dispose();
}

/// Plain `just_audio` engine used on platforms where `audio_service` is not
/// configured (web and desktop).
class JustAudioEngine implements HymnPlaybackEngine {
  JustAudioEngine() {
    _initializeSession();
  }

  final AudioPlayer _player = AudioPlayer();

  Future<void> _initializeSession() async {
    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.music());
    } catch (_) {
      // Playback still works when the platform session is unavailable.
    }
  }

  @override
  Stream<Duration> get positionStream => _player.positionStream;

  @override
  Stream<Duration?> get durationStream => _player.durationStream;

  @override
  Stream<bool> get playingStream => _player.playingStream;

  @override
  Stream<HymnProcessingState> get processingStateStream =>
      _player.processingStateStream.map(HymnAudioHandler._mapState);

  @override
  Duration get position => _player.position;

  @override
  Duration? get duration => _player.duration;

  @override
  bool get playing => _player.playing;

  @override
  HymnProcessingState get processingState =>
      HymnAudioHandler._mapState(_player.processingState);

  @override
  Future<Duration?> load(Uri uri) =>
      _player.setAudioSource(AudioSource.uri(uri));

  @override
  Future<void> play() => _player.play();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> setSpeed(double speed) => _player.setSpeed(speed);

  @override
  Future<void> setLooping(bool looping) =>
      _player.setLoopMode(looping ? LoopMode.one : LoopMode.off);

  @override
  void setNowPlaying({
    required String id,
    required String title,
    String? artist,
    Duration? duration,
  }) {}

  @override
  Future<void> dispose() => _player.dispose();
}
