import 'dart:async';

/// The subset of player state the UI and the controller need. Keeping this
/// separate from `just_audio` lets the controller be tested without a platform
/// plugin.
enum HymnProcessingState { idle, loading, buffering, ready, completed }

enum HymnLoopMode { off, whole, segment }

abstract class HymnPlaybackEngine {
  Stream<Duration> get positionStream;
  Stream<Duration?> get durationStream;
  Stream<bool> get playingStream;
  Stream<HymnProcessingState> get processingStateStream;

  Duration get position;
  Duration? get duration;
  bool get playing;
  HymnProcessingState get processingState;

  Future<Duration?> load(Uri uri);
  Future<void> play();
  Future<void> pause();
  Future<void> seek(Duration position);
  Future<void> setSpeed(double speed);
  Future<void> setLooping(bool looping);

  /// Updates the lock-screen / media-notification metadata. Engines that have
  /// no system integration may ignore this.
  void setNowPlaying({
    required String id,
    required String title,
    String? artist,
    Duration? duration,
  });

  Future<void> dispose();
}
