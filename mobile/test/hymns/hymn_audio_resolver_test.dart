import 'package:al7an_app/features/hymns/audio/default_hymn_audio_resolver.dart';
import 'package:al7an_app/features/hymns/data/app_database.dart';
import 'package:al7an_app/features/hymns/data/hymn_repository.dart';
import 'package:al7an_app/features/hymns/domain/hymn_download.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_hymn_remote.dart';

void main() {
  late AppDatabase database;
  late HymnRepository repository;
  late List<String> requestedPaths;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = HymnRepository(
      database: database,
      remote: FakeHymnCatalogRemote(),
    );
    requestedPaths = [];
  });

  tearDown(() async {
    await database.close();
  });

  DefaultHymnAudioResolver resolver() => DefaultHymnAudioResolver(
    repository: repository,
    fetchSignedUrl: (path) async {
      requestedPaths.add(path);
      return 'https://example.test/storage/$path?token=abc';
    },
  );

  test('a completed download resolves to its local file', () async {
    await repository.saveDownload(
      const HymnDownload(
        hymnId: 'hymn-1',
        audioPath: 'seed/1.wav',
        localPath: '/docs/hymns/hymn-1.wav',
        state: DownloadState.completed,
      ),
    );

    final uri = await resolver().resolve(
      hymn('hymn-1', audioPath: 'seed/1.wav'),
    );

    expect(uri.scheme, 'file');
    expect(uri.toFilePath().replaceAll('\\', '/'), '/docs/hymns/hymn-1.wav');
    expect(requestedPaths, isEmpty);
  });

  test('without a download it requests a signed URL', () async {
    final uri = await resolver().resolve(
      hymn('hymn-1', audioPath: 'seed/1.wav'),
    );

    expect(uri.toString(), 'https://example.test/storage/seed/1.wav?token=abc');
    expect(requestedPaths, ['seed/1.wav']);
  });

  test('an incomplete download still falls back to the network', () async {
    await repository.saveDownload(
      const HymnDownload(
        hymnId: 'hymn-1',
        audioPath: 'seed/1.wav',
        localPath: '/docs/hymns/hymn-1.wav',
        state: DownloadState.failed,
      ),
    );

    final uri = await resolver().resolve(
      hymn('hymn-1', audioPath: 'seed/1.wav'),
    );

    expect(uri.scheme, 'https');
    expect(requestedPaths, ['seed/1.wav']);
  });

  test('a hymn without an audio path cannot be resolved', () async {
    await expectLater(
      resolver().resolve(hymn('hymn-1')),
      throwsA(isA<Exception>()),
    );
    expect(requestedPaths, isEmpty);
  });
}
