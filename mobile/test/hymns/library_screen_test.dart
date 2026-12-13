import 'package:al7an_app/core/theme/app_theme.dart';
import 'package:al7an_app/features/hymns/application/library_controller.dart';
import 'package:al7an_app/features/hymns/data/app_database.dart';
import 'package:al7an_app/features/hymns/data/connectivity_service.dart';
import 'package:al7an_app/features/hymns/data/hymn_repository.dart';
import 'package:al7an_app/features/hymns/domain/hymn.dart';
import 'package:al7an_app/features/hymns/domain/hymn_download.dart';
import 'package:al7an_app/features/hymns/presentation/library_screen.dart';
import 'package:al7an_app/l10n/generated/app_localizations.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fake_hymn_remote.dart';

void main() {
  late AppDatabase database;
  late FakeHymnCatalogRemote remote;
  late StaticConnectivityService connectivity;
  late HymnRepository repository;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    remote = FakeHymnCatalogRemote();
    connectivity = StaticConnectivityService();
    repository = HymnRepository(database: database, remote: remote);
  });

  tearDown(() async {
    await connectivity.dispose();
    await database.close();
  });

  Future<void> pumpLibrary(
    WidgetTester tester, {
    ValueChanged<Hymn>? onOpenHymn,
  }) async {
    tester.view.physicalSize = const Size(430, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        theme: AppTheme.light,
        home: LibraryScreen(
          controller: LibraryController(
            repository: repository,
            connectivity: connectivity,
          ),
          connectivity: connectivity,
          onOpenHymn: onOpenHymn,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  RemoteFixture twoStagesAndOccasions() => RemoteFixture(
    stages: [
      stage('stage-1', nameAr: 'المرحلة الأولى', sortOrder: 1),
      stage('stage-2', nameAr: 'المرحلة الثانية', sortOrder: 2),
    ],
    occasions: [
      occasion('occasion-1', name: 'عيد الميلاد', sortOrder: 1),
      occasion('occasion-2', name: 'الصوم الكبير', sortOrder: 2),
    ],
    hymns: [
      hymn(
        'hymn-1',
        title: 'لحن الميلاد',
        stageId: 'stage-1',
        occasionId: 'occasion-1',
        audioPath: 'seed/hymn-1.wav',
      ),
      hymn(
        'hymn-2',
        title: 'لحن الصوم',
        stageId: 'stage-2',
        occasionId: 'occasion-2',
        audioPath: 'seed/hymn-2.wav',
      ),
    ],
  );

  testWidgets('stage and occasion filters narrow the list', (tester) async {
    final fixture = twoStagesAndOccasions();
    remote.payload = catalog(
      stages: fixture.stages,
      occasions: fixture.occasions,
      hymns: fixture.hymns,
    );

    await pumpLibrary(tester);

    expect(find.byKey(const Key('hymnTile_hymn-1')), findsOneWidget);
    expect(find.byKey(const Key('hymnTile_hymn-2')), findsOneWidget);

    await tester.tap(find.byKey(const Key('stageFilter')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('المرحلة الثانية'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('hymnTile_hymn-1')), findsNothing);
    expect(find.byKey(const Key('hymnTile_hymn-2')), findsOneWidget);

    await tester.tap(find.byKey(const Key('occasionFilter')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('الصوم الكبير'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('hymnTile_hymn-2')), findsOneWidget);

    await tester.tap(find.byKey(const Key('clearFiltersButton')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('hymnTile_hymn-1')), findsOneWidget);
    expect(find.byKey(const Key('hymnTile_hymn-2')), findsOneWidget);
  });

  testWidgets('title search matches Arabic with and without diacritics', (
    tester,
  ) async {
    remote.payload = catalog(
      hymns: [
        hymn('hymn-1', title: 'أَبُونَا وائلي', audioPath: 'seed/1.wav'),
        hymn('hymn-2', title: 'لحن الصوم', audioPath: 'seed/2.wav'),
      ],
    );

    await pumpLibrary(tester);

    await tester.enterText(find.byKey(const Key('hymnSearchField')), 'ابونا');
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('hymnTile_hymn-1')), findsOneWidget);
    expect(find.byKey(const Key('hymnTile_hymn-2')), findsNothing);
    expect(find.text('أَبُونَا وائلي'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('hymnSearchField')), 'صوم');
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('hymnTile_hymn-1')), findsNothing);
    expect(find.byKey(const Key('hymnTile_hymn-2')), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('hymnSearchField')),
      'غير موجود',
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('libraryNoResults')), findsOneWidget);
  });

  testWidgets('the connectivity badge follows the live service state', (
    tester,
  ) async {
    remote.payload = catalog(hymns: [hymn('hymn-1', audioPath: 'seed/1.wav')]);

    await pumpLibrary(tester);

    expect(find.text('متصل الآن'), findsOneWidget);
    expect(find.byKey(const Key('connectivityBadge')), findsOneWidget);

    connectivity.setOnline(false);
    await tester.pumpAndSettle();

    expect(find.text('غير متصل'), findsOneWidget);
    expect(find.text('متصل الآن'), findsNothing);

    // Cached hymns stay readable while offline.
    expect(find.byKey(const Key('hymnTile_hymn-1')), findsOneWidget);
  });

  testWidgets('a completed download shows the offline indicator', (
    tester,
  ) async {
    remote.payload = catalog(hymns: [hymn('hymn-1', audioPath: 'seed/1.wav')]);
    await repository.saveDownload(
      const HymnDownload(
        hymnId: 'hymn-1',
        audioPath: 'seed/1.wav',
        localPath: '/docs/hymn-1.wav',
        fileSizeBytes: 2048,
        receivedBytes: 2048,
        state: DownloadState.completed,
      ),
    );

    await pumpLibrary(tester);

    expect(find.byKey(const Key('hymnDownload_hymn-1')), findsOneWidget);
    expect(find.text('متاح دون إنترنت'), findsOneWidget);
    expect(find.byIcon(Icons.offline_pin_rounded), findsOneWidget);
  });

  testWidgets('a failed download offers a retry action', (tester) async {
    remote.payload = catalog(hymns: [hymn('hymn-1', audioPath: 'seed/1.wav')]);
    await repository.saveDownload(
      const HymnDownload(
        hymnId: 'hymn-1',
        audioPath: 'seed/1.wav',
        fileSizeBytes: 2048,
        receivedBytes: 512,
        state: DownloadState.failed,
        errorMessage: 'offline',
      ),
    );

    await pumpLibrary(tester);

    expect(find.byKey(const Key('hymnDownload_hymn-1')), findsOneWidget);
    expect(find.byTooltip('إعادة التنزيل'), findsOneWidget);
  });

  testWidgets('tapping a hymn requests the detail screen', (tester) async {
    remote.payload = catalog(hymns: [hymn('hymn-1', audioPath: 'seed/1.wav')]);
    Hymn? opened;

    await pumpLibrary(tester, onOpenHymn: (hym) => opened = hym);

    await tester.tap(find.byKey(const Key('hymnTile_hymn-1')));
    await tester.pumpAndSettle();

    expect(opened?.id, 'hymn-1');
  });
}

class RemoteFixture {
  const RemoteFixture({
    required this.stages,
    required this.occasions,
    required this.hymns,
  });

  final List<HymnStage> stages;
  final List<HymnOccasion> occasions;
  final List<Hymn> hymns;
}
