import 'package:al7an_app/core/theme/app_theme.dart';
import 'package:al7an_app/features/hymns/data/app_database.dart';
import 'package:al7an_app/features/hymns/data/download_storage.dart';
import 'package:al7an_app/features/hymns/data/hymn_download_manager.dart';
import 'package:al7an_app/features/hymns/data/hymn_repository.dart';
import 'package:al7an_app/features/hymns/domain/hymn_download.dart';
import 'package:al7an_app/features/hymns/presentation/storage_screen.dart';
import 'package:al7an_app/l10n/generated/app_localizations.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fake_hymn_remote.dart';

void main() {
  late AppDatabase database;
  late HymnRepository repository;
  late FakeDownloadStorage storage;
  late HymnDownloadManager manager;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = HymnRepository(
      database: database,
      remote: FakeHymnCatalogRemote(),
    );
    storage = FakeDownloadStorage();
    manager = HymnDownloadManager(
      repository: repository,
      fetchSignedUrl: (path) async => 'https://example.test/$path',
      documentsDirectory: () async => '/docs',
      storage: storage,
    );
  });

  tearDown(() async {
    manager.dispose();
    await database.close();
  });

  Future<void> seed(String id, int bytes) async {
    await repository.saveDownload(
      HymnDownload(
        hymnId: id,
        audioPath: 'seed/$id.wav',
        localPath: '/docs/hymns/$id.wav',
        fileSizeBytes: bytes,
        receivedBytes: bytes,
        state: DownloadState.completed,
      ),
    );
  }

  Future<void> pumpStorage(WidgetTester tester) async {
    tester.view.physicalSize = const Size(430, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        theme: AppTheme.light,
        home: StorageScreen(manager: manager, repository: repository),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('lists downloaded hymns with their sizes and total', (
    tester,
  ) async {
    await seed('hymn-1', 2048);
    await seed('hymn-2', 4096);

    await pumpStorage(tester);

    expect(find.byKey(const Key('storageDownload_hymn-1')), findsOneWidget);
    expect(find.byKey(const Key('storageDownload_hymn-2')), findsOneWidget);
    expect(find.text('2.0 KB'), findsOneWidget);
    expect(find.text('4.0 KB'), findsOneWidget);
    expect(find.text('6.0 KB'), findsOneWidget);
  });

  testWidgets('deleting one download removes its row and file', (tester) async {
    await seed('hymn-1', 2048);
    await seed('hymn-2', 4096);

    await pumpStorage(tester);

    await tester.tap(find.byKey(const Key('storageDelete_hymn-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirmDelete')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('storageDownload_hymn-1')), findsNothing);
    expect(find.byKey(const Key('storageDownload_hymn-2')), findsOneWidget);
    expect(storage.deletedPaths, ['/docs/hymns/hymn-1.wav']);
    expect((await repository.readDownloads()).map((item) => item.hymnId), [
      'hymn-2',
    ]);
  });

  testWidgets('the empty state appears when nothing is downloaded', (
    tester,
  ) async {
    await pumpStorage(tester);

    expect(find.byKey(const Key('storageEmpty')), findsOneWidget);
    expect(find.byKey(const Key('deleteAllDownloads')), findsNothing);
  });
}

class FakeDownloadStorage implements DownloadStorage {
  final List<String> deletedPaths = [];

  @override
  bool get isSupported => true;

  @override
  Future<String> prepare(String rootPath, String fileName) async =>
      '$rootPath/hymns/$fileName';

  @override
  Future<DownloadSink> open(String path) async => _FakeSink();

  @override
  Future<int> length(String path) async => 0;

  @override
  Future<void> delete(String path) async {
    deletedPaths.add(path);
  }
}

class _FakeSink implements DownloadSink {
  @override
  void add(List<int> bytes) {}

  @override
  Future<void> flush() async {}

  @override
  Future<void> close() async {}
}
