import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rukn/app.dart';
import 'package:rukn/core/widgets/nav_dock.dart';
import 'package:rukn/features/walkthrough/walkthrough_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Stage 3 — floating dock wiring: the shell replaces NavigationBar with
/// NavDock over an `extendBody` body, keeps branch routing, clears the
/// system inset, and holds scroll content clear of the pill by the design's
/// `pb-24`. Stage 4b Commit C drops the inventory AppBar/FAB (the B4
/// design puts the headline and the Add pill in the page header), so the
/// branch test only tracks the dock.
void main() {
  Future<void> pumpApp(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({kWalkthroughSeenKey: true});
    await tester.pumpWidget(const ProviderScope(child: RuknApp()));
    await tester.pumpAndSettle();
  }

  Finder shellScaffold() => find
      .ancestor(of: find.byType(NavDock), matching: find.byType(Scaffold))
      .first;

  Finder pill() => find
      .descendant(of: find.byType(NavDock), matching: find.byType(DecoratedBox))
      .first;

  testWidgets('shell floats the NavDock over the body (no NavigationBar)', (
    tester,
  ) async {
    await pumpApp(tester);

    expect(find.byType(NavDock), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    final shell = tester.widget<Scaffold>(shellScaffold());
    expect(
      shell.extendBody,
      isTrue,
      reason: 'content must scroll under the floating dock (design z-20)',
    );

    // Active pill carries its label; the other destinations are icon-only
    // with the label exposed as a tooltip.
    expect(find.text('Home'), findsOneWidget);
    expect(find.byTooltip('Inventory'), findsOneWidget);
    expect(find.byTooltip('Shopping'), findsOneWidget);
    expect(find.byTooltip('History'), findsOneWidget);
  });

  testWidgets('tapping a destination switches the branch under the dock', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.byTooltip('Inventory'));
    // Bounded pumps: branch screens show indeterminate loaders in the test
    // environment, so pumpAndSettle would spin until it times out.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // The pill follows the branch and Home demotes to a tooltip. The B4
    // headline header only renders once Spaces resolve (loading spinner in
    // this test env), and the design has no AppBar — the dock is the only
    // 'Inventory' text here.
    expect(find.text('Inventory'), findsOneWidget);
    expect(find.byType(AppBar), findsNothing);
    expect(find.byTooltip('Home'), findsOneWidget);
    expect(find.text('Home'), findsNothing);
  });

  testWidgets('dock sits above the system gesture inset', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    tester.view.padding = const FakeViewPadding(bottom: 34);
    addTearDown(tester.view.reset);

    await pumpApp(tester);

    final dock = tester.getRect(find.byType(NavDock));
    expect(
      dock.bottom,
      844 - 34,
      reason: 'SafeArea lifts the whole slot above the system inset',
    );
    // The pill sits a further 16px up (design bottom-4).
    expect(tester.getRect(pill()).bottom, 844 - 34 - 16);
  });

  testWidgets('home scroll content clears the dock by the design pb-24', (
    tester,
  ) async {
    await pumpApp(tester); // default test metrics: zero system inset

    final list = tester.widget<ListView>(find.byType(ListView).first);
    final bottom = (list.padding! as EdgeInsets).bottom;
    // Body bottom padding = dock slot height (56 pill + 16 inset = 72) under
    // extendBody, + the design's 24px gap = 96 = the page's `pb-24`.
    expect(bottom, 96);
  });

  testWidgets('inventory has no FAB / no AppBar — Add lives in the header', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.byTooltip('Inventory'));
    // Bounded pumps: branch screens show indeterminate loaders in the test
    // environment, so pumpAndSettle would spin until it times out.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // B4 design: the pre-refactor FAB + AppBar are gone; Add moved to the
    // header pill (rendered by test/inventory_routes_test.dart once Spaces
    // resolve — they stay loading in this unconfigured test env).
    expect(find.byType(FloatingActionButton), findsNothing);
    expect(find.byType(AppBar), findsNothing);
  });
}
