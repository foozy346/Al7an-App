import 'package:al7an_app/core/router/app_router.dart';
import 'package:al7an_app/core/theme/app_theme.dart';
import 'package:al7an_app/features/auth/data/auth_repository.dart';
import 'package:al7an_app/features/auth/presentation/auth_controller.dart';
import 'package:al7an_app/features/hymns/application/hymn_dependencies.dart';
import 'package:al7an_app/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

class Al7anApp extends StatefulWidget {
  const Al7anApp({
    super.key,
    required this.authRepository,
    this.hymns,
    this.themeMode = ThemeMode.system,
  });

  final AuthRepository authRepository;
  final HymnDependencies? hymns;
  final ThemeMode themeMode;

  @override
  State<Al7anApp> createState() => _Al7anAppState();
}

class _Al7anAppState extends State<Al7anApp> {
  late final AuthController _authController;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _authController = AuthController(widget.authRepository);
    _router = createAppRouter(_authController, hymns: widget.hymns);
    _authController.initialize();
  }

  @override
  void dispose() {
    _router.dispose();
    _authController.dispose();
    widget.hymns?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      locale: const Locale('ar'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: widget.themeMode,
      routerConfig: _router,
    );
  }
}
