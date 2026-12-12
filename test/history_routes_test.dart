import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rukn/app.dart';
import 'package:rukn/core/routing/app_routes.dart';
import 'package:rukn/core/routing/app_router.dart';
import 'package:rukn/core/widgets/nav_dock.dart';
import 'package:rukn/features/spaces/space_model.dart';
import 'package:rukn/features/spaces/spaces_providers.dart';
import 'package:rukn/features/walkthrough/walkthrough_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Stage 5 — B6 detail routes: `/history/record/:historyId` and
/// `/history/price/:itemId?` are top-level routes pushed over the shell
/// (no dock). J-19: the record surface carries no edit/delete affordances.
void main() {
  Future<ProviderContainer> pumpApp(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({kWalkthroughSeenKey: true});
    await tester.pumpWidget(
      ProviderScope(
        // The guard-free test shell never emits spaces (empty stream);
        // an explicit [] lets the record screen resolve its space.
        overrides: [
          spacesProvider.overrideWith((ref) => Stream.value(const <Space>[])),
        ],
        child: const RuknApp(),
      ),
    );
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(tester.element(find.byType(RuknApp)));
  }

  testWidgets('unknown record id lands on the not-found state, off-shell', (
    tester,
  ) async {
    final container = await pumpApp(tester);
    container.read(routerProvider).go(AppRoutes.historyRecord('missing'));
    await tester.pumpAndSettle();

    expect(find.text('Record not found'), findsOneWidget);
    expect(find.text('Back to Purchase History'), findsOneWidget);
    // Pushed over the shell: the floating dock is not part of this route.
    expect(find.byType(NavDock), findsNothing);
    // J-19: immutable record — no edit/delete affordances exist.
    expect(find.byTooltip('Delete'), findsNothing);
    expect(find.byIcon(Icons.edit), findsNothing);
    expect(find.byIcon(Icons.delete), findsNothing);

    // Back button returns to the History branch (deep-linked, no pop).
    await tester.tap(find.text('Back to Purchase History'));
    await tester.pumpAndSettle();
    expect(find.text('No space yet'), findsOneWidget);
    expect(find.byType(NavDock), findsOneWidget);
  });

  testWidgets('price history without an item id shows the empty state', (
    tester,
  ) async {
    final container = await pumpApp(tester);
    container.read(routerProvider).go(AppRoutes.historyPrice);
    await tester.pumpAndSettle();

    expect(find.text('Price History'), findsOneWidget);
    expect(find.text('No price history yet'), findsOneWidget);
    expect(find.text('Open Shopping List'), findsOneWidget);
    expect(find.byType(NavDock), findsNothing);
  });
}
