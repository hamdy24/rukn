import 'package:supabase_flutter/supabase_flutter.dart';

/// Data-source contract for authentication (PR #2 review, clean
/// architecture): the repository depends on this abstraction, never on a
/// Supabase client. The app models the signed-in user with Supabase's
/// [User] / [AuthState] directly, so those types appear here.
abstract class AuthRemoteSource {
  /// Fires on sign-in / sign-out / token refresh.
  Stream<AuthState> get authStateChanges;

  User? get currentUser;

  Future<void> signIn({required String email, required String password});

  Future<void> signUp({required String email, required String password});

  /// Sends a password-reset link to [email] (U5a).
  Future<void> resetPassword({required String email});

  Future<void> signOut();
}
