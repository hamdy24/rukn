import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rukn/app.dart';
import 'package:rukn/features/walkthrough/walkthrough_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('App shell renders dashboard entries', (tester) async {
    SharedPreferences.setMockInitialValues({kWalkthroughSeenKey: true});
    await tester.pumpWidget(const ProviderScope(child: RuknApp()));
    await tester.pumpAndSettle();

    expect(find.text('Rukn'), findsOneWidget);
    // The floating dock labels only the active pill; inactive destinations
    // are icon-only with their label as tooltip (replaces NavigationBar,
    // which rendered all four labels as text).
    expect(find.text('Home'), findsOneWidget);
    expect(find.byTooltip('Inventory'), findsOneWidget);
    expect(find.byTooltip('Shopping'), findsOneWidget);
    expect(find.byTooltip('History'), findsOneWidget);
    // Spaces moved from the old "Around the home" link row to the masthead
    // space switcher (J-20 IA) — Stage 6: the masthead opens the B3
    // quick-switch sheet ("Manage all" inside it opens Spaces).
    await tester.tap(find.text('Rukn'));
    // Bounded pumps: the sheet slides in with a non-spring animation and
    // the spaces list behind it is a static skeleton (no spinners).
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Switch Space'), findsOneWidget);
    expect(find.text('Manage all'), findsOneWidget);
  });

  testWidgets('First launch shows the walkthrough with skip', (tester) async {
    SharedPreferences.setMockInitialValues({kWalkthroughSeenKey: false});
    await tester.pumpWidget(const ProviderScope(child: RuknApp()));
    await tester.pumpAndSettle();

    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
    expect(find.text('Welcome to Rukn'), findsOneWidget);
    // The dashboard's nav bar must not be reachable before the intro.
    expect(find.text('Inventory'), findsNothing);

    // Walk all four pages: Next advances, the last page offers Get
    // Started, and finishing marks the flag (the dock returns).
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('The list writes itself'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('A ledger that never forgets'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Get Started'), findsOneWidget);
    expect(find.text('Next'), findsNothing);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    expect(find.text('Skip'), findsNothing);
    expect(find.byTooltip('Inventory'), findsOneWidget);
  });
}
