import 'package:al7an_app/core/theme/app_theme.dart';
import 'package:al7an_app/features/hymns/application/hymn_reader_controller.dart';
import 'package:al7an_app/features/hymns/data/app_database.dart';
import 'package:al7an_app/features/hymns/data/hymn_repository.dart';
import 'package:al7an_app/features/hymns/presentation/hymn_detail_screen.dart';
import 'package:al7an_app/l10n/generated/app_localizations.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fake_hymn_remote.dart';

void main() {
  late AppDatabase database;
  late HymnRepository repository;
  late HymnReaderController controller;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = HymnRepository(
      database: database,
      remote: FakeHymnCatalogRemote(),
    );
    controller = HymnReaderController(repository: repository);
  });

  tearDown(() async {
    await database.close();
  });

  Future<void> pumpDetail(
    WidgetTester tester, {
    required HymnReaderController reader,
    double width = 1100,
  }) async {
    tester.view.physicalSize = Size(width, 1600);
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
          hymn: hymn('hymn-1', title: 'لحن القداس'),
          controller: reader,
          stageName: 'المرحلة الأولى',
          occasionName: 'عيد الميلاد',
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('three panels render with correct directions and Coptic font', (
    tester,
  ) async {
    await pumpDetail(tester, reader: controller);

    expect(find.byKey(const Key('copticPanel')), findsOneWidget);
    expect(find.byKey(const Key('transliterationPanel')), findsOneWidget);
    expect(find.byKey(const Key('arabicPanel')), findsOneWidget);

    final coptic = tester.widget<SelectableText>(
      find.byKey(const Key('copticText')),
    );
    final transliteration = tester.widget<SelectableText>(
      find.byKey(const Key('transliterationText')),
    );
    final arabic = tester.widget<SelectableText>(
      find.byKey(const Key('arabicText')),
    );

    expect(coptic.textDirection, TextDirection.ltr);
    expect(transliteration.textDirection, TextDirection.ltr);
    expect(arabic.textDirection, TextDirection.rtl);
    expect(coptic.style?.fontFamily, 'NotoSansCoptic');
    expect(transliteration.style?.fontFamily, isNot('NotoSansCoptic'));
  });

  testWidgets('each column visibility toggle hides its panel', (tester) async {
    await pumpDetail(tester, reader: controller);

    await tester.tap(find.byKey(const Key('toggleCoptic')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('copticPanel')), findsNothing);
    expect(find.byKey(const Key('transliterationPanel')), findsOneWidget);
    expect(find.byKey(const Key('arabicPanel')), findsOneWidget);

    await tester.tap(find.byKey(const Key('toggleArabic')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('arabicPanel')), findsNothing);
    expect(find.byKey(const Key('transliterationPanel')), findsOneWidget);

    await tester.tap(find.byKey(const Key('toggleTransliteration')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('transliterationPanel')), findsNothing);
    expect(
      find.text('اختر عموداً واحداً على الأقل لعرض النص.'),
      findsOneWidget,
    );
  });

  testWidgets('font size changes and persists for the next reader', (
    tester,
  ) async {
    await pumpDetail(tester, reader: controller);

    expect(find.text('20'), findsOneWidget);
    await tester.tap(find.byKey(const Key('increaseFont')));
    await tester.pumpAndSettle();

    expect(find.text('22'), findsOneWidget);
    expect(
      tester
          .widget<SelectableText>(find.byKey(const Key('copticText')))
          .style
          ?.fontSize,
      22,
    );
    expect(await repository.readSetting(HymnReaderController.fontKey), '22');

    // Rebuild the screen with a fresh controller, as if the app restarted.
    await tester.pumpWidget(const SizedBox.shrink());
    final restored = HymnReaderController(repository: repository);
    await pumpDetail(tester, reader: restored);

    expect(find.text('22'), findsOneWidget);
    expect(
      tester
          .widget<SelectableText>(find.byKey(const Key('copticText')))
          .style
          ?.fontSize,
      22,
    );
  });

  testWidgets('a narrow layout uses tabs for the visible columns', (
    tester,
  ) async {
    await pumpDetail(tester, reader: controller, width: 420);

    expect(find.byType(TabBar), findsOneWidget);
    expect(find.byType(Tab), findsNWidgets(3));

    await tester.tap(find.byKey(const Key('toggleArabic')));
    await tester.pumpAndSettle();

    expect(find.byType(Tab), findsNWidgets(2));
  });
}
