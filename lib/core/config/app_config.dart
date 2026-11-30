/// Global configuration for VeilCircle, supporting instant Demo Mode and
/// live Supabase backend credentials via `--dart-define` or in-app settings.
class AppConfig {
  const AppConfig._();

  static const String appName = 'VeilCircle';
  static const String appTagline = 'Unveil the Moment. Keep the Streak.';

  static const String defaultSupabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: '',
  );

  static const String defaultSupabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: '',
  );

  static const String storageKeySnapshot = 'veil_circle_snapshot_v1';
  static const String storageKeySupabaseUrl = 'veil_circle_supabase_url_v1';
  static const String storageKeySupabaseAnon = 'veil_circle_supabase_anon_v1';

  static bool isValidSupabasePair(String url, String anonKey) {
    final trimmedUrl = url.trim();
    final trimmedKey = anonKey.trim();
    return trimmedUrl.startsWith('https://') &&
        trimmedUrl.contains('.supabase.co') &&
        trimmedKey.length > 20;
  }
}
