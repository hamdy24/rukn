import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rukn/app.dart';
import 'package:rukn/core/routing/app_routes.dart';
import 'package:rukn/core/routing/app_router.dart';
import 'package:rukn/core/utils/currency.dart';
import 'package:rukn/core/widgets/button.dart';
import 'package:rukn/core/widgets/nav_dock.dart';
import 'package:rukn/features/spaces/space_model.dart';
import 'package:rukn/features/spaces/spaces_providers.dart';
import 'package:rukn/features/spaces/spaces_repository.dart';
import 'package:rukn/features/walkthrough/walkthrough_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Records `updateSpace` calls instead of hitting Supabase (no backend in
/// widget tests — `spacesRepositoryProvider` throws when unconfigured).
class _FakeSpacesRepository extends SpacesRepository {
  // autoRefreshToken: false — GoTrue's constructor otherwise starts a
  // 10s periodic timer that trips the widget-test pending-timer invariant.
  _FakeSpacesRepository()
    : super(
        SupabaseClient(
          'http://localhost',
          'test',
          authOptions: const AuthClientOptions(autoRefreshToken: false),
        ),
      );

  int updateCalls = 0;
  String? lastSpaceId;
  String? lastName;
  String? lastCurrency;

  @override
  Future<Space> updateSpace({
    required String spaceId,
    required String name,
    required String currency,
  }) async {
    updateCalls++;
    lastSpaceId = spaceId;
    lastName = name;
    lastCurrency = currency;
    return Space(
      id: spaceId,
      name: name,
      ownerId: 'u1',
      role: kRoleOwner,
      inviteCode: 'mk8r4p',
      currency: currency,
    );
  }
}

/// Stage 6 — B3 Spaces routes: overview, create, join, details (found +
/// not-found), invite, and membership (dual cards with role-disabled
/// action + caption).
void main() {
  const ownerSpace = Space(
    id: 'abc',
    name: 'Al-Mansour',
    ownerId: 'u1',
    role: kRoleOwner,
    inviteCode: 'mk8r4p',
    currency: kCurrencyEgp,
  );
  const editorSpace = Space(
    id: 'def',
    name: 'Parents Home',
    ownerId: 'u1',
    role: kRoleEditor,
    inviteCode: 'q7w2e9',
    currency: kCurrencySar,
  );

  Future<ProviderContainer> pumpApp(
    WidgetTester tester,
    List<Space> spaces, {
    List<Override> overrides = const [],
  }) async {
    SharedPreferences.setMockInitialValues({kWalkthroughSeenKey: true});
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          spacesProvider.overrideWith((ref) => Stream.value(spaces)),
          ...overrides,
        ],
        child: const RuknApp(),
      ),
    );
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(tester.element(find.byType(RuknApp)));
  }

  testWidgets('overview: header, Create/Join actions, active + switch cards', (
    tester,
  ) async {
    final container = await pumpApp(tester, const [ownerSpace]);
    container.read(routerProvider).go(AppRoutes.spaces);
    await tester.pumpAndSettle();

    expect(find.text('Spaces'), findsOneWidget);
    expect(find.text('Settings · Shared households'), findsOneWidget);
    expect(find.widgetWithText(PillButton, 'Create Space'), findsOneWidget);
    // Active card: name, Active badge, invite code footer + Invite.
    expect(find.text('Al-Mansour'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);
    expect(find.text('Code: mk8r4p', findRichText: true), findsOneWidget);
    // Invite is the quiet chip-sized pill (not a PillButton).
    expect(find.text('Invite'), findsOneWidget);
    // Off-shell route: no floating dock.
    expect(find.byType(NavDock), findsNothing);
  });

  testWidgets('overview: empty state offers the official copy', (tester) async {
    final container = await pumpApp(tester, const []);
    container.read(routerProvider).go(AppRoutes.spaces);
    await tester.pumpAndSettle();

    expect(find.text('No household Spaces yet'), findsOneWidget);
    expect(
      find.text(
        'Create a new Space for your home or enter a 6-character code '
        'to join an existing one.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('quick-switch sheet: masthead opens it, Manage all navigates', (
    tester,
  ) async {
    await pumpApp(tester, const [ownerSpace]);
    // With a space present the masthead shows its name (the 'Rukn' app
    // title only appears when there is no space yet).
    await tester.tap(find.text('Al-Mansour'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Switch Space'), findsOneWidget);
    expect(find.text('Tap a household to make it active'), findsOneWidget);
    // Home already shows the shell dock behind the scrim, so the sheet's
    // own dock is hidden from the masthead entry (hamdy's fix for the
    // double-dock). Activity (pushed off-shell) still passes the default
    // and shows the sheet dock.
    expect(find.byType(NavDock), findsOneWidget);

    await tester.tap(find.text('Manage all'));
    await tester.pumpAndSettle();
    expect(find.text('Settings · Shared households'), findsOneWidget);
  });

  testWidgets('quick-switch sheet: 320px width holds Create/Join labels', (
    tester,
  ) async {
    // D-012: at 320px each action button gets ~138px, "Join with Code"
    // with icon + padding overflowed the row before PillButton learned to
    // ellipsize its label (hamdy's reported pixel overflow).
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await pumpApp(tester, const [ownerSpace]);
    await tester.tap(find.text('Al-Mansour'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Join with Code'), findsOneWidget);
    expect(find.text('Create Space'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('create: hero, name field, currency grid, submit', (
    tester,
  ) async {
    final container = await pumpApp(tester, const []);
    container.read(routerProvider).go(AppRoutes.spacesCreate);
    await tester.pumpAndSettle();

    expect(find.text('Start a household Space'), findsOneWidget);
    expect(find.text('Space name'), findsOneWidget);
    expect(find.text('Currency'), findsOneWidget);
    expect(find.text('EGP'), findsOneWidget);
    expect(find.text('SAR'), findsOneWidget);
    expect(find.text('USD'), findsOneWidget);
    expect(find.widgetWithText(PillButton, 'Create Space'), findsOneWidget);
  });

  testWidgets('join: hero, 6-character code field, submit', (tester) async {
    final container = await pumpApp(tester, const []);
    container.read(routerProvider).go(AppRoutes.spacesJoin);
    await tester.pumpAndSettle();

    expect(find.text('Enter join code'), findsOneWidget);
    expect(find.text('6-character code'), findsOneWidget);
    // The join submit is the design's in-button-spinner pill (not a
    // PillButton — it stays solid-primary while busy).
    expect(find.text('Join Space'), findsOneWidget);
  });

  testWidgets('details: identity, members card, invite + danger actions', (
    tester,
  ) async {
    final container = await pumpApp(tester, const [ownerSpace]);
    container.read(routerProvider).go(AppRoutes.spaceDetails('abc'));
    await tester.pumpAndSettle();

    expect(find.text('Space Details'), findsOneWidget);
    expect(find.text('Al-Mansour'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);
    expect(find.text('Household Members (0)'), findsOneWidget);
    expect(
      find.text('Everyone can view, update, and record purchases'),
      findsOneWidget,
    );
    expect(find.widgetWithText(PillButton, 'Invite Members'), findsOneWidget);
    expect(find.text('Leave or delete Space'), findsOneWidget);
    // Header Edit pill (J-3 resolved) opens Edit Space.
    expect(find.text('Edit'), findsOneWidget);
    // No Supabase in tests → no profiles → no remove affordance for self.
    expect(find.byTooltip('Remove'), findsNothing);

    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(find.text('Edit Space'), findsOneWidget);
  });

  testWidgets('details: unknown id lands on the not-found state', (
    tester,
  ) async {
    final container = await pumpApp(tester, const []);
    container.read(routerProvider).go(AppRoutes.spaceDetails('missing'));
    await tester.pumpAndSettle();

    expect(find.text('Space not found'), findsOneWidget);
    expect(
      find.text('This Space may have been deleted, or you may have left it.'),
      findsOneWidget,
    );
    expect(find.byType(NavDock), findsNothing);
  });

  testWidgets('invite: selectable code + Copy Code + Share Invitation', (
    tester,
  ) async {
    final container = await pumpApp(tester, const [ownerSpace]);
    container.read(routerProvider).go(AppRoutes.spaceInvite('abc'));
    await tester.pumpAndSettle();

    expect(find.text('Invite Members'), findsOneWidget);
    expect(find.text('Al-Mansour'), findsOneWidget);
    expect(find.text('INVITATION CODE'), findsOneWidget);
    expect(find.text('MK8R4P'), findsOneWidget);
    expect(find.widgetWithText(PillButton, 'Copy Code'), findsOneWidget);
    // Presence only — tapping would hit the OS share channel, which has no
    // implementation in widget tests.
    expect(find.widgetWithText(PillButton, 'Share Invitation'), findsOneWidget);
  });

  testWidgets('membership: owner sees both cards, Leave disabled + caption', (
    tester,
  ) async {
    final container = await pumpApp(tester, const [ownerSpace]);
    container.read(routerProvider).go(AppRoutes.spaceMembership('abc'));
    await tester.pumpAndSettle();

    expect(find.text('Membership & Removal'), findsOneWidget);
    // Both cards visible (B3 design parity — D-018).
    expect(find.text('Leave Al-Mansour'), findsOneWidget);
    expect(find.text('Delete Space Permanently'), findsOneWidget);
    // Leave is ineligible for owners: disabled pill + explanatory caption.
    final leave = tester.widget<PillButton>(
      find.widgetWithText(PillButton, 'Leave Space'),
    );
    expect(leave.onPressed, isNull);
    expect(
      find.text('Owners delete the Space instead of leaving it.'),
      findsOneWidget,
    );
    // Delete stays actionable for the owner.
    final del = tester.widget<PillButton>(
      find.widgetWithText(PillButton, 'Delete Space'),
    );
    expect(del.onPressed, isNotNull);
  });

  testWidgets('membership: editor sees both cards, Delete disabled + caption', (
    tester,
  ) async {
    final container = await pumpApp(tester, const [editorSpace]);
    container.read(routerProvider).go(AppRoutes.spaceMembership('def'));
    await tester.pumpAndSettle();

    expect(find.text('Membership & Removal'), findsOneWidget);
    // Both cards visible (B3 design parity — D-018).
    expect(find.text('Leave Parents Home'), findsOneWidget);
    expect(find.text('Delete Space Permanently'), findsOneWidget);
    // Delete is ineligible for editors: disabled pill + explanatory caption.
    final del = tester.widget<PillButton>(
      find.widgetWithText(PillButton, 'Delete Space'),
    );
    expect(del.onPressed, isNull);
    expect(find.text('Only the owner can delete this Space.'), findsOneWidget);
    // Leave stays actionable for the editor.
    final leave = tester.widget<PillButton>(
      find.widgetWithText(PillButton, 'Leave Space'),
    );
    expect(leave.onPressed, isNotNull);
  });

  testWidgets('edit: prefilled name, currency grid, Cancel + Save Changes', (
    tester,
  ) async {
    final container = await pumpApp(tester, const [ownerSpace]);
    container.read(routerProvider).go(AppRoutes.spaceEdit('abc'));
    await tester.pumpAndSettle();

    expect(find.text('Edit Space'), findsOneWidget);
    // Prefilled from the resolved space (seeded post-frame).
    expect(find.text('Al-Mansour'), findsOneWidget);
    expect(find.text('Space name'), findsOneWidget);
    expect(find.text('Currency'), findsOneWidget);
    // Code-only cells (the Create grid adds name sub-labels; Edit doesn't).
    expect(find.text('EGP'), findsOneWidget);
    expect(find.text('SAR'), findsOneWidget);
    expect(find.text('USD'), findsOneWidget);
    expect(
      find.text('Changing currency applies to new purchases only.'),
      findsOneWidget,
    );
    expect(find.widgetWithText(PillButton, 'Cancel'), findsOneWidget);
    expect(find.widgetWithText(PillButton, 'Save Changes'), findsOneWidget);
    // No saved banner before anything was saved.
    expect(find.text('Space details updated.'), findsNothing);
    // Off-shell route: no floating dock.
    expect(find.byType(NavDock), findsNothing);
  });

  testWidgets('edit: empty name shows the design validation error', (
    tester,
  ) async {
    final fake = _FakeSpacesRepository();
    final container = await pumpApp(
      tester,
      const [ownerSpace],
      overrides: [spacesRepositoryProvider.overrideWithValue(fake)],
    );
    container.read(routerProvider).go(AppRoutes.spaceEdit('abc'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField), '');
    await tester.tap(find.widgetWithText(PillButton, 'Save Changes'));
    await tester.pumpAndSettle();

    expect(find.text('Space name cannot be empty.'), findsOneWidget);
    expect(fake.updateCalls, 0);
  });

  testWidgets('edit: tapping another currency asks for confirmation', (
    tester,
  ) async {
    final fake = _FakeSpacesRepository();
    final container = await pumpApp(
      tester,
      const [ownerSpace],
      overrides: [spacesRepositoryProvider.overrideWithValue(fake)],
    );
    container.read(routerProvider).go(AppRoutes.spaceEdit('abc'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('SAR'));
    await tester.pumpAndSettle();

    expect(find.text('Change Space currency to SAR?'), findsOneWidget);
    // Rich-text body: old + new currency bold, concatenated plain text.
    expect(
      find.text(
        'Historical purchases will remain recorded in EGP and will not be '
        'converted or rewritten. New checkouts will use SAR.',
        findRichText: true,
      ),
      findsOneWidget,
    );
    // Confirmation gates the write — nothing saved yet.
    expect(fake.updateCalls, 0);

    // Cancel dismisses without saving (the form's own Cancel sits behind
    // the modal barrier, so only the dialog's is hit-testable).
    await tester.tap(find.widgetWithText(PillButton, 'Cancel').hitTestable());
    await tester.pumpAndSettle();
    expect(find.text('Change Space currency to SAR?'), findsNothing);
    expect(fake.updateCalls, 0);
  });

  testWidgets('edit: Confirm Change saves name + currency + banner', (
    tester,
  ) async {
    final fake = _FakeSpacesRepository();
    final container = await pumpApp(
      tester,
      const [ownerSpace],
      overrides: [spacesRepositoryProvider.overrideWithValue(fake)],
    );
    container.read(routerProvider).go(AppRoutes.spaceEdit('abc'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField), 'Al-Mansour Home');
    await tester.tap(find.text('SAR'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(PillButton, 'Confirm Change').hitTestable(),
    );
    await tester.pumpAndSettle();

    expect(find.text('Space details updated.'), findsOneWidget);
    expect(fake.updateCalls, 1);
    expect(fake.lastSpaceId, 'abc');
    expect(fake.lastName, 'Al-Mansour Home');
    expect(fake.lastCurrency, kCurrencySar);
  });

  testWidgets('edit: Save Changes persists the edited name', (tester) async {
    final fake = _FakeSpacesRepository();
    final container = await pumpApp(
      tester,
      const [ownerSpace],
      overrides: [spacesRepositoryProvider.overrideWithValue(fake)],
    );
    container.read(routerProvider).go(AppRoutes.spaceEdit('abc'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField), 'Renamed Space');
    await tester.tap(find.widgetWithText(PillButton, 'Save Changes'));
    await tester.pumpAndSettle();

    expect(find.text('Space details updated.'), findsOneWidget);
    expect(fake.updateCalls, 1);
    expect(fake.lastName, 'Renamed Space');
    expect(fake.lastCurrency, kCurrencyEgp);
  });
}
