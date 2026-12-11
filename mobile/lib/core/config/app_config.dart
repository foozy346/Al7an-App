import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Reads public Supabase configuration from `--dart-define` first, then `.env`.
class AppConfig {
  const AppConfig._();

  static String get supabaseUrl {
    const fromDefine = String.fromEnvironment('SUPABASE_URL');
    if (fromDefine.isNotEmpty) {
      return fromDefine;
    }
    return dotenv.env['SUPABASE_URL']?.trim() ?? '';
  }

  static String get supabaseAnonKey {
    const fromDefine = String.fromEnvironment('SUPABASE_ANON_KEY');
    if (fromDefine.isNotEmpty) {
      return fromDefine;
    }
    return dotenv.env['SUPABASE_ANON_KEY']?.trim() ?? '';
  }

  static bool get isConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
