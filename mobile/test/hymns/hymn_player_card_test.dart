import 'package:al7an_app/core/theme/app_theme.dart';
import 'package:al7an_app/features/hymns/application/hymn_reader_controller.dart';
import 'package:al7an_app/features/hymns/audio/hymn_audio_controller.dart';
import 'package:al7an_app/features/hymns/audio/hymn_playback_engine.dart';
import 'package:al7an_app/features/hymns/data/app_database.dart';
import 'package:al7an_app/features/hymns/data/hymn_repository.dart';
import 'package:al7an_app/features/hymns/presentation/hymn_detail_screen.dart';
import 'package:al7an_app/l10n/generated/app_localizations.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fake_hymn_remote.dart';
import '../support/fake_playback_engine.dart';

void main() {
  late AppDatabase database;
  late HymnRepository repository;
  late FakePlaybackEngine engine;
  late FakeAudioResolver resolver;
  late HymnAudioController audioController;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = HymnRepository(
      database: database,
      remote: FakeHymnCatalogRemote(),
    );
    engine = FakePlaybackEngine();
    resolver = FakeAudioResolver();
    audioController = HymnAudioController(engine: engine, resolver: resolver);
  });

  tearDown(() async {
    audioController.dispose();
    await Future<void>.delayed(Duration.zero);
    await database.close();
  });

  Future<void> pumpPlayer(WidgetTester tester) async {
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
        home: HymnDetailScreen(
          hymn: hymn('hymn-1', title: 'لحن القداس', audioPath: 'seed/1.wav'),
          controller: HymnReaderController(repository: repository),
          audioController: audioController,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the player card plays, changes speed and loops', (tester) async {
    await pumpPlayer(tester);

    expect(find.byKey(const Key('hymnPlayerCard')), findsOneWidget);
    expect(engine.loadedUri, resolver.uri);

    await tester.tap(find.byKey(const Key('playerPlayPause')));
    await tester.pumpAndSettle();
    expect(engine.playCalls, 1);
    expect(audioController.isPlaying, isTrue);

    await tester.tap(find.byKey(const Key('speed_1_25')));
    await tester.pumpAndSettle();
    expect(audioController.speed, 1.25);
    expect(engine.speed, 1.25);

    await tester.tap(find.byKey(const Key('loop_whole')));
    await tester.pumpAndSettle();
    expect(audioController.loopMode, HymnLoopMode.whole);
    expect(engine.looping, isTrue);
  });

  testWidgets('the segment editor validates and applies a segment', (
    tester,
  ) async {
    await pumpPlayer(tester);

    await tester.tap(find.byKey(const Key('loop_segment')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('markSegmentStart')), findsOneWidget);
    expect(find.byKey(const Key('segmentInvalid')), findsNothing);

    audioController.setSegmentDraftStart(const Duration(seconds: 10));
    audioController.setSegmentDraftEnd(const Duration(seconds: 25));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('applySegment')));
    await tester.pumpAndSettle();

    expect(audioController.loopMode, HymnLoopMode.segment);
    expect(audioController.segmentStart, const Duration(seconds: 10));
    expect(audioController.segmentEnd, const Duration(seconds: 25));
    expect(engine.position, const Duration(seconds: 10));
    expect(find.byKey(const Key('segmentInvalid')), findsNothing);
  });

  testWidgets('a hymn without audio shows the no-recording message', (
    tester,
  ) async {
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
        home: HymnDetailScreen(
          hymn: hymn('hymn-2', title: 'لحن بلا تسجيل'),
          controller: HymnReaderController(repository: repository),
          audioController: audioController,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('لا يوجد تسجيل صوتي لهذا اللحن.'), findsOneWidget);
    expect(find.byKey(const Key('playerPlayPause')), findsNothing);
  });
}
