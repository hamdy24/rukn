import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rukn/app.dart';
import 'package:rukn/core/l10n/locale_provider.dart';
import 'package:rukn/core/routing/app_routes.dart';
import 'package:rukn/core/routing/app_router.dart';
import 'package:rukn/core/theme/theme_mode_provider.dart';
import 'package:rukn/core/utils/currency.dart';
import 'package:rukn/core/widgets/button.dart';
import 'package:rukn/features/auth/auth_providers.dart';
import 'package:rukn/features/auth/auth_repository.dart';
import 'package:rukn/features/notifications/notification_prefs_screen.dart';
import 'package:rukn/features/notifications/notifications_providers.dart';
import 'package:rukn/features/spaces/space_model.dart';
import 'package:rukn/features/spaces/spaces_providers.dart';
import 'package:rukn/features/walkthrough/walkthrough_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeAuthRepository extends AuthRepository {
  _FakeAuthRepository()
    : super(
        SupabaseClient(
          'http://localhost',
          'test',
          authOptions: const AuthClientOptions(autoRefreshToken: false),
        ),
      );

  int signOutCalls = 0;
  String? savedDisplayName;
  Exception? errorToThrow;

  @override
  Future<void> signOut() async {
    signOutCalls++;
  }

  @override
  Future<void> updateUser({required String displayName}) async {
    if (errorToThrow != null) throw errorToThrow!;
    savedDisplayName = displayName;
  }
}

const _space = Space(
  id: 'abc',
  name: 'Al-Mansour',
  ownerId: 'u1',
  role: kRoleOwner,
  inviteCode: 'mk8r4p',
  currency: kCurrencyEgp,
);

void main() {
  late _FakeAuthRepository auth;

  Future<ProviderContainer> pumpApp(WidgetTester tester) async {
    auth = _FakeAuthRepository();
    SharedPreferences.setMockInitialValues({kWalkthroughSeenKey: true});
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentUserProvider.overrideWithValue(null),
          authRepositoryProvider.overrideWithValue(auth),
          spacesProvider.overrideWith((ref) => Stream.value(const [_space])),
        ],
        child: const RuknApp(),
      ),
    );
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(tester.element(find.byType(RuknApp)));
  }

  testWidgets('home gear opens real Settings; groups include J-10 replay', (
    tester,
  ) async {
    final container = await pumpApp(tester);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Account & personal preferences'), findsOneWidget);
    expect(find.text('Account'), findsOneWidget);
    expect(find.text('Preferences'), findsOneWidget);
    expect(find.text('Active Household Space'), findsOneWidget);
    expect(find.text('About Rukn'), findsOneWidget);
    expect(find.text('Notification Preferences'), findsOneWidget);
    expect(find.text('Replay intro'), findsOneWidget);
    expect(find.text('Google Sign-In'), findsOneWidget);
    expect(find.text('Synced'), findsOneWidget);

    // J-10: replay row resets the flag and reopens the walkthrough.
    await tester.tap(find.text('Replay intro'));
    await tester.pumpAndSettle();
    expect(container.read(walkthroughSeenProvider).value, false);
    expect(find.byType(RuknApp), findsOneWidget);
  });

  testWidgets('sign-out asks for confirmation before calling auth', (
    tester,
  ) async {
    final container = await pumpApp(tester);
    container.read(routerProvider).go(AppRoutes.settings);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Sign out'));
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Sign out of Rukn?'), findsOneWidget);
    expect(auth.signOutCalls, 0);

    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(PillButton, 'Sign out'),
      ),
    );
    await tester.pumpAndSettle();
    expect(auth.signOutCalls, 1);
  });

  testWidgets('profile overview shows identity card and account details', (
    tester,
  ) async {
    final container = await pumpApp(tester);
    container.read(routerProvider).go(AppRoutes.settingsProfile);
    await tester.pumpAndSettle();

    expect(find.text('Edit Profile'), findsOneWidget);
    expect(find.text('Account Details'), findsOneWidget);
    expect(find.text('Display Name'), findsOneWidget);
    expect(find.text('Email address'), findsOneWidget);
    expect(find.text('Sign-in Method'), findsOneWidget);
    expect(find.text('Household Spaces'), findsOneWidget);
    expect(find.text('Open Spaces'), findsOneWidget);
  });

  testWidgets('edit profile validates empty name then saves display name', (
    tester,
  ) async {
    final container = await pumpApp(tester);
    container.read(routerProvider).go(AppRoutes.settingsProfileEdit);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.widgetWithText(PillButton, 'Save Changes'));
    await tester.tap(find.widgetWithText(PillButton, 'Save Changes'));
    await tester.pumpAndSettle();
    expect(find.text('Display name cannot be empty.'), findsOneWidget);
    expect(auth.savedDisplayName, isNull);

    await tester.enterText(find.byType(TextFormField).first, 'Sarah Mansour');
    await tester.ensureVisible(find.widgetWithText(PillButton, 'Save Changes'));
    await tester.tap(find.widgetWithText(PillButton, 'Save Changes'));
    await tester.pumpAndSettle();

    expect(auth.savedDisplayName, 'Sarah Mansour');
    expect(find.text('Profile updated successfully.'), findsOneWidget);
  });

  testWidgets('language & appearance persists locale and theme mode', (
    tester,
  ) async {
    final container = await pumpApp(tester);
    container.read(routerProvider).go(AppRoutes.settingsLanguage);
    await tester.pumpAndSettle();

    expect(find.text('Language & Theme'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('العربية'), findsOneWidget);
    expect(find.text('System'), findsOneWidget);

    // Theme first while still EN, then switch locale to AR.
    await tester.ensureVisible(find.text('Dark'));
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(container.read(themeModeProvider).value, ThemeMode.dark);

    await tester.ensureVisible(find.text('العربية'));
    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();
    expect(container.read(localeProvider).value?.languageCode, 'ar');
  });

  testWidgets('notification prefs: urgent + mute switches reuse the provider', (
    tester,
  ) async {
    final container = await pumpApp(tester);
    container.read(routerProvider).go(AppRoutes.notifications);
    await tester.pumpAndSettle();

    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('Priority Filter'), findsOneWidget);
    expect(find.text('URGENT-only notifications'), findsOneWidget);
    expect(find.text('Mute per Space'), findsOneWidget);
    expect(find.text('Al-Mansour'), findsOneWidget);
    expect(find.text('Push Notifications'), findsOneWidget);
    expect(find.text('Planned'), findsOneWidget);

    // Switch semantics (checked state) drive the existing notifier.
    final urgentSwitch = find.byKey(kPrefUrgentSwitchKey);
    await tester.tap(urgentSwitch);
    await tester.pumpAndSettle();
    expect(container.read(notificationPrefsProvider).value?.urgentOnly, true);

    final muteSwitch = find.byKey(Key('${kPrefMuteKeyPrefix}Al-Mansour'));
    await tester.tap(muteSwitch);
    await tester.pumpAndSettle();
    expect(
      container.read(notificationPrefsProvider).value?.isMuted('abc'),
      true,
    );
    expect(find.text('Preferences saved to your account.'), findsOneWidget);
  });
}
