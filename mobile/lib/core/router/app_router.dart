import 'package:al7an_app/core/widgets/splash_screen.dart';
import 'package:al7an_app/features/auth/presentation/auth_controller.dart';
import 'package:al7an_app/features/auth/presentation/sign_in_screen.dart';
import 'package:al7an_app/features/home/presentation/admin_home_screen.dart';
import 'package:al7an_app/features/home/presentation/home_screen.dart';
import 'package:al7an_app/features/home/presentation/placeholder_screen.dart';
import 'package:al7an_app/features/hymns/application/hymn_dependencies.dart';
import 'package:al7an_app/features/hymns/presentation/hymn_detail_loader.dart';
import 'package:al7an_app/features/hymns/presentation/hymn_detail_screen.dart';
import 'package:al7an_app/features/hymns/presentation/library_screen.dart';
import 'package:al7an_app/features/hymns/presentation/storage_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

GoRouter createAppRouter(AuthController auth, {HymnDependencies? hymns}) {
  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: auth,
    redirect: (context, state) {
      final location = state.matchedLocation;

      if (auth.isInitializing) {
        return location == '/splash' ? null : '/splash';
      }

      final user = auth.user;
      final isLogin = location == '/login';
      final isSplash = location == '/splash';

      if (user == null) {
        return isLogin ? null : '/login';
      }

      final home = user.isAdmin ? '/admin' : '/home';

      if (isLogin || isSplash) {
        return home;
      }

      if (location.startsWith('/admin') && !user.isAdmin) {
        return '/home';
      }

      if (location.startsWith('/home') && user.isAdmin) {
        return '/admin';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => SignInScreen(controller: auth),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) =>
            HomeScreen(user: auth.user!, connectivity: hymns?.connectivity),
        routes: [
          GoRoute(
            path: 'section/:sectionId',
            builder: (context, state) => PlaceholderScreen(
              sectionId: state.pathParameters['sectionId'] ?? 'unknown',
              user: auth.user!,
              onSignOut: auth.signOut,
            ),
          ),
          GoRoute(
            path: 'hymns',
            builder: (context, state) {
              final dependencies = hymns;
              if (dependencies == null) {
                return PlaceholderScreen(
                  sectionId: 'hymns',
                  user: auth.user!,
                  onSignOut: auth.signOut,
                );
              }
              final controller = dependencies.createLibraryController();
              return LibraryScreen(
                controller: controller,
                connectivity: dependencies.connectivity,
                onOpenHymn: (hymn) => context.push(
                  '/home/hymns/${hymn.id}',
                  extra: HymnDetailArgs(
                    hymn: hymn,
                    stageName: controller.stageNameFor(hymn.stageId),
                    occasionName: controller.occasionNameFor(hymn.occasionId),
                  ),
                ),
                onOpenStorage: dependencies.downloadManager == null
                    ? null
                    : () => context.push('/home/hymns/storage'),
              );
            },
            routes: [
              GoRoute(
                path: 'storage',
                builder: (context, state) {
                  final dependencies = hymns;
                  if (dependencies?.downloadManager == null) {
                    return PlaceholderScreen(
                      sectionId: 'hymns',
                      user: auth.user!,
                      onSignOut: auth.signOut,
                    );
                  }
                  return StorageScreen(
                    manager: dependencies!.downloadManager!,
                    repository: dependencies.repository,
                  );
                },
              ),
              GoRoute(
                path: ':hymnId',
                builder: (context, state) {
                  final dependencies = hymns;
                  if (dependencies == null) {
                    return PlaceholderScreen(
                      sectionId: 'hymns',
                      user: auth.user!,
                      onSignOut: auth.signOut,
                    );
                  }
                  final extra = state.extra;
                  return HymnDetailLoader(
                    hymnId: state.pathParameters['hymnId'] ?? '',
                    repository: dependencies.repository,
                    audioController: dependencies.audioController,
                    initialArgs: extra is HymnDetailArgs ? extra : null,
                  );
                },
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/admin',
        builder: (context, state) =>
            AdminHomeScreen(user: auth.user!, onSignOut: auth.signOut),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Al7an')),
      body: Center(child: Text(state.error?.toString() ?? 'Not found')),
    ),
  );
}
