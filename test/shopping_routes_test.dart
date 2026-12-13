import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rukn/app.dart';
import 'package:rukn/core/offline/offline_queue.dart';
import 'package:rukn/core/routing/app_router.dart';
import 'package:rukn/core/routing/app_routes.dart';
import 'package:rukn/core/utils/currency.dart';
import 'package:rukn/core/widgets/button.dart';
import 'package:rukn/core/widgets/nav_dock.dart';
import 'package:rukn/features/categories/categories_providers.dart';
import 'package:rukn/features/categories/categories_repository.dart';
import 'package:rukn/features/categories/category.dart';
import 'package:rukn/features/history/history_repository.dart';
import 'package:rukn/features/inventory/inventory_item.dart';
import 'package:rukn/features/inventory/inventory_providers.dart';
import 'package:rukn/features/inventory/inventory_repository.dart';
import 'package:rukn/features/shopping/shopping_providers.dart';
import 'package:rukn/features/spaces/space_model.dart';
import 'package:rukn/features/spaces/spaces_providers.dart';
import 'package:rukn/features/walkthrough/walkthrough_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Records checkout calls instead of hitting Supabase (no backend in widget
/// tests — each repository provider throws when unconfigured).
class _FakeHistoryRepository extends HistoryRepository {
  _FakeHistoryRepository()
    : super(
        SupabaseClient(
          'http://localhost',
          'test',
          authOptions: const AuthClientOptions(autoRefreshToken: false),
        ),
      );

  final checkouts = <Map<String, dynamic>>[];
  Exception? errorToThrow;

  @override
  Future<void> checkout({
    required InventoryItem item,
    required num pricePaid,
    required num quantityBought,
    num? updatedHomeStock,
  }) async {
    if (errorToThrow != null) throw errorToThrow!;
    checkouts.add({
      'item_id': item.itemId,
      'price': pricePaid,
      'quantity': quantityBought,
      'updated': updatedHomeStock,
    });
  }
}

class _FakeInventoryRepository extends InventoryRepository {
  _FakeInventoryRepository()
    : super(
        SupabaseClient(
          'http://localhost',
          'test',
          authOptions: const AuthClientOptions(autoRefreshToken: false),
        ),
      );

  @override
  Stream<List<InventoryItem>> watchItems(String spaceId) =>
      Stream.value(_items);
}

class _FakeCategoriesRepository extends CategoriesRepository {
  _FakeCategoriesRepository()
    : super(
        SupabaseClient(
          'http://localhost',
          'test',
          authOptions: const AuthClientOptions(autoRefreshToken: false),
        ),
      );

  @override
  Stream<List<Category>> watchCategories(String spaceId) => Stream.value(_cats);
}

const _space = Space(
  id: 'abc',
  name: 'Al-Mansour',
  ownerId: 'u1',
  role: kRoleOwner,
  inviteCode: 'mk8r4p',
  currency: kCurrencyEgp,
);
const _dairy = Category(
  id: 'c1',
  spaceId: 'abc',
  name: 'Dairy',
  icon: 'egg_alt',
  color: '#1A6B51',
  isDefault: false,
);
const _pantry = Category(
  id: 'c2',
  spaceId: 'abc',
  name: 'Pantry',
  icon: 'kitchen',
  color: '#994615',
  isDefault: true,
);
const _bakery = Category(
  id: 'c3',
  spaceId: 'abc',
  name: 'Bakery',
  icon: 'bakery_dining',
  color: '#C8703C',
  isDefault: false,
);
const _cats = <Category>[_dairy, _pantry, _bakery];

const _milk = InventoryItem(
  itemId: 'i1',
  spaceId: 'abc',
  name: 'Whole Milk',
  categoryId: 'c1',
  stockStatus: StockStatus.outOfStock,
  priority: Priority.urgent,
  remainingQuantity: 0,
  remainingUnit: 'L',
  neededQuantity: 2,
  lastPurchasedPrice: 95,
  lastPurchasedUnit: 'L',
);
const _oil = InventoryItem(
  itemId: 'i2',
  spaceId: 'abc',
  name: 'Olive Oil',
  categoryId: 'c2',
  stockStatus: StockStatus.lowStock,
  priority: Priority.essential,
  remainingQuantity: 0.2,
  remainingUnit: 'L',
  neededQuantity: 1,
  lastPurchasedPrice: 120,
  lastPurchasedUnit: 'L',
);
const _bread = InventoryItem(
  itemId: 'i3',
  spaceId: 'abc',
  name: 'Sourdough Loaf',
  categoryId: 'c3',
  stockStatus: StockStatus.outOfStock,
  priority: Priority.essential,
  remainingQuantity: 0,
  remainingUnit: 'pcs',
  neededQuantity: 1,
);
const _yogurt = InventoryItem(
  itemId: 'i4',
  spaceId: 'abc',
  name: 'Greek Yogurt',
  categoryId: 'c1',
  stockStatus: StockStatus.inStock,
  priority: Priority.urgent,
  remainingQuantity: 3,
  remainingUnit: 'pcs',
);
const _items = <InventoryItem>[_milk, _oil, _bread, _yogurt];

/// Stage 4b Commit D — B5 shopping to design: derived header/card, filter
/// chips, K-7 arrangement toggle, grouped cards, empty state, and the
/// redesigned checkout sheet (validation / offline queue / fail banner).
void main() {
  late _FakeHistoryRepository history;
  late List<InventoryItem> items;

  Future<ProviderContainer> pumpApp(
    WidgetTester tester, {
    List<InventoryItem>? withItems,
  }) async {
    items = withItems ?? _items;
    history = _FakeHistoryRepository();
    SharedPreferences.setMockInitialValues({kWalkthroughSeenKey: true});
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          spacesProvider.overrideWith((ref) => Stream.value(const [_space])),
          itemsProvider.overrideWith((ref, spaceId) => Stream.value(items)),
          categoriesProvider.overrideWith(
            (ref, spaceId) => Stream.value(_cats),
          ),
          inventoryRepositoryProvider.overrideWithValue(
            _FakeInventoryRepository(),
          ),
          categoriesRepositoryProvider.overrideWithValue(
            _FakeCategoriesRepository(),
          ),
          historyRepositoryProvider.overrideWithValue(history),
        ],
        child: const RuknApp(),
      ),
    );
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(tester.element(find.byType(RuknApp)));
  }

  testWidgets('list: header, derived card, chips and grouped cards', (
    tester,
  ) async {
    final container = await pumpApp(tester);
    container.read(routerProvider).go(AppRoutes.shopping);
    await tester.pumpAndSettle();

    expect(find.text('Shopping List'), findsOneWidget);
    expect(find.text('Al-Mansour · Auto-derived'), findsOneWidget);
    expect(find.text('EGP'), findsOneWidget);
    expect(find.text('Derived from Low & Out of Stock'), findsOneWidget);
    expect(find.text('215.00 EGP'), findsOneWidget);
    expect(
      find.text('3 items · 1 Urgent · Tap any item to checkout'),
      findsOneWidget,
    );
    expect(find.text('All (3)'), findsOneWidget);
    expect(find.text('Urgent (1)'), findsOneWidget);
    expect(find.text('Out of Stock (2)'), findsOneWidget);
    expect(find.text('Low Stock (1)'), findsOneWidget);

    // Groups + design cards (in-stock yogurt is excluded by FR-SHP-01).
    expect(find.text('Dairy'), findsOneWidget);
    expect(find.text('Pantry'), findsOneWidget);
    expect(find.text('Bakery'), findsOneWidget);
    expect(find.text('Whole Milk'), findsOneWidget);
    expect(find.text('Olive Oil'), findsOneWidget);
    expect(find.text('Sourdough Loaf'), findsOneWidget);
    expect(find.text('Greek Yogurt'), findsNothing);
    expect(find.text('Remaining: 0 L · Why: Out of Stock'), findsOneWidget);
    expect(find.byType(NavDock), findsOneWidget);
  });

  testWidgets('filters narrow the list; K-7 toggle flattens the groups', (
    tester,
  ) async {
    final container = await pumpApp(tester);
    container.read(routerProvider).go(AppRoutes.shopping);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Urgent (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Whole Milk'), findsOneWidget);
    expect(find.text('Olive Oil'), findsNothing);

    await tester.tap(find.text('All (3)'));
    await tester.pumpAndSettle();
    // K-7 arrangement toggle stays as the header icon button.
    await tester.tap(find.byTooltip('Sort by priority'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Group by category'), findsOneWidget);
    expect(find.text('Dairy'), findsNothing);
    expect(find.text('Pantry'), findsNothing);
    expect(find.text('Whole Milk'), findsOneWidget);
  });

  testWidgets('empty derived list shows the design empty card', (tester) async {
    final container = await pumpApp(tester, withItems: const [_yogurt]);
    container.read(routerProvider).go(AppRoutes.shopping);
    await tester.pumpAndSettle();

    expect(find.text('Everything is stocked'), findsOneWidget);
    expect(
      find.text(
        'Items appear here automatically when their inventory status becomes '
        'LOW STOCK or OUT OF STOCK.',
      ),
      findsOneWidget,
    );
    expect(find.widgetWithText(PillButton, 'Review Inventory'), findsOneWidget);
  });

  testWidgets('checkout sheet validates, then records the purchase', (
    tester,
  ) async {
    final container = await pumpApp(tester);
    container.read(routerProvider).go(AppRoutes.shopping);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Whole Milk'));
    await tester.pumpAndSettle();
    expect(find.text('CHECKOUT ITEM'), findsOneWidget);
    expect(find.text('Dairy · Current: 0'), findsOneWidget);
    expect(find.text('Resulting Inventory Status'), findsOneWidget);
    expect(find.text('Leaves Shopping List'), findsOneWidget);

    // Empty price → inline design validation, no write.
    final priceField = find.byType(TextFormField).first;
    await tester.enterText(priceField, '');
    await tester.ensureVisible(
      find.widgetWithText(PillButton, 'Confirm Purchase'),
    );
    await tester.tap(find.widgetWithText(PillButton, 'Confirm Purchase'));
    await tester.pumpAndSettle();
    expect(
      find.text('Enter a valid purchase price greater than 0.'),
      findsOneWidget,
    );
    expect(history.checkouts, isEmpty);

    // Valid price + qty → the batched RPC gets all three figures.
    await tester.enterText(find.byType(TextFormField).at(0), '90');
    await tester.enterText(find.byType(TextFormField).at(1), '2');
    await tester.enterText(find.byType(TextFormField).at(2), '2');
    await tester.tap(find.widgetWithText(PillButton, 'Confirm Purchase'));
    await tester.pumpAndSettle();

    expect(history.checkouts, hasLength(1));
    expect(history.checkouts.single['item_id'], 'i1');
    expect(history.checkouts.single['price'], 90);
    expect(history.checkouts.single['quantity'], 2);
    expect(history.checkouts.single['updated'], 2);
    expect(find.text('Whole Milk purchased'), findsOneWidget);
  });

  testWidgets('checkout offline queues the op and shows the pending banner', (
    tester,
  ) async {
    final container = await pumpApp(tester);
    container.read(routerProvider).go(AppRoutes.shopping);
    await tester.pumpAndSettle();

    history.errorToThrow = Exception('SocketException: offline');
    await tester.tap(find.text('Olive Oil'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), '120');
    await tester.enterText(find.byType(TextFormField).at(1), '1');
    await tester.ensureVisible(
      find.widgetWithText(PillButton, 'Confirm Purchase'),
    );
    await tester.tap(find.widgetWithText(PillButton, 'Confirm Purchase'));
    await tester.pumpAndSettle();

    expect(history.checkouts, isEmpty);
    expect(find.text('1 purchase queued for sync'), findsOneWidget);
    expect(find.text('Offline OK'), findsOneWidget);
    expect(await container.read(offlineQueueProvider).pendingCount(), 1);
  });

  testWidgets('checkout server error keeps the sheet open with a banner', (
    tester,
  ) async {
    final container = await pumpApp(tester);
    container.read(routerProvider).go(AppRoutes.shopping);
    await tester.pumpAndSettle();

    history.errorToThrow = Exception('server exploded');
    await tester.tap(find.text('Whole Milk'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), '95');
    await tester.enterText(find.byType(TextFormField).at(1), '2');
    await tester.tap(find.widgetWithText(PillButton, 'Confirm Purchase'));
    await tester.pumpAndSettle();

    expect(
      find.text('Could not record purchase. Please try again.'),
      findsOneWidget,
    );
    expect(find.text('Confirm Purchase'), findsOneWidget);
  });
}
