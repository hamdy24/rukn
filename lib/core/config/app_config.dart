/// Compile-time configuration passed via `--dart-define-from-file=config.json`.
///
/// The real `config.json` is gitignored (repo will be public).
/// Commit `config.example.json` as the template instead.
abstract final class AppConfig {
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabasePublishableKey =
      String.fromEnvironment('SUPABASE_ANON_KEY');

  static bool get hasSupabaseConfig =>
      supabaseUrl.isNotEmpty && supabasePublishableKey.isNotEmpty;
}
