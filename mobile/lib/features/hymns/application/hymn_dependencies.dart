import 'dart:io';

import 'package:al7an_app/features/hymns/application/library_controller.dart';
import 'package:al7an_app/features/hymns/audio/default_hymn_audio_resolver.dart';
import 'package:al7an_app/features/hymns/audio/hymn_audio_controller.dart';
import 'package:al7an_app/features/hymns/audio/hymn_audio_service.dart';
import 'package:al7an_app/features/hymns/data/app_database.dart';
import 'package:al7an_app/features/hymns/data/connectivity_service.dart';
import 'package:al7an_app/features/hymns/data/hymn_catalog_remote.dart';
import 'package:al7an_app/features/hymns/data/hymn_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Owns the long-lived hymn services for one app session.
class HymnDependencies {
  HymnDependencies({
    required this.database,
    required this.repository,
    required this.connectivity,
    this.audioController,
  });

  final AppDatabase database;
  final HymnRepository repository;
  final ConnectivityService connectivity;
  final HymnAudioController? audioController;

  LibraryController createLibraryController() =>
      LibraryController(repository: repository, connectivity: connectivity);

  static Future<HymnDependencies> live(SupabaseClient client) async {
    final database = AppDatabase.defaults();
    final repository = HymnRepository(
      database: database,
      remote: SupabaseHymnCatalogRemote(client),
      removeLocalFile: _deleteLocalFile,
    );
    final resolver = DefaultHymnAudioResolver(
      repository: repository,
      fetchSignedUrl: (audioPath) => client.storage
          .from('hymn-audio')
          .createSignedUrl(
            audioPath,
            DefaultHymnAudioResolver.signedUrlTtlSeconds,
          ),
    );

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
    );
  }

  Future<void> dispose() async {
    audioController?.dispose();
    if (connectivity is StaticConnectivityService) {
      await (connectivity as StaticConnectivityService).dispose();
    }
    await database.close();
  }

  static Future<void> _deleteLocalFile(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // A missing file is already the desired state.
    }
  }
}
