import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rukn/app.dart';

void main() {
  testWidgets('App shell renders dashboard entries', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: RuknApp()));
    await tester.pumpAndSettle();

    expect(find.text('Rukn'), findsOneWidget);
    expect(find.text('Inventory'), findsOneWidget);
    expect(find.text('Shopping'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Spaces'), findsOneWidget);
  });
}
