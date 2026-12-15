import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rukn/app.dart';
import 'package:rukn/core/routing/app_routes.dart';
import 'package:rukn/core/routing/app_router.dart';
import 'package:rukn/core/utils/currency.dart';
import 'package:rukn/features/auth/auth_providers.dart';
import 'package:rukn/features/notifications/notifications_providers.dart';
import 'package:rukn/features/spaces/space_model.dart';
import 'package:rukn/features/spaces/spaces_providers.dart';
import 'package:rukn/features/walkthrough/walkthrough_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final now = DateTime.now();
  const space = Space(
    id: 'abc',
    name: 'Al-Mansour',
    ownerId: 'u1',
    role: kRoleOwner,
    inviteCode: 'mk8r4p',
    currency: kCurrencyEgp,
  );
  final events = <ActivityEvent>[
    ActivityEvent(
      eventId: 'e1',
      spaceId: 'abc',
      itemId: 'i1',
      eventType: 'ITEM_ADDED',
      payload: const {'item_name': 'Whole Milk'},
      createdAt: now,
    ),
    ActivityEvent(
      eventId: 'e2',
      spaceId: 'abc',
      itemId: 'i2',
      eventType: 'ITEM_PURCHASED',
      payload: const {'item_name': 'Olive Oil'},
      createdAt: now.subtract(const Duration(hours: 1)),
    ),
    ActivityEvent(
      eventId: 'e3',
      spaceId: 'abc',
      eventType: 'MEMBER_JOINED',
      payload: const {'space_name': 'Al-Mansour'},
      createdAt: now.subtract(const Duration(days: 1)),
    ),
  ];

  testWidgets('B7 feed groups localized events and links notification prefs', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({kWalkthroughSeenKey: true});
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentUserProvider.overrideWithValue(null),
          spacesProvider.overrideWith((ref) => Stream.value(const [space])),
          activityProvider.overrideWith((ref, spaceId) => Stream.value(events)),
          spaceMembersProvider.overrideWith(
            (ref, spaceId) => Future.value(const <SpaceMember>[]),
          ),
        ],
        child: const RuknApp(),
      ),
    );
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(RuknApp)),
    );
    container.read(routerProvider).go(AppRoutes.activity);
    await tester.pumpAndSettle();

    expect(find.text('Activity'), findsOneWidget);
    expect(find.text('Al-Mansour · EGP'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Latest 50 events'), findsOneWidget);
    expect(find.text('Someone added Whole Milk'), findsOneWidget);
    expect(find.text('Someone purchased Olive Oil'), findsOneWidget);
    expect(find.text('Someone joined Al-Mansour'), findsOneWidget);
    expect(
      find.textContaining('Showing up to 50 most recent events'),
      findsOneWidget,
    );

    // J-12: prefs moved to their own route; the bell links there.
    await tester.tap(find.byTooltip('Notification Preferences'));
    await tester.pumpAndSettle();
    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('Priority Filter'), findsOneWidget);
  });

  testWidgets('B7 empty feed shows the design empty card', (tester) async {
    SharedPreferences.setMockInitialValues({kWalkthroughSeenKey: true});
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentUserProvider.overrideWithValue(null),
          spacesProvider.overrideWith((ref) => Stream.value(const [space])),
          activityProvider.overrideWith(
            (ref, spaceId) => Stream.value(const <ActivityEvent>[]),
          ),
        ],
        child: const RuknApp(),
      ),
    );
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(RuknApp)),
    );
    container.read(routerProvider).go(AppRoutes.activity);
    await tester.pumpAndSettle();

    expect(find.text('No activity yet'), findsOneWidget);
    expect(
      find.text(
        'When household members add, edit, or purchase items in this Space, '
        'a chronological record appears here.',
      ),
      findsOneWidget,
    );
    expect(find.text('Open Inventory'), findsOneWidget);
  });
}
