import 'package:al7an_app/app.dart';
import 'package:al7an_app/core/config/app_config.dart';
import 'package:al7an_app/core/theme/app_theme.dart';
import 'package:al7an_app/features/auth/data/auth_repository.dart';
import 'package:al7an_app/features/hymns/application/hymn_dependencies.dart';
import 'package:al7an_app/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {
    // `--dart-define` values are still supported when .env is absent.
  }

  if (!AppConfig.isConfigured) {
    runApp(const _ConfigurationErrorApp());
    return;
  }

  try {
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      publishableKey: AppConfig.supabaseAnonKey,
    );
  } catch (_) {
    runApp(const _ConfigurationErrorApp());
    return;
  }

  runApp(
    Al7anApp(
      authRepository: SupabaseAuthRepository(Supabase.instance.client),
      hymns: await HymnDependencies.live(Supabase.instance.client),
    ),
  );
}

class _ConfigurationErrorApp extends StatelessWidget {
  const _ConfigurationErrorApp();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      home: Builder(
        builder: (context) {
          final l10n = AppLocalizations.of(context);
          return Scaffold(
            body: SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.settings_suggest_rounded,
                        size: 64,
                        color: AppPalette.navy,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        l10n.configurationTitle,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        l10n.configurationBody,
                        textAlign: TextAlign.center,
                        style: const TextStyle(height: 1.7),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
