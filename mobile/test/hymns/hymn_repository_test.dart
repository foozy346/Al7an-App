import 'package:al7an_app/features/hymns/data/app_database.dart';
import 'package:al7an_app/features/hymns/data/hymn_repository.dart';
import 'package:al7an_app/features/hymns/domain/hymn_download.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_hymn_remote.dart';

void main() {
  late AppDatabase database;
  late FakeHymnCatalogRemote remote;
  late List<String> removedFiles;
  late HymnRepository repository;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    remote = FakeHymnCatalogRemote()..payload = catalog();
    removedFiles = [];
    repository = HymnRepository(
      database: database,
      remote: remote,
      removeLocalFile: (path) async => removedFiles.add(path),
      clock: () => DateTime.utc(2026, 12, 12, 18, 30),
    );
  });

  tearDown(() async {
    await database.close();
  });

  test('a fresh cache is empty', () async {
    final cached = await repository.readCache();

    expect(cached.isEmpty, isTrue);
    expect(cached.lastSyncedAt, isNull);
    expect(await repository.lastSyncedAt(), isNull);
  });

  test('online refresh caches stages, occasions and hymns', () async {
    final result = await repository.refresh();

    expect(remote.calls, 1);
    expect(result.stages.single.id, 'stage-1');
    expect(result.occasions.single.id, 'occasion-1');
    expect(result.hymns.single.id, 'hymn-1');
    expect(result.lastSyncedAt?.toUtc(), DateTime.utc(2026, 12, 12, 18, 30));
    expect(
      (await repository.lastSyncedAt())?.toUtc(),
      DateTime.utc(2026, 12, 12, 18, 30),
    );

    final cached = await repository.readCache();
    expect(cached.stages.single.nameAr, 'مرحلة stage-1');
    expect(cached.hymns.single.copticText, 'Ϯϣⲙⲟⲩ');
  });

  test('a failed refresh keeps the previous cache intact', () async {
    await repository.refresh();
    remote.error = StateError('offline');

    await expectLater(repository.refresh(), throwsA(isA<StateError>()));

    final cached = await repository.readCache();
    expect(cached.hymns.single.id, 'hymn-1');
    expect(cached.stages.single.id, 'stage-1');
    expect(removedFiles, isEmpty);
  });

  test(
    'refresh removes unpublished and deleted hymns with their downloads',
    () async {
      remote.payload = catalog(
        hymns: [
          hymn('hymn-1', occasionId: 'occasion-1'),
          hymn('hymn-2', occasionId: 'occasion-1'),
        ],
      );
      await repository.refresh();
      await repository.saveDownload(
        const HymnDownload(
          hymnId: 'hymn-1',
          audioPath: 'seed/hymn-1.wav',
          localPath: '/docs/hymn-1.wav',
          fileSizeBytes: 100,
          receivedBytes: 100,
          state: DownloadState.completed,
        ),
      );
      await repository.saveDownload(
        const HymnDownload(
          hymnId: 'hymn-2',
          audioPath: 'seed/hymn-2.wav',
          localPath: '/docs/hymn-2.wav',
          fileSizeBytes: 100,
          receivedBytes: 100,
          state: DownloadState.completed,
        ),
      );

      remote.payload = catalog(
        hymns: [hymn('hymn-2', occasionId: 'occasion-1')],
      );

      final refreshed = await repository.refresh();

      expect(refreshed.hymns.single.id, 'hymn-2');
      expect(await repository.downloadFor('hymn-1'), isNull);
      expect(await repository.downloadFor('hymn-2'), isNotNull);
      expect(removedFiles, ['/docs/hymn-1.wav']);
    },
  );

  test('audio replaced on the server invalidates the local download', () async {
    await repository.refresh();
    await repository.saveDownload(
      const HymnDownload(
        hymnId: 'hymn-1',
        audioPath: 'seed/old.wav',
        localPath: '/docs/old.wav',
        fileSizeBytes: 100,
        receivedBytes: 100,
        state: DownloadState.completed,
      ),
    );

    remote.payload = catalog(
      hymns: [
        hymn('hymn-1', occasionId: 'occasion-1', audioPath: 'seed/new.wav'),
      ],
    );
    final refreshed = await repository.refresh();

    expect(refreshed.hymns.single.audioPath, 'seed/new.wav');
    expect(await repository.downloadFor('hymn-1'), isNull);
    expect(removedFiles, ['/docs/old.wav']);
  });

  test('refresh prunes stages and occasions that no longer exist', () async {
    remote.payload = catalog(
      stages: [stage('stage-1'), stage('stage-2')],
      occasions: [occasion('occasion-1'), occasion('occasion-2')],
    );
    await repository.refresh();

    remote.payload = catalog();
    final refreshed = await repository.refresh();

    expect(refreshed.stages.map((s) => s.id), ['stage-1']);
    expect(refreshed.occasions.map((o) => o.id), ['occasion-1']);
  });

  test('download settings round-trip through the local store', () async {
    await repository.writeSetting('reader.font_size', '22');

    expect(await repository.readSetting('reader.font_size'), '22');
  });
}
