/// Build-time settings, passed with --dart-define-from-file=`config/<env>.json`.
/// Only public values belong here: the Supabase anon key is safe to ship because
/// row-level security protects the data. Never put service keys in the app.
abstract final class AppConfig {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static const environment = String.fromEnvironment('APP_ENV', defaultValue: 'development');

  /// Shown in Settings. Keep in step with pubspec.yaml (a test checks).
  static const version = '1.1.0';

  static bool get isConfigured => supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  static void assertConfigured() {
    if (supabaseUrl.isEmpty || supabaseAnonKey.isEmpty) {
      throw StateError(
        'SUPABASE_URL and SUPABASE_ANON_KEY are missing. '
        'Run with --dart-define-from-file=config/development.json',
      );
    }
  }
}
