import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth_remote_source.dart';

/// Email/password authentication against Supabase Auth.
///
/// Domain-facing facade over [AuthRemoteSource] (PR #2 review, clean
/// architecture): the repository no longer constructs or holds a Supabase
/// client.
///
/// Google Sign-In (second path of FR-AUTH-01) is deferred until OAuth
/// client IDs are supplied from hamdy.
class AuthRepository {
  AuthRepository(this._remoteSource);

  final AuthRemoteSource _remoteSource;

  /// Fires on sign-in / sign-out / token refresh.
  Stream<AuthState> get authStateChanges => _remoteSource.authStateChanges;

  User? get currentUser => _remoteSource.currentUser;

  Future<void> signIn({required String email, required String password}) =>
      _remoteSource.signIn(email: email, password: password);

  Future<void> signUp({required String email, required String password}) =>
      _remoteSource.signUp(email: email, password: password);

  /// Sends a password-reset link to [email] (U5a).
  Future<void> resetPassword({required String email}) =>
      _remoteSource.resetPassword(email: email);

  Future<void> signOut() => _remoteSource.signOut();
}
