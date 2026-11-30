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
    expect(find.text('Inventory'), findsOneWidget);
    expect(find.text('Shopping'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Spaces'), findsOneWidget);
  });

  testWidgets('First launch shows the walkthrough with skip',
      (tester) async {
    SharedPreferences.setMockInitialValues({kWalkthroughSeenKey: false});
    await tester.pumpWidget(const ProviderScope(child: RuknApp()));
    await tester.pumpAndSettle();

    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
    expect(find.text('Your home\u2019s corner'), findsOneWidget);
    // The dashboard's nav bar must not be reachable before the intro.
    expect(find.text('Inventory'), findsNothing);
  });
}
