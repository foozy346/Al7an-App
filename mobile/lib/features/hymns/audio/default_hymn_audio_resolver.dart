import 'package:al7an_app/features/hymns/audio/hymn_audio_resolver.dart';
import 'package:al7an_app/features/hymns/data/hymn_repository.dart';
import 'package:al7an_app/features/hymns/domain/hymn.dart';

typedef SignedUrlFetcher = Future<String> Function(String audioPath);

/// Prefers the downloaded local file, then falls back to a signed Storage URL.
class DefaultHymnAudioResolver implements HymnAudioResolver {
  DefaultHymnAudioResolver({
    required this.repository,
    required this.fetchSignedUrl,
  });

  static const signedUrlTtlSeconds = 3600;

  final HymnRepository repository;
  final SignedUrlFetcher fetchSignedUrl;

  @override
  Future<Uri> resolve(Hymn hymn) async {
    final download = await repository.downloadFor(hymn.id);
    final localPath = download?.localPath;
    if (download?.isComplete == true &&
        localPath != null &&
        localPath.trim().isNotEmpty) {
      return Uri.file(localPath);
    }

    final audioPath = hymn.audioPath?.trim();
    if (audioPath == null || audioPath.isEmpty) {
      throw const AudioUnavailableException();
    }
    final signed = await fetchSignedUrl(audioPath);
    return Uri.parse(signed);
  }
}
