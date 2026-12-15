import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rukn/core/theme/app_theme.dart';
import 'package:rukn/core/widgets/input_field.dart';

void main() {
  Future<void> pumpField(WidgetTester tester, Widget field,
      {TextDirection direction = TextDirection.ltr, double width = 390}) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Directionality(
          textDirection: direction,
          child: Scaffold(
            body: Center(
              child: SizedBox(width: width, child: field),
            ),
          ),
        ),
      ),
    );
  }

  group('InputField', () {
    testWidgets('renders label above, placeholder inside, helper below',
        (tester) async {
      await pumpField(
        tester,
        const InputField(
          label: 'Item Name',
          hint: 'e.g., Whole Milk 2L',
          helper: 'Supports English or Arabic names',
        ),
      );

      final scheme = Theme.of(tester.element(find.text('Item Name'))).colorScheme;
      final label = tester.widget<Text>(find.text('Item Name'));
      expect(label.style?.fontSize, 12); // label-sm
      expect(label.style?.color, scheme.onSurfaceVariant);

      expect(find.byType(TextFormField), findsOneWidget);
      expect(find.text('e.g., Whole Milk 2L'), findsOneWidget); // placeholder
      expect(
        find.text('Supports English or Arabic names'),
        findsOneWidget,
      );

      // 48px minimum field height (sticker min-h-48).
      expect(tester.getSize(find.byType(TextFormField)).height,
          greaterThanOrEqualTo(48));
    });

    testWidgets('error recolors the label and shows the message, not the helper',
        (tester) async {
      await pumpField(
        tester,
        const InputField(
          label: 'Paid Price (EGP)',
          helper: 'Supporting text',
          errorText: 'Enter a valid positive amount',
        ),
      );

      final scheme =
          Theme.of(tester.element(find.text('Paid Price (EGP)'))).colorScheme;
      expect(tester.widget<Text>(find.text('Paid Price (EGP)')).style?.color,
          scheme.error);
      expect(find.text('Enter a valid positive amount'), findsOneWidget);
      expect(find.text('Supporting text'), findsNothing);
    });

    testWidgets('mono switches the input to the DM Mono role', (tester) async {
      await pumpField(
        tester,
        const InputField(label: 'Paid Price (EGP)', mono: true),
      );

      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.style?.fontFamily, AppTheme.mono);
    });
  });

  group('SearchField', () {
    testWidgets('pill search: primary 20px icon, 48px tall, hint inside',
        (tester) async {
      await pumpField(
        tester,
        const SearchField(hint: 'Search milk, olive oil, rice...'),
      );

      final scheme = Theme.of(
        tester.element(find.byIcon(Icons.search)),
      ).colorScheme;
      final icon = tester.widget<Icon>(find.byIcon(Icons.search));
      expect(icon.size, 20);
      expect(icon.color, scheme.primary);
      expect(find.text('Search milk, olive oil, rice...'), findsOneWidget);

      final size = tester.getSize(find.byType(SearchField));
      expect(size.height, moreOrLessEquals(48, epsilon: 1));
      // Fills the offered width (w-full in the sticker).
      expect(size.width, moreOrLessEquals(390, epsilon: 1));

      // Rounded-full, lowest surface, shadow-sm.
      final deco = tester
          .widgetList<DecoratedBox>(
            find.descendant(
                of: find.byType(SearchField), matching: find.byType(DecoratedBox)),
          )
          .map((d) => d.decoration)
          .whereType<BoxDecoration>()
          .first;
      expect(deco.borderRadius, BorderRadius.circular(AppTheme.radiusFull));
      expect(deco.color, scheme.surfaceContainerLowest);
      expect(deco.boxShadow, equals(AppTheme.shadowSm));
    });

    testWidgets('exposes an accessible name', (tester) async {
      final handle = tester.ensureSemantics();
      try {
        await pumpField(
          tester,
          const SearchField(
            hint: 'Search',
            semanticsLabel: 'Search pantry',
          ),
        );

        expect(
          find.bySemanticsLabel(RegExp('^Search pantry')),
          findsOneWidget,
          reason: 'the wrapper label anchors the text-field node; the field\'s '
              'hint merges onto the same node ("Search pantry\\nSearch"), so '
              'match the accessible name rather than requiring equality',
        );
      } finally {
        handle.dispose();
      }
    });
  });

  testWidgets('both fields fit the 320px floor in RTL', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await pumpField(
      tester,
      direction: TextDirection.rtl,
      width: 288,
      const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          InputField(
            label: 'Item Name',
            hint: 'e.g., Whole Milk 2L',
            helper: 'Supports English or Arabic names',
          ),
          SizedBox(height: 12),
          SearchField(hint: 'Search pantry'),
        ],
      ),
    );

    expect(tester.getSize(find.byType(InputField)).width,
        lessThanOrEqualTo(288));
    expect(tester.getSize(find.byType(SearchField)).width,
        lessThanOrEqualTo(288));
  });
}
