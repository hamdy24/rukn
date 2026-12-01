import 'package:supabase_flutter/supabase_flutter.dart';

/// Email/password authentication against Supabase Auth.
///
/// Google Sign-In (second path of FR-AUTH-01) is deferred until OAuth
/// client IDs are supplied from hamdy.
class AuthRepository {
  AuthRepository(this._client);

  final SupabaseClient _client;

  GoTrueClient get _auth => _client.auth;

  /// Fires on sign-in / sign-out / token refresh.
  Stream<AuthState> get authStateChanges => _auth.onAuthStateChange;

  User? get currentUser => _auth.currentUser;

  Future<void> signIn({required String email, required String password}) =>
      _auth.signInWithPassword(email: email, password: password);

  Future<void> signUp({required String email, required String password}) =>
      _auth.signUp(email: email, password: password);

  /// Sends a password-reset link to [email] (U5a).
  Future<void> resetPassword({required String email}) =>
      _auth.resetPasswordForEmail(email);

  Future<void> signOut() => _auth.signOut();
}
