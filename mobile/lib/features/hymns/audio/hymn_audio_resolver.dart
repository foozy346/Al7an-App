import 'package:al7an_app/features/hymns/domain/hymn.dart';

/// Resolves the best playable source for a hymn. Online this is a short-lived
/// signed Storage URL; once the hymn is downloaded it is the local file, which
/// keeps playback working after the signed URL expires.
abstract class HymnAudioResolver {
  Future<Uri> resolve(Hymn hymn);
}

class AudioUnavailableException implements Exception {
  const AudioUnavailableException();
}
