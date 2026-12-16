import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth_remote_source.dart';

/// Supabase implementation of [AuthRemoteSource]: owns the client and the
/// GoTrue calls (PR #2 review, clean architecture).
class SupabaseAuthRemoteSource implements AuthRemoteSource {
  SupabaseAuthRemoteSource(this._client);

  final SupabaseClient _client;

  GoTrueClient get _auth => _client.auth;

  @override
  Stream<AuthState> get authStateChanges => _auth.onAuthStateChange;

  @override
  User? get currentUser => _auth.currentUser;

  @override
  Future<void> signIn({required String email, required String password}) =>
      _auth.signInWithPassword(email: email, password: password);

  @override
  Future<void> signUp({required String email, required String password}) =>
      _auth.signUp(email: email, password: password);

  @override
  Future<void> resetPassword({required String email}) =>
      _auth.resetPasswordForEmail(email);

  @override
  Future<void> signOut() => _auth.signOut();
}
