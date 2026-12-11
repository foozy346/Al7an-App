import 'package:al7an_app/app.dart';
import 'package:al7an_app/features/auth/domain/app_user.dart';
import 'package:al7an_app/features/auth/presentation/sign_in_screen.dart';
import 'package:al7an_app/features/home/presentation/admin_home_screen.dart';
import 'package:al7an_app/features/home/presentation/home_screen.dart';
import 'package:al7an_app/features/home/presentation/placeholder_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_auth_repository.dart';

Future<void> pumpApp(
  WidgetTester tester,
  FakeAuthRepository repository, {
  ThemeMode themeMode = ThemeMode.system,
}) async {
  await tester.pumpWidget(
    Al7anApp(authRepository: repository, themeMode: themeMode),
  );
  await tester.pumpAndSettle();
}

Future<void> submitSignIn(
  WidgetTester tester, {
  String email = 'user@al7an.test',
  String password = 'Password123!',
}) async {
  await tester.enterText(find.byKey(const Key('signInEmailField')), email);
  await tester.enterText(
    find.byKey(const Key('signInPasswordField')),
    password,
  );
  await tester.tap(find.byKey(const Key('signInSubmitButton')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the Arabic sign-in screen when there is no session', (
    tester,
  ) async {
    await pumpApp(tester, FakeAuthRepository());

    expect(find.byType(SignInScreen), findsOneWidget);
    expect(find.text('تسجيل الدخول'), findsWidgets);
    expect(find.byKey(const Key('signInEmailField')), findsOneWidget);
  });

  testWidgets('admin sign-in routes to the admin home screen', (tester) async {
    final repository = FakeAuthRepository(signInUser: adminUser);
    await pumpApp(tester, repository);

    await submitSignIn(tester, email: adminUser.email);

    expect(repository.signInCalls, 1);
    expect(find.byType(AdminHomeScreen), findsOneWidget);
    expect(find.byKey(const Key('adminHomeScreen')), findsOneWidget);
    expect(find.text('لوحة الإدارة'), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);
  });

  testWidgets('regular user sign-in routes to the home screen', (tester) async {
    final repository = FakeAuthRepository(signInUser: regularUser);
    await pumpApp(tester, repository);

    await submitSignIn(tester, email: regularUser.email);

    expect(repository.signInCalls, 1);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byKey(const Key('statusBadge')), findsOneWidget);
    expect(find.byType(AdminHomeScreen), findsNothing);
  });

  testWidgets('an existing admin session restores to admin home', (
    tester,
  ) async {
    final repository = FakeAuthRepository(restoreUser: adminUser);
    await pumpApp(tester, repository);

    expect(repository.restoreCalls, 1);
    expect(find.byType(AdminHomeScreen), findsOneWidget);
    expect(find.byType(SignInScreen), findsNothing);
  });

  testWidgets('an existing user session restores to user home', (tester) async {
    final repository = FakeAuthRepository(restoreUser: regularUser);
    await pumpApp(tester, repository);

    expect(repository.restoreCalls, 1);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(SignInScreen), findsNothing);
  });

  testWidgets('invalid credentials keep the user on sign-in with an error', (
    tester,
  ) async {
    final repository = FakeAuthRepository(
      signInFailure: const AuthFailure(AuthFailureCode.invalidCredentials),
    );
    await pumpApp(tester, repository);

    await submitSignIn(tester, email: 'wrong@al7an.test');

    expect(find.byType(SignInScreen), findsOneWidget);
    expect(find.byKey(const Key('signInError')), findsOneWidget);
    expect(
      find.text('البريد الإلكتروني أو كلمة المرور غير صحيحة.'),
      findsOneWidget,
    );
  });

  testWidgets('signing out of the admin home returns to sign-in', (
    tester,
  ) async {
    final repository = FakeAuthRepository(restoreUser: adminUser);
    await pumpApp(tester, repository);

    await tester.tap(find.byKey(const Key('adminSignOutButton')));
    await tester.pumpAndSettle();

    expect(repository.signOutCalls, 1);
    expect(find.byType(SignInScreen), findsOneWidget);
  });

  testWidgets('a tile opens its placeholder screen', (tester) async {
    final repository = FakeAuthRepository(restoreUser: regularUser);
    await pumpApp(tester, repository);

    await tester.tap(find.byKey(const Key('homeTile_coptic')));
    await tester.pumpAndSettle();

    expect(find.byType(PlaceholderScreen), findsOneWidget);
    expect(find.byKey(const Key('placeholderScreen')), findsOneWidget);
    expect(find.text('دروس اللغة القبطية'), findsWidgets);
    expect(find.text('قريباً'), findsWidgets);
  });
}
