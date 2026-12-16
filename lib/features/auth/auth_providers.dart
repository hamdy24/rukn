import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/config/app_config.dart';
import 'auth_repository.dart';
import 'supabase_auth_remote_source.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  if (!AppConfig.hasSupabaseConfig) {
    throw StateError('Supabase not configured (config.json missing)');
  }
  return AuthRepository(SupabaseAuthRemoteSource(Supabase.instance.client));
});

/// Current session user; null when signed out or Supabase unconfigured.
/// Watches the auth event stream so this recomputes on sign-in/out/refresh —
/// a plain Provider would cache its first (pre-sign-in) evaluation forever.
final currentUserProvider = Provider<User?>((ref) {
  if (!AppConfig.hasSupabaseConfig) return null;
  ref.watch(authStateChangesProvider); // re-read live state per auth event
  return ref.watch(authRepositoryProvider).currentUser;
});

/// Emits on every auth state change — drives the route guard.
/// Unconfigured Supabase yields an empty (never-emitting) stream.
final authStateChangesProvider = StreamProvider<AuthState>((ref) {
  if (!AppConfig.hasSupabaseConfig) return const Stream.empty();
  return ref.watch(authRepositoryProvider).authStateChanges;
});
