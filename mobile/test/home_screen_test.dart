import 'package:al7an_app/app.dart';
import 'package:al7an_app/core/theme/app_theme.dart';
import 'package:al7an_app/features/home/presentation/home_screen.dart';
import 'package:al7an_app/features/home/presentation/widgets/menu_tile.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_auth_repository.dart';

Future<void> pumpHome(
  WidgetTester tester, {
  ThemeMode themeMode = ThemeMode.light,
}) async {
  tester.view.physicalSize = const Size(430, 1700);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    Al7anApp(
      authRepository: FakeAuthRepository(restoreUser: regularUser),
      themeMode: themeMode,
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('home shows the header, status badge, eight tiles and nav', (
    tester,
  ) async {
    await pumpHome(tester);

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('كنيسة مارجرجس الروماني'), findsOneWidget);
    expect(find.byKey(const Key('statusBadge')), findsOneWidget);
    expect(find.text('متصل الآن'), findsOneWidget);
    expect(find.byType(MenuTile), findsNWidgets(8));

    const titles = [
      'دروس اللغة القبطية',
      'ملفات الألحان',
      'الشروحات والمواد الطقسية',
      'المحفوظات والمراجعات',
      'مكتبة مركزية',
      'الحضور والغياب',
      'ملف إنجازي',
      'التسميعات',
    ];
    for (final title in titles) {
      expect(find.text(title), findsOneWidget, reason: 'missing tile: $title');
    }

    final navigationBar = tester.widget<NavigationBar>(
      find.byKey(const Key('homeBottomNav')),
    );
    expect(navigationBar.destinations.length, 4);
    expect(find.text('الرئيسية'), findsOneWidget);
    expect(find.text('مكتبة المعرفة'), findsOneWidget);
    expect(find.text('عن المدرسة'), findsOneWidget);
    expect(find.text('حسابي'), findsOneWidget);
  });

  testWidgets('home is Arabic, RTL and supports dark mode', (tester) async {
    await pumpHome(tester, themeMode: ThemeMode.dark);

    final context = tester.element(find.byType(HomeScreen));
    expect(Localizations.localeOf(context).languageCode, 'ar');
    expect(Directionality.of(context), TextDirection.rtl);
    expect(Theme.of(context).brightness, Brightness.dark);
    expect(Theme.of(context).scaffoldBackgroundColor, AppPalette.night);
  });

  testWidgets('the bottom navigation opens the library placeholder', (
    tester,
  ) async {
    await pumpHome(tester);

    await tester.tap(find.text('مكتبة المعرفة'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('placeholderScreen')), findsOneWidget);
    expect(find.text('مكتبة مركزية'), findsWidgets);
  });

  testWidgets('the account placeholder shows the signed-in user and sign out', (
    tester,
  ) async {
    await pumpHome(tester);

    await tester.tap(find.text('حسابي'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('placeholderScreen')), findsOneWidget);
    expect(find.text(regularUser.email), findsOneWidget);
    expect(find.byKey(const Key('placeholderSignOutButton')), findsOneWidget);
  });
}
