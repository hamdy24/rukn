import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rukn/features/auth/auth_screen.dart';

void main() {
  Future<void> pumpAuth(WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: AuthScreen()),
      ),
    );
  }

  testWidgets('renders sign-in form by default', (tester) async {
    await pumpAuth(tester);

    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('No account yet? Sign up'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
  });

  testWidgets('validates email before submit', (tester) async {
    await pumpAuth(tester);

    await tester.tap(find.text('Sign in'));
    await tester.pump();

    expect(find.text('Enter a valid email'), findsOneWidget);
  });

  testWidgets('toggles to sign-up mode', (tester) async {
    await pumpAuth(tester);

    await tester.tap(find.text('No account yet? Sign up'));
    await tester.pump();

    expect(find.text('Sign up'), findsWidgets);
    expect(find.text('Already have an account? Sign in'), findsOneWidget);
  });

  testWidgets('validates short password', (tester) async {
    await pumpAuth(tester);

    await tester.enterText(
      find.byType(TextFormField).first,
      'a@b.com',
    );
    await tester.enterText(find.byType(TextFormField).last, '123');
    await tester.tap(find.text('Sign in'));
    await tester.pump();

    expect(find.text('At least 6 characters'), findsOneWidget);
  });
}
