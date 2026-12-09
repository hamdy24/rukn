import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rukn/core/theme/app_theme.dart';
import 'package:rukn/core/widgets/badge.dart';

void main() {
  Future<void> pumpBadge(WidgetTester tester, Widget badge) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(body: Center(child: badge)),
      ),
    );
  }

  BoxDecoration boxDecorationOf(WidgetTester tester, Finder root) {
    final containers = tester
        .widgetList<Container>(
            find.descendant(of: root, matching: find.byType(Container)))
        .map((c) => c.decoration)
        .whereType<BoxDecoration>();
    final boxes = tester
        .widgetList<DecoratedBox>(
            find.descendant(of: root, matching: find.byType(DecoratedBox)))
        .map((d) => d.decoration)
        .whereType<BoxDecoration>();
    return [...containers, ...boxes].first;
  }

  group('StatusBadge', () {
    testWidgets('success tone uses primary-container + label-sm', (tester) async {
      await pumpBadge(tester, const StatusBadge('In Stock'));

      final text = tester.widget<Text>(find.text('In Stock'));
      final scheme = Theme.of(tester.element(find.text('In Stock'))).colorScheme;
      expect(boxDecorationOf(tester, find.byType(StatusBadge)).color,
          scheme.primaryContainer);
      expect(text.style?.color, scheme.onPrimaryContainer);
      expect(text.style?.fontSize, 12); // label-sm
      expect(text.style?.fontFamily, 'DM Sans');
    });

    testWidgets('tone maps to the sticker containers', (tester) async {
      final cases = <BadgeTone, ({String key, Color Function(ColorScheme) bg})>{
        BadgeTone.warning: (key: 'Low', bg: (s) => s.secondaryContainer),
        BadgeTone.error: (key: 'Out', bg: (s) => s.errorContainer),
        BadgeTone.urgent: (key: 'Now', bg: (s) => s.secondary),
      };
      for (final entry in cases.entries) {
        await pumpBadge(tester, StatusBadge(entry.value.key, tone: entry.key));
        final scheme =
            Theme.of(tester.element(find.text(entry.value.key))).colorScheme;
        expect(
          boxDecorationOf(tester, find.byType(StatusBadge)).color,
          entry.value.bg(scheme),
          reason: 'tone ${entry.key}',
        );
      }
    });
  });

  group('CountBadge', () {
    testWidgets('is 24px tall, min 24 wide, solid primary', (tester) async {
      await pumpBadge(tester, const CountBadge('3'));

      final size = tester.getSize(find.byType(CountBadge));
      expect(size.height, 24);
      expect(size.width, greaterThanOrEqualTo(24));
      final scheme = Theme.of(tester.element(find.text('3'))).colorScheme;
      expect(boxDecorationOf(tester, find.byType(CountBadge)).color,
          scheme.primary);
      expect(tester.widget<Text>(find.text('3')).style?.color, scheme.onPrimary);
    });

    testWidgets('shrink-wraps inside a bounded column', (tester) async {
      await pumpBadge(
        tester,
        const SizedBox(
          width: 200,
          child: Align(
            alignment: Alignment.centerLeft,
            child: CountBadge('99+'),
          ),
        ),
      );

      expect(tester.getSize(find.byType(CountBadge)).width, lessThan(200));
    });
  });

  group('StatusDot', () {
    testWidgets('is 10px and defaults to semantic success', (tester) async {
      await pumpBadge(tester, const StatusDot());

      expect(tester.getSize(find.byType(StatusDot)), const Size(10, 10));
      final container = tester.widget<Container>(
        find.descendant(of: find.byType(StatusDot), matching: find.byType(Container)),
      );
      final scheme = Theme.of(tester.element(find.byType(StatusDot))).colorScheme;
      // Light-mode success equals the scheme-adjacent semantic extension.
      expect((container.decoration as BoxDecoration).color,
          RuknSemanticColors.of(tester.element(find.byType(StatusDot))).success);
      expect(scheme.brightness, Brightness.light);
    });

    testWidgets('exposes an accessible label', (tester) async {
      final handle = tester.ensureSemantics();
      try {
        await pumpBadge(tester, const StatusDot(semanticLabel: 'Synced'));

        expect(find.bySemanticsLabel('Synced'), findsOneWidget);
      } finally {
        handle.dispose();
      }
    });
  });

  testWidgets('fits the 320px floor without overflow', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await pumpBadge(
      tester,
      const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16),
        child: Wrap(
          spacing: 12,
          runSpacing: 8,
          children: [
            StatusBadge('In Stock'),
            StatusBadge('Low Stock', tone: BadgeTone.warning),
            StatusBadge('Out of Stock', tone: BadgeTone.error),
            StatusBadge('Urgent', tone: BadgeTone.urgent),
            CountBadge('12'),
            StatusDot(),
          ],
        ),
      ),
    );

    expect(tester.getSize(find.byType(Wrap)).width, lessThanOrEqualTo(288));
  });
}
