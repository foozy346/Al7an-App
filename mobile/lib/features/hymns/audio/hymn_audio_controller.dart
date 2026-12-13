import 'dart:async';

import 'package:al7an_app/features/hymns/audio/hymn_audio_resolver.dart';
import 'package:al7an_app/features/hymns/audio/hymn_playback_engine.dart';
import 'package:al7an_app/features/hymns/domain/hymn.dart';
import 'package:flutter/foundation.dart';

/// Player state for the hymn detail screen.
///
/// Loop-off and loop-whole are delegated to the engine. Segment looping is
/// enforced here by seeking back to the segment start whenever playback
/// reaches the segment end, which works with any engine.
class HymnAudioController extends ChangeNotifier {
  HymnAudioController({required this.engine, required this.resolver}) {
    _positionSubscription = engine.positionStream.listen(_onPosition);
    _durationSubscription = engine.durationStream.listen(_onDuration);
    _playingSubscription = engine.playingStream.listen(_onPlaying);
    _processingSubscription = engine.processingStateStream.listen(
      _onProcessingState,
    );
  }

  static const supportedSpeeds = <double>[0.75, 1.0, 1.25];

  final HymnPlaybackEngine engine;
  final HymnAudioResolver resolver;

  StreamSubscription<Duration>? _positionSubscription;
  StreamSubscription<Duration?>? _durationSubscription;
  StreamSubscription<bool>? _playingSubscription;
  StreamSubscription<HymnProcessingState>? _processingSubscription;

  Hymn? _hymn;
  bool _isLoading = false;
  bool _isPrepared = false;
  bool _hasError = false;
  bool _audioUnavailable = false;
  bool _isPlaying = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  double _speed = 1;
  HymnLoopMode _loopMode = HymnLoopMode.off;
  Duration? _segmentStart;
  Duration? _segmentEnd;
  Duration? _segmentDraftStart;
  Duration? _segmentDraftEnd;
  bool _segmentEditing = false;
  bool _segmentInvalid = false;
  bool _seekingForLoop = false;
  int _loadGeneration = 0;

  Hymn? get hymn => _hymn;
  bool get isLoading => _isLoading;
  bool get isPrepared => _isPrepared;
  bool get hasError => _hasError;
  bool get audioUnavailable => _audioUnavailable;
  bool get isPlaying => _isPlaying;
  Duration get position => _position;
  Duration get duration => _duration;
  double get speed => _speed;
  HymnLoopMode get loopMode => _loopMode;
  Duration? get segmentStart => _segmentStart;
  Duration? get segmentEnd => _segmentEnd;
  Duration? get segmentDraftStart => _segmentDraftStart;
  Duration? get segmentDraftEnd => _segmentDraftEnd;
  bool get isSegmentEditing => _segmentEditing;
  bool get segmentInvalid => _segmentInvalid;
  bool get hasSegment =>
      _segmentStart != null &&
      _segmentEnd != null &&
      _segmentEnd! > _segmentStart!;

  Future<void> loadHymn(Hymn hymn, {bool autoplay = false}) async {
    final sameHymn = _isPrepared && _hymn?.id == hymn.id;
    _hymn = hymn;

    if (!hymn.hasAudio) {
      _loadGeneration++;
      _isLoading = false;
      _isPrepared = false;
      _hasError = false;
      _audioUnavailable = true;
      notifyListeners();
      return;
    }

    if (sameHymn) {
      if (autoplay && !_isPlaying) {
        await play();
      }
      return;
    }

    final generation = ++_loadGeneration;
    _isLoading = true;
    _hasError = false;
    _audioUnavailable = false;
    _isPrepared = false;
    _position = Duration.zero;
    _duration = Duration.zero;
    _loopMode = HymnLoopMode.off;
    _segmentStart = null;
    _segmentEnd = null;
    _segmentDraftStart = null;
    _segmentDraftEnd = null;
    _segmentEditing = false;
    _segmentInvalid = false;
    notifyListeners();

    try {
      final uri = await resolver.resolve(hymn);
      if (generation != _loadGeneration) {
        return;
      }

      final duration = await engine.load(uri);
      if (generation != _loadGeneration) {
        return;
      }

      _duration = duration ?? Duration.zero;
      _isPrepared = true;
      engine.setNowPlaying(
        id: hymn.id,
        title: hymn.title,
        duration: _duration == Duration.zero ? null : _duration,
      );
      await engine.setSpeed(_speed);
      if (autoplay) {
        await play();
      }
    } catch (_) {
      if (generation == _loadGeneration) {
        _hasError = true;
        _isPrepared = false;
      }
    } finally {
      if (generation == _loadGeneration) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> play() async {
    if (!_isPrepared) {
      return;
    }
    await engine.play();
  }

  Future<void> pause() => engine.pause();

  Future<void> togglePlay() async {
    if (_isPlaying) {
      await pause();
    } else {
      await play();
    }
  }

  Future<void> seek(Duration position) async {
    if (!_isPrepared) {
      return;
    }
    var target = position < Duration.zero ? Duration.zero : position;
    if (_duration > Duration.zero && target > _duration) {
      target = _duration;
    }
    if (_loopMode == HymnLoopMode.segment && hasSegment) {
      if (target < _segmentStart!) {
        target = _segmentStart!;
      } else if (target > _segmentEnd!) {
        target = _segmentEnd!;
      }
    }
    _position = target;
    notifyListeners();
    await engine.seek(target);
  }

  Future<void> setSpeed(double speed) async {
    if (!supportedSpeeds.contains(speed)) {
      throw ArgumentError.value(
        speed,
        'speed',
        'Supported speeds are ${supportedSpeeds.join(', ')}',
      );
    }
    if (_speed == speed) {
      return;
    }
    _speed = speed;
    notifyListeners();
    await engine.setSpeed(speed);
  }

  Future<void> setLoopMode(HymnLoopMode mode) async {
    if (mode == HymnLoopMode.segment && !hasSegment) {
      _segmentEditing = true;
      _segmentInvalid = false;
      notifyListeners();
      return;
    }
    _loopMode = mode;
    _segmentEditing = false;
    _segmentInvalid = false;
    notifyListeners();
    await engine.setLooping(mode == HymnLoopMode.whole);
    if (mode == HymnLoopMode.segment) {
      await seek(_segmentStart!);
    }
  }

  void setSegmentDraftStart(Duration position) {
    _segmentDraftStart = _clamp(position);
    _segmentEditing = true;
    _segmentInvalid = false;
    notifyListeners();
  }

  void setSegmentDraftEnd(Duration position) {
    _segmentDraftEnd = _clamp(position);
    _segmentEditing = true;
    _segmentInvalid = false;
    notifyListeners();
  }

  /// Validates and stores the segment, switching playback to segment looping.
  /// Returns false (and keeps the previous segment) when the bounds are invalid.
  Future<bool> applySegment({Duration? start, Duration? end}) async {
    final candidateStart = start ?? _segmentDraftStart;
    final candidateEnd = end ?? _segmentDraftEnd;
    final valid =
        candidateStart != null &&
        candidateEnd != null &&
        candidateStart >= Duration.zero &&
        candidateEnd > candidateStart &&
        (_duration == Duration.zero || candidateEnd <= _duration);

    if (!valid) {
      _segmentEditing = true;
      _segmentInvalid = true;
      notifyListeners();
      return false;
    }

    _segmentStart = candidateStart;
    _segmentEnd = candidateEnd;
    _segmentDraftStart = candidateStart;
    _segmentDraftEnd = candidateEnd;
    _segmentEditing = false;
    _segmentInvalid = false;
    _loopMode = HymnLoopMode.segment;
    notifyListeners();

    await engine.setLooping(false);
    await seek(candidateStart);
    return true;
  }

  Future<void> clearSegment() async {
    _segmentStart = null;
    _segmentEnd = null;
    _segmentDraftStart = null;
    _segmentDraftEnd = null;
    _segmentEditing = false;
    _segmentInvalid = false;
    if (_loopMode == HymnLoopMode.segment) {
      _loopMode = HymnLoopMode.off;
      await engine.setLooping(false);
    }
    notifyListeners();
  }

  void _onPosition(Duration position) {
    _position = position;
    if (_loopMode == HymnLoopMode.segment &&
        hasSegment &&
        !_seekingForLoop &&
        position >= _segmentEnd!) {
      _seekingForLoop = true;
      _position = _segmentStart!;
      engine.seek(_segmentStart!).whenComplete(() => _seekingForLoop = false);
    }
    notifyListeners();
  }

  void _onDuration(Duration? duration) {
    if (duration == null) {
      return;
    }
    _duration = duration;
    notifyListeners();
  }

  void _onPlaying(bool playing) {
    _isPlaying = playing;
    notifyListeners();
  }

  void _onProcessingState(HymnProcessingState state) {
    if (state != HymnProcessingState.completed) {
      return;
    }
    if (_loopMode == HymnLoopMode.whole) {
      unawaited(engine.seek(Duration.zero).then((_) => engine.play()));
    } else if (_loopMode == HymnLoopMode.segment && hasSegment) {
      unawaited(engine.seek(_segmentStart!).then((_) => engine.play()));
    }
  }

  Duration _clamp(Duration position) {
    if (position < Duration.zero) {
      return Duration.zero;
    }
    if (_duration > Duration.zero && position > _duration) {
      return _duration;
    }
    return position;
  }

  @override
  void dispose() {
    _positionSubscription?.cancel();
    _durationSubscription?.cancel();
    _playingSubscription?.cancel();
    _processingSubscription?.cancel();
    unawaited(engine.dispose());
    super.dispose();
  }
}
