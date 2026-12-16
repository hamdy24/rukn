import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/app_config.dart';

/// The app's single Supabase client, wired in one place (the composition
/// root). Feature providers read it from here instead of touching
/// `Supabase.instance.client` themselves (PR #2 review, dependency
/// injection rule).
///
/// Throws when config.json is missing — callers that must tolerate an
/// unconfigured app check [AppConfig.hasSupabaseConfig] first and never
/// reach for this provider.
final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  if (!AppConfig.hasSupabaseConfig) {
    throw StateError('Supabase not configured (config.json missing)');
  }
  return Supabase.instance.client;
});
