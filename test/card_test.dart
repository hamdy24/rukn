import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rukn/core/theme/app_theme.dart';
import 'package:rukn/core/widgets/card.dart';

void main() {
  Future<void> pumpCard(WidgetTester tester, Widget card) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(body: Center(child: card)),
      ),
    );
  }

  Material materialOf(WidgetTester tester) => tester.widget<Material>(
        find.descendant(of: find.byType(LedgerCard), matching: find.byType(Material)),
      );

  DecoratedBox decoratedOf(WidgetTester tester) =>
      tester.widget<DecoratedBox>(
        find.descendant(
            of: find.byType(LedgerCard), matching: find.byType(DecoratedBox)),
      );

  group('LedgerCard', () {
    testWidgets('elevated: lowest surface, r24, p16, gap 8, shadow-sm',
        (tester) async {
      await pumpCard(
        tester,
        const LedgerCard(children: [Text('Title'), Text('Price')]),
      );

      final scheme = Theme.of(tester.element(find.text('Title'))).colorScheme;
      final material = materialOf(tester);
      expect(material.color, scheme.surfaceContainerLowest);
      expect((material.shape as RoundedRectangleBorder).borderRadius,
          BorderRadius.circular(AppTheme.radiusLg));

      final deco = decoratedOf(tester).decoration as BoxDecoration;
      expect(deco.borderRadius, BorderRadius.circular(AppTheme.radiusLg));
      expect(deco.boxShadow, equals(AppTheme.shadowSm));

      final padding = tester.widget<Padding>(
        find.descendant(
            of: find.byType(LedgerCard), matching: find.byType(Padding)),
      );
      expect(padding.padding, const EdgeInsets.all(AppTheme.gutterLg));

      final column = tester.widget<Column>(
        find.descendant(
            of: find.byType(LedgerCard), matching: find.byType(Column)),
      );
      expect(column.spacing, AppTheme.gutterSm);
      expect(column.crossAxisAlignment, CrossAxisAlignment.stretch);
      // Content-sized (16+24+8+20+16), never expanded to the loose max.
      expect(tester.getSize(find.byType(LedgerCard)).height, lessThan(150));
    });

    testWidgets('action: solid primary, p24, gap 16, shadow-sm',
        (tester) async {
      await pumpCard(
        tester,
        const LedgerCard(
          variant: LedgerCardVariant.action,
          children: [Text('Total'), Text('42')],
        ),
      );

      final scheme = Theme.of(tester.element(find.text('Total'))).colorScheme;
      expect(materialOf(tester).color, scheme.primary);
      final padding = tester.widget<Padding>(
        find.descendant(
            of: find.byType(LedgerCard), matching: find.byType(Padding)),
      );
      expect(padding.padding, const EdgeInsets.all(AppTheme.gutterXl));
      final column = tester.widget<Column>(
        find.descendant(
            of: find.byType(LedgerCard), matching: find.byType(Column)),
      );
      expect(column.spacing, AppTheme.gutterLg);
      final deco = decoratedOf(tester).decoration as BoxDecoration;
      expect(deco.boxShadow, equals(AppTheme.shadowSm));
    });

    testWidgets('interactive: low surface, no shadow, expanded lead + trailing',
        (tester) async {
      await pumpCard(
        tester,
        LedgerCard(
          variant: LedgerCardVariant.interactive,
          onTap: () {},
          children: const [Text('Seoudi Market'), Text('1,245.00 EGP')],
        ),
      );

      final scheme = Theme.of(tester.element(find.text('Seoudi Market'))).colorScheme;
      expect(materialOf(tester).color, scheme.surfaceContainerLow);
      final deco = decoratedOf(tester).decoration as BoxDecoration;
      expect(deco.boxShadow, isEmpty);

      // Lead block expands so the price pins to the trailing edge.
      expect(
        find.ancestor(of: find.text('Seoudi Market'), matching: find.byType(Expanded)),
        findsOneWidget,
      );
      expect(find.text('1,245.00 EGP'), findsOneWidget);
    });

    testWidgets('tappable card fires onTap', (tester) async {
      var tapped = false;
      await pumpCard(
        tester,
        LedgerCard(
          variant: LedgerCardVariant.interactive,
          onTap: () => tapped = true,
          children: const [Text('Left'), Text('Right')],
        ),
      );

      await tester.tap(find.byType(LedgerCard));
      await tester.pump();
      expect(tapped, isTrue);
    });

    testWidgets('padding and spacing overrides win', (tester) async {
      await pumpCard(
        tester,
        const LedgerCard(
          padding: EdgeInsets.all(4),
          spacing: 20,
          children: [Text('A'), Text('B')],
        ),
      );

      final padding = tester.widget<Padding>(
        find.descendant(
            of: find.byType(LedgerCard), matching: find.byType(Padding)),
      );
      expect(padding.padding, const EdgeInsets.all(4));
      final column = tester.widget<Column>(
        find.descendant(
            of: find.byType(LedgerCard), matching: find.byType(Column)),
      );
      expect(column.spacing, 20);
    });

    testWidgets('fits the 320px floor without overflow', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await pumpCard(
        tester,
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: LedgerCard(
            variant: LedgerCardVariant.interactive,
            children: [
              Text('Extra Virgin Olive Oil · 1L, Pantry · 0.2 L remaining'),
              Text('185.00 EGP'),
            ],
          ),
        ),
      );

      expect(tester.getSize(find.byType(LedgerCard)).width,
          lessThanOrEqualTo(288));
    });
  });
}
