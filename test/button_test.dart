import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rukn/core/theme/app_theme.dart';
import 'package:rukn/core/widgets/button.dart';

void main() {
  Future<void> pumpButton(WidgetTester tester, Widget button) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(body: Center(child: button)),
      ),
    );
  }

  FilledButton buttonOf(WidgetTester tester) =>
      tester.widget<FilledButton>(find.byType(FilledButton));

  const on = <WidgetState>{};
  const off = <WidgetState>{WidgetState.disabled};

  group('PillButton', () {
    testWidgets('primary renders solid primary, label-lg, min 44 high',
        (tester) async {
      await pumpButton(tester, const PillButton('Confirm Purchase', onPressed: null));

      final style = buttonOf(tester).style!;
      final scheme = Theme.of(tester.element(find.text('Confirm Purchase'))).colorScheme;
      expect(style.backgroundColor!.resolve(on), scheme.primary);
      expect(style.foregroundColor!.resolve(on), scheme.onPrimary);
      expect(tester.getSize(find.byType(FilledButton)).height,
          greaterThanOrEqualTo(44));
      // label-lg comes from the theme's pill-button component default.
      final textStyle = AppTheme.light()
          .filledButtonTheme
          .style!
          .textStyle!
          .resolve(on) as TextStyle;
      expect(textStyle.fontSize, 14); // label-lg
      expect(textStyle.fontFamily, 'DM Sans');

      // Pill radius comes from the theme's component default.
      final shape = AppTheme.light()
          .filledButtonTheme
          .style!
          .shape!
          .resolve(on) as RoundedRectangleBorder;
      expect(shape.borderRadius, BorderRadius.circular(AppTheme.radiusFull));
    });

    testWidgets('secondary / tertiary / destructive map to sticker colors',
        (tester) async {
      final variants = <(PillButtonVariant, Color Function(ColorScheme))>[
        (PillButtonVariant.secondary, (s) => s.primaryContainer),
        (PillButtonVariant.tertiary, (s) => s.surfaceContainer),
        (PillButtonVariant.destructive, (s) => s.error),
      ];
      for (final (variant, color) in variants) {
        await pumpButton(
          tester,
          PillButton('Go', onPressed: () {}, variant: variant),
        );
        final scheme = Theme.of(tester.element(find.text('Go'))).colorScheme;
        expect(buttonOf(tester).style!.backgroundColor!.resolve(on),
            color(scheme), reason: '$variant');
      }
    });

    testWidgets('tertiary uses px-4, others px-5', (tester) async {
      await pumpButton(
        tester,
        PillButton('Cancel', onPressed: () {}, variant: PillButtonVariant.tertiary),
      );
      expect(buttonOf(tester).style!.padding!.resolve(on),
          const EdgeInsets.symmetric(horizontal: 16, vertical: 10));

      await pumpButton(tester, const PillButton('Confirm', onPressed: null));
      expect(buttonOf(tester).style!.padding!.resolve(on),
          const EdgeInsets.symmetric(horizontal: 20, vertical: 10));
    });

    testWidgets('disabled state is surface-container-high at 60% opacity',
        (tester) async {
      await pumpButton(tester, const PillButton('Confirm', onPressed: null));

      final scheme = Theme.of(tester.element(find.text('Confirm'))).colorScheme;
      final style = buttonOf(tester).style!;
      expect(style.backgroundColor!.resolve(off), scheme.surfaceContainerHigh);
      expect(style.foregroundColor!.resolve(off), scheme.onSurfaceVariant);

      final opacities = tester.widgetList<Opacity>(
        find.ancestor(of: find.byType(FilledButton), matching: find.byType(Opacity)),
      );
      expect(opacities.any((o) => o.opacity == 0.6), isTrue);
    });

    testWidgets('fires onPressed', (tester) async {
      var tapped = false;
      await pumpButton(
        tester,
        PillButton('Open', onPressed: () => tapped = true),
      );

      await tester.tap(find.text('Open'));
      await tester.pump();
      expect(tapped, isTrue);
    });

    testWidgets('with-icon renders an 18px leading icon', (tester) async {
      await pumpButton(
        tester,
        PillButton('Add Item',
            onPressed: () {}, icon: Icons.add, variant: PillButtonVariant.primary),
      );

      final icon = tester.widget<Icon>(find.byIcon(Icons.add));
      expect(icon.size, 18);
    });

    testWidgets('fits the 320px floor without overflow', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await pumpButton(
        tester,
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              PillButton('Go', onPressed: null),
              SizedBox(width: 8),
              PillButton('Cancel', onPressed: null),
            ],
          ),
        ),
      );

      // Short labels: the widget-test font (Ahem) is ~1.7x wider than real
      // metrics, so long labels would false-positive an overflow here.
      expect(find.byType(PillButton), findsNWidgets(2));
      expect(tester.getSize(find.byType(PillButton).first).width,
          lessThanOrEqualTo(288));
    });
  });

  group('PillIconButton', () {
    testWidgets('is 44x44 with a 20px icon and tooltip', (tester) async {
      await pumpButton(
        tester,
        const PillIconButton(
          icon: Icons.arrow_back,
          onPressed: null,
          tooltip: 'Go back',
        ),
      );

      final size = tester.getSize(find.byType(PillIconButton));
      expect(size.width, 44);
      expect(size.height, 44);
      expect(tester.widget<Icon>(find.byIcon(Icons.arrow_back)).size, 20);
      expect(find.byTooltip('Go back'), findsOneWidget);
    });
  });
}
