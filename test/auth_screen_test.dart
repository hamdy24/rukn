import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rukn/core/widgets/button.dart';
import 'package:rukn/core/widgets/input_field.dart';
import 'package:rukn/features/auth/auth_providers.dart';
import 'package:rukn/features/auth/auth_repository.dart';
import 'package:rukn/features/auth/auth_screen.dart';
import 'package:rukn/l10n/generated/app_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// In-memory AuthRepository: no network, records calls, and can flip the
/// "session came back" outcome that drives the Confirm-Email path.
class _FakeAuthRepository extends AuthRepository {
  _FakeAuthRepository()
    : super(
        SupabaseClient(
          'https://example.supabase.co',
          'test-anon-key',
          // No token auto-refresh in tests: its periodic timer would
          // leak past teardown and fail the widget-test invariants.
          authOptions: const AuthClientOptions(autoRefreshToken: false),
        ),
      );

  bool signUpReturnsSession = true;
  int signUpCalls = 0;
  int resetCalls = 0;
  int resendCalls = 0;

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {}

  @override
  Future<bool> signUp({
    required String email,
    required String password,
    String? displayName,
  }) async {
    signUpCalls++;
    return signUpReturnsSession;
  }

  @override
  Future<void> resetPassword({required String email}) async {
    resetCalls++;
  }

  @override
  Future<void> resendConfirmation({required String email}) async {
    resendCalls++;
  }
}

void main() {
  Future<_FakeAuthRepository> pumpAuth(WidgetTester tester) async {
    final fake = _FakeAuthRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authRepositoryProvider.overrideWithValue(fake)],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const AuthScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return fake;
  }

  testWidgets('renders the B2 sign-in design by default', (tester) async {
    await pumpAuth(tester);

    expect(find.text('Welcome back'), findsOneWidget);
    expect(
      find.text('Sign in to open your shared household Space.'),
      findsOneWidget,
    );
    expect(find.byType(InputField), findsNWidgets(2));
    expect(find.widgetWithText(PillButton, 'Sign In'), findsOneWidget);
    // Google path is a live button now (no "Coming soon" badge, hamdy).
    expect(
      find.widgetWithText(ElevatedButton, 'Google Sign-In'),
      findsOneWidget,
    );
    expect(find.text('Coming soon'), findsNothing);
    expect(find.text('Create an account'), findsOneWidget);
  });

  testWidgets('validates fields with the design copy before submit', (
    tester,
  ) async {
    final fake = await pumpAuth(tester);

    await tester.tap(find.widgetWithText(PillButton, 'Sign In'));
    await tester.pump();
    expect(find.text('Email address is required.'), findsOneWidget);
    expect(find.text('Password is required.'), findsOneWidget);
    expect(fake.signUpCalls, 0);

    await tester.enterText(find.byType(TextFormField).first, 'omar@');
    await tester.tap(find.widgetWithText(PillButton, 'Sign In'));
    await tester.pump();
    expect(
      find.text('Enter a valid email address, like omar@almansour.home.'),
      findsOneWidget,
    );
    expect(find.text('Email address is required.'), findsNothing);
  });

  testWidgets('toggles to the Create Account mode', (tester) async {
    await pumpAuth(tester);

    final createLink = find.text('Create an account');
    await tester.ensureVisible(createLink);
    await tester.pumpAndSettle();
    await tester.tap(createLink);
    await tester.pumpAndSettle();

    expect(find.text('Join your household'), findsOneWidget);
    // Full name, email, password, confirm password.
    expect(find.byType(InputField), findsNWidgets(4));
    // Header title + submit label share the design's string.
    expect(find.text('Create Account'), findsNWidgets(2));
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('Welcome back'), findsNothing);
  });

  testWidgets('sign-up enforces the design password rules', (tester) async {
    final fake = await pumpAuth(tester);
    final createLink = find.text('Create an account');
    await tester.ensureVisible(createLink);
    await tester.pumpAndSettle();
    await tester.tap(createLink);
    await tester.pumpAndSettle();

    final submit = find.widgetWithText(PillButton, 'Create Account');
    Future<void> tapSubmit() async {
      await tester.ensureVisible(submit);
      await tester.pumpAndSettle();
      await tester.tap(submit);
      await tester.pump();
    }

    // Empty submit: required email + weak password (empty fields match).
    await tapSubmit();
    expect(find.text('Email address is required.'), findsOneWidget);
    expect(
      find.text('Use at least 8 characters with a mix of letters and numbers.'),
      findsOneWidget,
    );
    expect(fake.signUpCalls, 0);

    // Weak but matching passwords → weak only, no mismatch.
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'layla@almansour.home',
    );
    await tester.enterText(find.byType(TextFormField).at(2), '12345');
    await tester.enterText(find.byType(TextFormField).at(3), '12345');
    await tapSubmit();
    expect(
      find.text('Use at least 8 characters with a mix of letters and numbers.'),
      findsOneWidget,
    );
    expect(
      find.text('Passwords do not match. Check both fields.'),
      findsNothing,
    );

    // Strong password, mismatched confirm → mismatch only.
    await tester.enterText(find.byType(TextFormField).at(2), 'HomePantry2026');
    await tester.enterText(find.byType(TextFormField).at(3), 'HomePantry2025');
    await tapSubmit();
    expect(
      find.text('Passwords do not match. Check both fields.'),
      findsOneWidget,
    );
    expect(
      find.text('Use at least 8 characters with a mix of letters and numbers.'),
      findsNothing,
    );

    // All valid → exactly one repository call; session returned means
    // the route guard would navigate — no success banner here.
    await tester.enterText(find.byType(TextFormField).at(3), 'HomePantry2026');
    await tapSubmit();
    expect(fake.signUpCalls, 1);
    expect(find.text('Account created!'), findsNothing);
    expect(find.text('Something went wrong'), findsNothing);
  });

  testWidgets('password visibility toggle flips the field', (tester) async {
    await pumpAuth(tester);

    expect(
      tester.widget<TextField>(find.byType(TextField).last).obscureText,
      isTrue,
    );

    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();

    expect(
      tester.widget<TextField>(find.byType(TextField).last).obscureText,
      isFalse,
    );
    expect(find.byTooltip('Hide password'), findsOneWidget);
  });

  testWidgets('forgot-password flow: form → sent view → back', (tester) async {
    final fake = await pumpAuth(tester);

    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();
    expect(find.text('Reset your password'), findsOneWidget);
    expect(find.text('Password Recovery'), findsOneWidget);
    expect(find.widgetWithText(PillButton, 'Send Reset Link'), findsOneWidget);

    // Empty email blocks the send.
    await tester.tap(find.widgetWithText(PillButton, 'Send Reset Link'));
    await tester.pump();
    expect(find.text('Email address is required.'), findsOneWidget);
    expect(fake.resetCalls, 0);

    await tester.enterText(
      find.byType(TextFormField).first,
      'omar@almansour.home',
    );
    await tester.tap(find.widgetWithText(PillButton, 'Send Reset Link'));
    await tester.pump();
    expect(fake.resetCalls, 1);
    expect(find.text('Reset email sent'), findsOneWidget);
    expect(
      find.textContaining('omar@almansour.home', findRichText: true),
      findsOneWidget,
    );

    // Resend shows the designed inline toast.
    final resend = find.widgetWithText(PillButton, 'Resend reset email');
    await tester.ensureVisible(resend);
    await tester.pumpAndSettle();
    await tester.tap(resend);
    await tester.pump();
    expect(fake.resetCalls, 2);
    expect(
      find.text('Reset email resent. Please check your inbox.'),
      findsOneWidget,
    );

    final back = find.widgetWithText(PillButton, 'Back to Sign In');
    await tester.ensureVisible(back);
    await tester.pumpAndSettle();
    await tester.tap(back);
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('sign-up without session → success banner → Confirm mode', (
    tester,
  ) async {
    final fake = await pumpAuth(tester);
    fake.signUpReturnsSession = false;

    final createLink = find.text('Create an account');
    await tester.ensureVisible(createLink);
    await tester.pumpAndSettle();
    await tester.tap(createLink);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'layla@almansour.home',
    );
    await tester.enterText(find.byType(TextFormField).at(2), 'HomePantry2026');
    await tester.enterText(find.byType(TextFormField).at(3), 'HomePantry2026');
    final submit = find.widgetWithText(PillButton, 'Create Account');
    await tester.ensureVisible(submit);
    await tester.pumpAndSettle();
    await tester.tap(submit);
    await tester.pump();

    expect(find.text('Account created!'), findsOneWidget);
    expect(find.text('Check your inbox'), findsNothing);

    await tester.tap(find.text('Open confirmation'));
    await tester.pumpAndSettle();
    expect(find.text('Confirm Email'), findsOneWidget); // header title
    expect(find.text('Check your inbox'), findsOneWidget);

    final resend = find.widgetWithText(PillButton, 'Resend confirmation email');
    await tester.ensureVisible(resend);
    await tester.pumpAndSettle();
    await tester.tap(resend);
    await tester.pump();
    expect(fake.resendCalls, 1);
    expect(
      find.text('Confirmation email resent. Check your inbox or spam folder.'),
      findsOneWidget,
    );

    final back = find.widgetWithText(PillButton, 'Back to Sign In');
    await tester.ensureVisible(back);
    await tester.pumpAndSettle();
    await tester.tap(back);
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
  });
}
