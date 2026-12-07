import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rukn/core/theme/app_theme.dart';
import 'package:rukn/core/widgets/nav_dock.dart';

void main() {
  const items = [
    NavDockItem(icon: Icons.home, label: 'Home'),
    NavDockItem(icon: Icons.inventory_2, label: 'Inventory'),
    NavDockItem(icon: Icons.shopping_bag, label: 'Shopping'),
    NavDockItem(icon: Icons.receipt_long, label: 'History'),
  ];

  Future<void> pumpDock(
    WidgetTester tester, {
    int selected = 0,
    ValueChanged<int>? onSelected,
    TextDirection direction = TextDirection.ltr,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Directionality(
          textDirection: direction,
          child: Scaffold(
            body: Align(
              alignment: Alignment.topCenter,
              child: NavDock(
                items: items,
                selectedIndex: selected,
                onSelected: onSelected ?? (_) {},
              ),
            ),
          ),
        ),
      ),
    );
  }

  BoxDecoration? shellDecoration(WidgetTester tester) => tester
      .widgetList<DecoratedBox>(
        find.descendant(of: find.byType(NavDock), matching: find.byType(DecoratedBox)),
      )
      .map((d) => d.decoration)
      .whereType<BoxDecoration>()
      .first;

  testWidgets('shell: 16px insets, p-1.5 pill, lowest surface, shadow-md',
      (tester) async {
    await pumpDock(tester);

    final scheme = Theme.of(tester.element(find.text('Home'))).colorScheme;
    final deco = shellDecoration(tester)!;
    expect(deco.color, scheme.surfaceContainerLowest);
    expect(deco.borderRadius, BorderRadius.circular(AppTheme.radiusFull));
    expect(deco.boxShadow, equals(AppTheme.shadowMd));

    final paddings = tester
        .widgetList<Padding>(
          find.descendant(of: find.byType(NavDock), matching: find.byType(Padding)),
        )
        .map((p) => p.padding)
        .toList();
    expect(paddings, contains(const EdgeInsets.fromLTRB(16, 0, 16, 16)));
    expect(paddings, contains(EdgeInsets.all(6)));

    // 6 + 44 + 6 content + 16 bottom inset.
    expect(tester.getSize(find.byType(NavDock)).height, 72);
  });

  testWidgets('active pill: primary, icon 20 + label; inactive: icon 22 + tooltip',
      (tester) async {
    await pumpDock(tester);

    final scheme = Theme.of(tester.element(find.text('Home'))).colorScheme;
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Inventory'), findsNothing);
    expect(tester.widget<Icon>(find.byIcon(Icons.home)).size, 20);
    expect(tester.widget<Icon>(find.byIcon(Icons.home)).color, scheme.onPrimary);

    expect(tester.widget<Icon>(find.byIcon(Icons.inventory_2)).size, 22);
    expect(tester.widget<Icon>(find.byIcon(Icons.inventory_2)).color,
        scheme.onSurfaceVariant);
    expect(find.byTooltip('Inventory'), findsOneWidget);

    final materials = tester.widgetList<Material>(
      find.descendant(of: find.byType(NavDock), matching: find.byType(Material)),
    );
    expect(materials.any((m) => m.color == scheme.primary), isTrue);
    expect(
      materials.any((m) => m.color == scheme.surfaceContainerLowest),
      isTrue,
    );
  });

  testWidgets('tap fires onSelected with the item index', (tester) async {
    int? picked;
    await pumpDock(tester, onSelected: (i) => picked = i);

    await tester.tap(find.byTooltip('Shopping'));
    await tester.pump();
    expect(picked, 2);
  });

  testWidgets('selection moves the pill', (tester) async {
    await pumpDock(tester, selected: 2);

    expect(find.text('Shopping'), findsOneWidget);
    expect(find.text('Home'), findsNothing);
    expect(tester.widget<Icon>(find.byIcon(Icons.home)).size, 22);
    expect(tester.widget<Icon>(find.byIcon(Icons.shopping_bag)).size, 20);
  });

  testWidgets('fits the 320px floor with the widest pill selected',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await pumpDock(tester, selected: 1); // "Inventory" — widest active pill

    expect(tester.getSize(find.byType(NavDock)).width, 320);
    expect(find.text('Inventory'), findsOneWidget);
  });

  testWidgets('mirrors in RTL at the 320px floor without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await pumpDock(tester, selected: 1, direction: TextDirection.rtl);

    expect(tester.getSize(find.byType(NavDock)).width, 320);
    // Active pill sits on the start (right) edge in RTL.
    final activeLeft =
        tester.getRect(find.text('Inventory')).left;
    final historyLeft = tester.getRect(find.byTooltip('History')).left;
    expect(activeLeft, greaterThan(historyLeft));
  });

  testWidgets('activeIcon: filled on the pill, outlined at rest',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: Align(
            alignment: Alignment.topCenter,
            child: NavDock(
              items: const [
                NavDockItem(
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home,
                  label: 'Home',
                ),
                NavDockItem(
                  icon: Icons.inventory_2_outlined,
                  activeIcon: Icons.inventory_2,
                  label: 'Inventory',
                ),
              ],
              selectedIndex: 0,
              onSelected: (_) {},
            ),
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.home), findsOneWidget);
    expect(find.byIcon(Icons.home_outlined), findsNothing);
    expect(find.byIcon(Icons.inventory_2_outlined), findsOneWidget);
    expect(find.byIcon(Icons.inventory_2), findsNothing);
  });

  testWidgets('caps at the 358px design width and centers on wide screens',
      (tester) async {
    tester.view.physicalSize = const Size(800, 600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await pumpDock(tester);

    final pillRect = tester.getRect(
      find
          .descendant(
            of: find.byType(NavDock),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    expect(pillRect.width, 358, reason: 'design max-w-[358px]');
    expect(pillRect.center.dx, 400, reason: 'centered on wide viewports');
  });
}
