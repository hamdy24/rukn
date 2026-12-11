import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rukn/core/theme/app_theme.dart';
import 'package:rukn/core/widgets/chip.dart';

void main() {
  Future<void> pumpChip(WidgetTester tester, Widget chip,
      {TextDirection direction = TextDirection.ltr}) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Directionality(
          textDirection: direction,
          child: Scaffold(body: Center(child: chip)),
        ),
      ),
    );
  }

  BoxDecoration decorationOf(WidgetTester tester, Finder root) => tester
      .widgetList<DecoratedBox>(
        find.descendant(of: root, matching: find.byType(DecoratedBox)),
      )
      .map((d) => d.decoration)
      .whereType<BoxDecoration>()
      .first;

  // The chip's surface color lives on its Material (the ink canvas).
  Material materialOf(WidgetTester tester) => tester.widget<Material>(
        find.descendant(
            of: find.byType(PillChip), matching: find.byType(Material)),
      );

  group('PillChip', () {
    testWidgets('action chip: lowest surface + shadow-sm + label-sm',
        (tester) async {
      await pumpChip(tester, const PillChip('Dairy'));

      final scheme = Theme.of(tester.element(find.text('Dairy'))).colorScheme;
      expect(materialOf(tester).color, scheme.surfaceContainerLowest);
      final deco = decorationOf(tester, find.byType(PillChip));
      expect(deco.boxShadow, equals(AppTheme.shadowSm));
      expect(tester.getSize(find.byType(PillChip)).height, 36);
      final text = tester.widget<Text>(find.text('Dairy'));
      expect(text.style?.fontSize, 12); // label-sm
      expect(text.style?.color, scheme.onSurface);
    });

    testWidgets('selected chip: solid primary, no shadow', (tester) async {
      await pumpChip(tester, const PillChip('All (52)', selected: true));

      final scheme = Theme.of(tester.element(find.text('All (52)'))).colorScheme;
      expect(materialOf(tester).color, scheme.primary);
      final deco = decorationOf(tester, find.byType(PillChip));
      expect(deco.boxShadow, isEmpty);
      expect(tester.widget<Text>(find.text('All (52)')).style?.color,
          scheme.onPrimary);
    });

    testWidgets('with-icon chip: primary-container + 16px icon',
        (tester) async {
      await pumpChip(
        tester,
        const PillChip('Offline OK', icon: Icons.offline_pin),
      );

      final scheme =
          Theme.of(tester.element(find.text('Offline OK'))).colorScheme;
      expect(materialOf(tester).color, scheme.primaryContainer);
      final icon = tester.widget<Icon>(find.byIcon(Icons.offline_pin));
      expect(icon.size, 16);
      expect(icon.color, scheme.onPrimaryContainer);
    });

    testWidgets('fires onTap; inert without one', (tester) async {
      var tapped = false;
      await pumpChip(
        tester,
        PillChip('Dairy', onTap: () => tapped = true),
      );
      expect(find.byType(InkWell), findsOneWidget);

      await tester.tap(find.text('Dairy'));
      await tester.pump();
      expect(tapped, isTrue);

      await pumpChip(tester, const PillChip('Static'));
      expect(find.byType(InkWell), findsNothing);
    });

    testWidgets('fits the 320px floor in RTL without overflow', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await pumpChip(
        tester,
        direction: TextDirection.rtl,
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              PillChip('All (52)', selected: true),
              PillChip('Dairy'),
              PillChip('Offline OK', icon: Icons.offline_pin),
            ],
          ),
        ),
      );

      expect(tester.getSize(find.byType(Wrap)).width, lessThanOrEqualTo(288));
    });
  });
}
