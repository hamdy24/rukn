import 'package:flutter_test/flutter_test.dart';
import 'package:rukn/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  testWidgets('App shell renders app title', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: RuknApp()));
    await tester.pumpAndSettle();

    expect(find.text('Rukn'), findsWidgets);
    expect(find.textContaining('App shell is ready'), findsOneWidget);
  });
}
