import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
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

  /// Sign-in with Google. Firebase brokers the Google credential and
  /// Supabase keeps the session: the Firebase ID token is exchanged for a
  /// Supabase session via `signInWithIdToken`, so RLS and all app data
  /// stay on the Supabase user. (Phase 4 replaces the browser-redirect
  /// provider call with the native google_sign_in flow.)
  Future<void> signInWithGoogle() async {
    late final firebase_auth.UserCredential credential;
    try {
      credential = await firebase_auth.FirebaseAuth.instance.signInWithProvider(
        firebase_auth.GoogleAuthProvider(),
      );
    } on firebase_auth.FirebaseAuthException catch (e) {
      // Re-tag as Supabase's auth error type so the screen's failure
      // handling classifies it as an auth error instead of a network
      // fault. The message never renders: the UI shows ARB banner copy.
      throw AuthException(e.message ?? e.code);
    }
    final String? idToken = await credential.user?.getIdToken();
    if (idToken == null) {
      // Never rendered. The UI maps failures to ARB banner copy.
      throw StateError('google sign-in returned no id token');
    }
    await _auth.signInWithIdToken(
      provider: OAuthProvider.google,
      idToken: idToken,
    );
  }

  /// Creates the account. Returns `true` when a session came back
  /// immediately; `false` when the project requires email confirmation
  /// first (B2 "Account created!" → Confirm Email path).
  /// [displayName] lands in `raw_user_meta_data.display_name`, which the
  /// profiles trigger (migration 0001) copies into `profiles.display_name`.
  Future<bool> signUp({
    required String email,
    required String password,
    String? displayName,
  }) async {
    final res = await _auth.signUp(
      email: email,
      password: password,
      data: (displayName == null || displayName.isEmpty)
          ? null
          : {'display_name': displayName},
    );
    return res.session != null;
  }

  /// Sends a password-reset link to [email] (U5a).
  Future<void> resetPassword({required String email}) =>
      _auth.resetPasswordForEmail(email);

  /// Re-sends the email-confirmation link (B2 Confirm Email mode).
  Future<void> resendConfirmation({required String email}) =>
      _auth.resend(email: email, type: OtpType.signup);

  /// Updates the account's display name in `raw_user_meta_data`; the
  /// profiles trigger (migration 0001) keeps `profiles.display_name` in
  /// step. Stage 7 Edit Profile writes this field only (email is read-only
  /// in the design).
  Future<void> updateUser({required String displayName}) => _auth.updateUser(
    UserAttributes(data: {'display_name': displayName.trim()}),
  );

  Future<void> signOut() => _auth.signOut();
}
