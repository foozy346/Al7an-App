import 'dart:io';

import 'package:al7an_app/features/hymns/application/library_controller.dart';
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
  });

  final AppDatabase database;
  final HymnRepository repository;
  final ConnectivityService connectivity;

  LibraryController createLibraryController() =>
      LibraryController(repository: repository, connectivity: connectivity);

  factory HymnDependencies.live(SupabaseClient client) {
    final database = AppDatabase.defaults();
    final repository = HymnRepository(
      database: database,
      remote: SupabaseHymnCatalogRemote(client),
      removeLocalFile: _deleteLocalFile,
    );
    return HymnDependencies(
      database: database,
      repository: repository,
      connectivity: PlatformConnectivityService(),
    );
  }

  Future<void> dispose() async {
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
