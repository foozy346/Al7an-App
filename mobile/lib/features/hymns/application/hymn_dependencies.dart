import 'package:al7an_app/features/hymns/application/library_controller.dart';
import 'package:al7an_app/features/hymns/audio/default_hymn_audio_resolver.dart';
import 'package:al7an_app/features/hymns/audio/hymn_audio_controller.dart';
import 'package:al7an_app/features/hymns/audio/hymn_audio_service.dart';
import 'package:al7an_app/features/hymns/data/app_database.dart';
import 'package:al7an_app/features/hymns/data/connectivity_service.dart';
import 'package:al7an_app/features/hymns/data/download_storage.dart';
import 'package:al7an_app/features/hymns/data/hymn_catalog_remote.dart';
import 'package:al7an_app/features/hymns/data/hymn_download_manager.dart';
import 'package:al7an_app/features/hymns/data/hymn_repository.dart';
import 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Owns the long-lived hymn services for one app session.
class HymnDependencies {
  HymnDependencies({
    required this.database,
    required this.repository,
    required this.connectivity,
    this.audioController,
    this.downloadManager,
  });

  final AppDatabase database;
  final HymnRepository repository;
  final ConnectivityService connectivity;
  final HymnAudioController? audioController;
  final HymnDownloadManager? downloadManager;

  LibraryController createLibraryController() => LibraryController(
    repository: repository,
    connectivity: connectivity,
    downloadManager: downloadManager,
  );

  static Future<HymnDependencies> live(SupabaseClient client) async {
    final database = AppDatabase.defaults();
    final storage = createDownloadStorage();
    final repository = HymnRepository(
      database: database,
      remote: SupabaseHymnCatalogRemote(client),
      removeLocalFile: storage.delete,
    );

    Future<String> signedUrl(String audioPath) => client.storage
        .from('hymn-audio')
        .createSignedUrl(
          audioPath,
          DefaultHymnAudioResolver.signedUrlTtlSeconds,
        );

    final resolver = DefaultHymnAudioResolver(
      repository: repository,
      fetchSignedUrl: signedUrl,
    );
    // Web has no writable app documents directory, so downloads stay hidden.
    final downloads = storage.isSupported
        ? HymnDownloadManager(
            repository: repository,
            fetchSignedUrl: signedUrl,
            documentsDirectory: () async =>
                (await getApplicationDocumentsDirectory()).path,
            storage: storage,
          )
        : null;

    HymnAudioController? audioController;
    try {
      audioController = await HymnAudioService.create(resolver: resolver);
    } catch (_) {
      // The library and reader still work if the platform player cannot start.
    }

    return HymnDependencies(
      database: database,
      repository: repository,
      connectivity: PlatformConnectivityService(),
      audioController: audioController,
      downloadManager: downloads,
    );
  }

  Future<void> dispose() async {
    audioController?.dispose();
    downloadManager?.dispose();
    if (connectivity is StaticConnectivityService) {
      await (connectivity as StaticConnectivityService).dispose();
    }
    await database.close();
  }
}
