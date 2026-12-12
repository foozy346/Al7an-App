import 'package:al7an_app/features/hymns/data/app_database.dart';
import 'package:al7an_app/features/hymns/data/hymn_catalog_remote.dart';
import 'package:al7an_app/features/hymns/domain/hymn.dart';
import 'package:al7an_app/features/hymns/domain/hymn_download.dart';
import 'package:drift/drift.dart';

typedef LocalFileRemover = Future<void> Function(String path);
typedef Clock = DateTime Function();

/// Reads and refreshes the hymn catalogue in Drift.
///
/// A refresh replaces the cached catalogue with the published server
/// catalogue. Hymns that were unpublished/deleted on the server are removed
/// locally, together with any download bookkeeping and local audio file.
class HymnRepository {
  HymnRepository({
    required this.database,
    required this.remote,
    LocalFileRemover? removeLocalFile,
    Clock? clock,
  }) : _removeLocalFile = removeLocalFile ?? _ignoreFile,
       _clock = clock ?? DateTime.now;

  static const _lastSyncedKey = 'library.last_synced_at';

  final AppDatabase database;
  final HymnCatalogRemote remote;
  final LocalFileRemover _removeLocalFile;
  final Clock _clock;

  Future<HymnCatalog> readCache() async {
    final stageRows = await (database.select(
      database.cachedStages,
    )..orderBy([(t) => OrderingTerm.asc(t.sortOrder)])).get();
    final occasionRows = await (database.select(
      database.cachedOccasions,
    )..orderBy([(t) => OrderingTerm.asc(t.sortOrder)])).get();
    final hymnRows =
        await (database.select(database.cachedHymns)..orderBy([
              (t) => OrderingTerm.asc(t.sortOrder),
              (t) => OrderingTerm.asc(t.title),
            ]))
            .get();

    return HymnCatalog(
      stages: [for (final row in stageRows) _stageFromRow(row)],
      occasions: [for (final row in occasionRows) _occasionFromRow(row)],
      hymns: [for (final row in hymnRows) _hymnFromRow(row)],
      lastSyncedAt: await lastSyncedAt(),
    );
  }

  Future<DateTime?> lastSyncedAt() async {
    final raw = await readSetting(_lastSyncedKey);
    if (raw == null) {
      return null;
    }
    return DateTime.tryParse(raw)?.toLocal();
  }

  /// Fetches the published catalogue and reconciles the cache.
  ///
  /// Throws if the network call fails; the existing cache is left untouched in
  /// that case.
  Future<HymnCatalog> refresh() async {
    final payload = await remote.fetchPublishedCatalog();
    final staleFiles = <String>{};

    await database.transaction(() async {
      final existingHymns = await database.select(database.cachedHymns).get();
      final existingDownloads = await database
          .select(database.cachedDownloads)
          .get();
      final remoteHymns = {for (final hymn in payload.hymns) hymn.id: hymn};
      final downloadsByHymn = {
        for (final download in existingDownloads) download.hymnId: download,
      };

      final downloadIdsToRemove = <String>{};
      for (final local in existingHymns) {
        final remote = remoteHymns[local.id];
        final removed = remote == null;
        final audioChanged =
            remote != null && remote.audioPath != local.audioPath;
        if (!removed && !audioChanged) {
          continue;
        }
        final download = downloadsByHymn[local.id];
        if (download == null) {
          continue;
        }
        downloadIdsToRemove.add(local.id);
        final path = download.localPath;
        if (path != null && path.trim().isNotEmpty) {
          staleFiles.add(path);
        }
      }

      for (final download in existingDownloads) {
        if (remoteHymns.containsKey(download.hymnId)) {
          continue;
        }
        downloadIdsToRemove.add(download.hymnId);
        final path = download.localPath;
        if (path != null && path.trim().isNotEmpty) {
          staleFiles.add(path);
        }
      }

      if (downloadIdsToRemove.isNotEmpty) {
        await (database.delete(
          database.cachedDownloads,
        )..where((d) => d.hymnId.isIn(downloadIdsToRemove))).go();
      }

      final removedHymnIds = [
        for (final local in existingHymns)
          if (!remoteHymns.containsKey(local.id)) local.id,
      ];
      if (removedHymnIds.isNotEmpty) {
        await (database.delete(
          database.cachedHymns,
        )..where((h) => h.id.isIn(removedHymnIds))).go();
      }

      await database.batch((batch) {
        if (payload.stages.isNotEmpty) {
          batch.insertAllOnConflictUpdate(database.cachedStages, [
            for (final stage in payload.stages) _stageCompanion(stage),
          ]);
        }
        if (payload.occasions.isNotEmpty) {
          batch.insertAllOnConflictUpdate(database.cachedOccasions, [
            for (final occasion in payload.occasions)
              _occasionCompanion(occasion),
          ]);
        }
        if (payload.hymns.isNotEmpty) {
          batch.insertAllOnConflictUpdate(database.cachedHymns, [
            for (final hymn in payload.hymns) _hymnCompanion(hymn),
          ]);
        }
      });

      await _pruneMissingStages(payload.stages);
      await _pruneMissingOccasions(payload.occasions);
    });

    for (final path in staleFiles) {
      try {
        await _removeLocalFile(path);
      } catch (_) {
        // Cleanup is best-effort; the next successful refresh retries nothing,
        // but the download row is already gone so the UI never points at it.
      }
    }

    await writeSetting(_lastSyncedKey, _clock().toUtc().toIso8601String());
    return readCache();
  }

  Future<List<HymnDownload>> readDownloads() async {
    final rows = await database.select(database.cachedDownloads).get();
    return [for (final row in rows) _downloadFromRow(row)];
  }

  Future<Map<String, HymnDownload>> downloadsByHymn() async {
    final downloads = await readDownloads();
    return {for (final download in downloads) download.hymnId: download};
  }

  Future<HymnDownload?> downloadFor(String hymnId) async {
    final row = await (database.select(
      database.cachedDownloads,
    )..where((d) => d.hymnId.equals(hymnId))).getSingleOrNull();
    return row == null ? null : _downloadFromRow(row);
  }

  Future<void> saveDownload(HymnDownload download) async {
    await database
        .into(database.cachedDownloads)
        .insertOnConflictUpdate(
          CachedDownloadsCompanion.insert(
            hymnId: download.hymnId,
            audioPath: Value(download.audioPath),
            localPath: Value(download.localPath),
            fileSizeBytes: Value(download.fileSizeBytes),
            receivedBytes: Value(download.receivedBytes),
            state: Value(download.state.name),
            errorMessage: Value(download.errorMessage),
            updatedAt: Value(download.updatedAt ?? _clock()),
            completedAt: Value(download.completedAt),
          ),
        );
  }

  /// Removes the download row and returns its local path (if any) so the
  /// caller can delete the file.
  Future<String?> removeDownload(String hymnId) async {
    final row = await (database.select(
      database.cachedDownloads,
    )..where((d) => d.hymnId.equals(hymnId))).getSingleOrNull();
    if (row == null) {
      return null;
    }
    await (database.delete(
      database.cachedDownloads,
    )..where((d) => d.hymnId.equals(hymnId))).go();
    return row.localPath;
  }

  Future<String?> readSetting(String key) async {
    final row = await (database.select(
      database.localSettings,
    )..where((s) => s.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  Future<void> writeSetting(String key, String value) async {
    await database
        .into(database.localSettings)
        .insertOnConflictUpdate(
          LocalSettingsCompanion.insert(key: key, value: value),
        );
  }

  Future<void> _pruneMissingStages(List<HymnStage> remoteStages) async {
    final remoteIds = {for (final stage in remoteStages) stage.id};
    if (remoteIds.isEmpty) {
      await database.delete(database.cachedStages).go();
      return;
    }
    await (database.delete(
      database.cachedStages,
    )..where((s) => s.id.isNotIn(remoteIds))).go();
  }

  Future<void> _pruneMissingOccasions(
    List<HymnOccasion> remoteOccasions,
  ) async {
    final remoteIds = {for (final occasion in remoteOccasions) occasion.id};
    if (remoteIds.isEmpty) {
      await database.delete(database.cachedOccasions).go();
      return;
    }
    await (database.delete(
      database.cachedOccasions,
    )..where((o) => o.id.isNotIn(remoteIds))).go();
  }

  static Future<void> _ignoreFile(String path) async {}

  static HymnStage _stageFromRow(CachedStage row) => HymnStage(
    id: row.id,
    nameAr: row.nameAr,
    nameEn: row.nameEn,
    description: row.description,
    sortOrder: row.sortOrder,
    isActive: row.isActive,
  );

  static HymnOccasion _occasionFromRow(CachedOccasion row) => HymnOccasion(
    id: row.id,
    name: row.name,
    type: row.type,
    sortOrder: row.sortOrder,
  );

  static Hymn _hymnFromRow(CachedHymn row) => Hymn(
    id: row.id,
    title: row.title,
    stageId: row.stageId,
    occasionId: row.occasionId,
    audioPath: row.audioPath,
    copticText: row.copticText,
    transliteration: row.transliteration,
    arabicText: row.arabicText,
    sortOrder: row.sortOrder,
    isPublished: row.isPublished,
    updatedAt: row.updatedAt,
  );

  static HymnDownload _downloadFromRow(CachedDownload row) => HymnDownload(
    hymnId: row.hymnId,
    audioPath: row.audioPath,
    localPath: row.localPath,
    fileSizeBytes: row.fileSizeBytes,
    receivedBytes: row.receivedBytes,
    state: DownloadState.fromDatabase(row.state),
    errorMessage: row.errorMessage,
    updatedAt: row.updatedAt,
    completedAt: row.completedAt,
  );

  static CachedStagesCompanion _stageCompanion(HymnStage stage) =>
      CachedStagesCompanion.insert(
        id: stage.id,
        nameAr: stage.nameAr,
        nameEn: Value(stage.nameEn),
        description: Value(stage.description),
        sortOrder: Value(stage.sortOrder),
        isActive: Value(stage.isActive),
      );

  static CachedOccasionsCompanion _occasionCompanion(HymnOccasion occasion) =>
      CachedOccasionsCompanion.insert(
        id: occasion.id,
        name: occasion.name,
        type: Value(occasion.type),
        sortOrder: Value(occasion.sortOrder),
      );

  static CachedHymnsCompanion _hymnCompanion(Hymn hymn) =>
      CachedHymnsCompanion.insert(
        id: hymn.id,
        title: hymn.title,
        stageId: hymn.stageId,
        occasionId: Value(hymn.occasionId),
        audioPath: Value(hymn.audioPath),
        copticText: Value(hymn.copticText),
        transliteration: Value(hymn.transliteration),
        arabicText: Value(hymn.arabicText),
        sortOrder: Value(hymn.sortOrder),
        isPublished: Value(hymn.isPublished),
        updatedAt: Value(hymn.updatedAt),
      );
}
