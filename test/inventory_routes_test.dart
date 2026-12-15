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
import 'package:rukn/features/inventory/inventory_item.dart';
import 'package:rukn/features/inventory/inventory_providers.dart';
import 'package:rukn/features/inventory/inventory_repository.dart';
import 'package:rukn/features/spaces/space_model.dart';
import 'package:rukn/features/spaces/spaces_providers.dart';
import 'package:rukn/features/walkthrough/walkthrough_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Records writes instead of hitting Supabase (no backend in widget tests —
/// `inventoryRepositoryProvider` throws when unconfigured).
class _FakeInventoryRepository extends InventoryRepository {
  // autoRefreshToken: false — GoTrue's constructor otherwise starts a
  // 10s periodic timer that trips the widget-test pending-timer invariant.
  _FakeInventoryRepository()
    : super(
        SupabaseClient(
          'http://localhost',
          'test',
          authOptions: const AuthClientOptions(autoRefreshToken: false),
        ),
      );

  final created = <Map<String, dynamic>>[];
  final updates = <(String, Map<String, dynamic>)>[];
  final deleted = <String>[];
  int toggleCalls = 0;

  /// When true, the next write throws a transport-looking error so the
  /// offline branch (queue + banner) can be exercised.
  bool throwNetworkError = false;

  void _maybeThrow() {
    if (throwNetworkError) {
      throwNetworkError = false;
      throw Exception('SocketException: offline');
    }
  }

  @override
  Stream<List<InventoryItem>> watchItems(String spaceId) =>
      Stream.value(const <InventoryItem>[]);

  @override
  Future<InventoryItem> createItem({
    required String spaceId,
    required String name,
    String? categoryId,
    Priority priority = Priority.essential,
    num? neededQuantity,
    String? neededUnit,
    num? remainingQuantity,
    String? remainingUnit,
  }) async {
    _maybeThrow();
    created.add({
      'space_id': spaceId,
      'name': name,
      'category_id': categoryId,
      'priority': priority.value,
      'remaining_quantity': remainingQuantity,
      'remaining_unit': remainingUnit,
    });
    return const InventoryItem(
      itemId: 'i-new',
      spaceId: 'abc',
      name: 'Greek Yogurt',
      stockStatus: StockStatus.inStock,
      priority: Priority.essential,
    );
  }

  @override
  Future<void> updateItem(String itemId, Map<String, dynamic> patch) async {
    _maybeThrow();
    updates.add((itemId, patch));
  }

  @override
  Future<void> toggleStatus(InventoryItem item) async {
    _maybeThrow();
    toggleCalls++;
  }

  @override
  Future<void> deleteItem(String itemId) async {
    _maybeThrow();
    deleted.add(itemId);
  }
}

/// Records category writes (J-15 form) instead of hitting Supabase.
class _FakeCategoriesRepository extends CategoriesRepository {
  _FakeCategoriesRepository()
    : super(
        SupabaseClient(
          'http://localhost',
          'test',
          authOptions: const AuthClientOptions(autoRefreshToken: false),
        ),
      );

  final created = <Map<String, dynamic>>[];
  final updated = <Map<String, dynamic>>[];
  final deleted = <String>[];

  @override
  Stream<List<Category>> watchCategories(String spaceId) =>
      Stream.value(const <Category>[]);

  @override
  Future<void> create({
    required String spaceId,
    required String name,
    String? icon,
    String? color,
  }) async {
    created.add({
      'space_id': spaceId,
      'name': name,
      'icon': icon,
      'color': color,
    });
  }

  @override
  Future<void> update({
    required String categoryId,
    required String name,
    required String icon,
    required String color,
  }) async {
    updated.add({
      'category_id': categoryId,
      'name': name,
      'icon': icon,
      'color': color,
    });
  }

  @override
  Future<void> delete(String categoryId) async => deleted.add(categoryId);
}

/// Stage 4b Commit C — B4 inventory routes: list (header/chips/status
/// cycle/search), add (validation/save/offline), details (qty/status/
/// delete), edit (prefill/save), categories (counts/create/delete).
void main() {
  const space = Space(
    id: 'abc',
    name: 'Al-Mansour',
    ownerId: 'u1',
    role: kRoleOwner,
    inviteCode: 'mk8r4p',
    currency: kCurrencyEgp,
  );
  const dairy = Category(
    id: 'c1',
    spaceId: 'abc',
    name: 'Dairy',
    icon: 'egg_alt',
    color: '#1A6B51',
    isDefault: false,
  );
  const pantry = Category(
    id: 'c2',
    spaceId: 'abc',
    name: 'Pantry',
    icon: 'kitchen',
    color: '#994615',
    isDefault: true,
  );
  const oliveOil = InventoryItem(
    itemId: 'i1',
    spaceId: 'abc',
    name: 'Extra Virgin Olive Oil',
    categoryId: 'c1',
    stockStatus: StockStatus.lowStock,
    priority: Priority.essential,
    remainingQuantity: 0.2,
    remainingUnit: 'L',
  );
  const yogurt = InventoryItem(
    itemId: 'i2',
    spaceId: 'abc',
    name: 'Greek Yogurt',
    stockStatus: StockStatus.inStock,
    priority: Priority.urgent,
  );
  const items = <InventoryItem>[oliveOil, yogurt];
  const categories = <Category>[dairy, pantry];

  late _FakeInventoryRepository inv;
  late _FakeCategoriesRepository cats;

  Future<ProviderContainer> pumpApp(WidgetTester tester) async {
    inv = _FakeInventoryRepository();
    cats = _FakeCategoriesRepository();
    SharedPreferences.setMockInitialValues({kWalkthroughSeenKey: true});
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          spacesProvider.overrideWith((ref) => Stream.value(const [space])),
          itemsProvider.overrideWith((ref, spaceId) => Stream.value(items)),
          categoriesProvider.overrideWith(
            (ref, spaceId) => Stream.value(categories),
          ),
          inventoryRepositoryProvider.overrideWithValue(inv),
          categoriesRepositoryProvider.overrideWithValue(cats),
        ],
        child: const RuknApp(),
      ),
    );
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(tester.element(find.byType(RuknApp)));
  }

  testWidgets('list: header, chips, status cycle, row opens details', (
    tester,
  ) async {
    final container = await pumpApp(tester);
    container.read(routerProvider).go(AppRoutes.inventory);
    await tester.pumpAndSettle();

    // Header: subtitle (space + count), Categories + Add pills.
    expect(find.text('Al-Mansour · 2 items'), findsOneWidget);
    expect(find.text('Categories'), findsOneWidget);
    expect(find.text('Add'), findsOneWidget);
    expect(find.text('Search items...'), findsOneWidget);
    expect(find.text('Status'), findsOneWidget);
    // Category chips with counts (All first).
    expect(find.text('All (2)'), findsOneWidget);
    expect(find.text('Dairy (1)'), findsOneWidget);
    expect(find.text('Pantry (0)'), findsOneWidget);
    // Design cards: name + upper-case status pill.
    expect(find.text('Extra Virgin Olive Oil'), findsOneWidget);
    expect(find.text('LOW STOCK'), findsOneWidget);
    expect(find.text('IN STOCK'), findsOneWidget);

    // FR-INV-03: the status pill cycles (row opens details instead).
    await tester.tap(find.text('LOW STOCK'));
    await tester.pumpAndSettle();
    expect(inv.toggleCalls, 1);

    // Row tap → Item Details (pushed over the shell: no dock there).
    await tester.tap(find.text('Extra Virgin Olive Oil'));
    await tester.pumpAndSettle();
    expect(find.text('Item Details'), findsOneWidget);
    expect(find.byType(NavDock), findsNothing);
  });

  testWidgets('list: no-match search shows the design empty state', (
    tester,
  ) async {
    final container = await pumpApp(tester);
    container.read(routerProvider).go(AppRoutes.inventory);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'zzz');
    await tester.pumpAndSettle();

    expect(find.text('No matching items'), findsOneWidget);
    expect(find.text('Add First Item'), findsOneWidget);
  });

  testWidgets('add: validation error, save + success banner', (tester) async {
    final container = await pumpApp(tester);
    container.read(routerProvider).go(AppRoutes.inventoryAdd);
    await tester.pumpAndSettle();

    expect(find.text('Add Inventory Item'), findsOneWidget);
    expect(find.text('Item name'), findsOneWidget);
    expect(find.text('Quantity'), findsOneWidget);
    expect(find.text('Priority'), findsOneWidget);

    // Empty name → design validation copy, nothing written.
    await tester.tap(find.widgetWithText(PillButton, 'Save Item'));
    await tester.pumpAndSettle();
    expect(find.text('Item name is required.'), findsOneWidget);
    expect(inv.created, isEmpty);

    // Fill + pick a category chip → success banner names the category.
    await tester.enterText(find.byType(TextFormField).first, 'Greek Yogurt');
    await tester.tap(find.text('Dairy'));
    await tester.pump();
    await tester.ensureVisible(find.widgetWithText(PillButton, 'Save Item'));
    await tester.tap(find.widgetWithText(PillButton, 'Save Item'));
    await tester.pumpAndSettle();

    expect(inv.created, hasLength(1));
    expect(inv.created.single['name'], 'Greek Yogurt');
    expect(inv.created.single['category_id'], 'c1');
    expect(find.text('Greek Yogurt saved to Dairy.'), findsOneWidget);
    // Save locks after success — a second tap cannot duplicate the row.
    await tester.tap(find.widgetWithText(PillButton, 'Save Item'));
    await tester.pump();
    expect(inv.created, hasLength(1));
  });

  testWidgets('add: network failure queues the row + offline banner', (
    tester,
  ) async {
    final container = await pumpApp(tester);
    container.read(routerProvider).go(AppRoutes.inventoryAdd);
    await tester.pumpAndSettle();

    inv.throwNetworkError = true;
    await tester.enterText(find.byType(TextFormField).first, 'Greek Yogurt');
    await tester.ensureVisible(find.widgetWithText(PillButton, 'Save Item'));
    await tester.tap(find.widgetWithText(PillButton, 'Save Item'));
    await tester.pumpAndSettle();

    expect(inv.created, isEmpty);
    expect(
      find.text('Saved locally. Will sync when back online.'),
      findsOneWidget,
    );
    expect(await container.read(offlineQueueProvider).pendingCount(), 1);
  });

  testWidgets('details: qty stepper, status write, delete flow', (
    tester,
  ) async {
    final container = await pumpApp(tester);
    container.read(routerProvider).go(AppRoutes.inventoryItem('i1'));
    await tester.pumpAndSettle();

    expect(find.text('Item Details'), findsOneWidget);
    expect(find.text('Extra Virgin Olive Oil'), findsOneWidget);
    expect(find.text('Current quantity'), findsOneWidget);
    expect(find.text('0.2 L'), findsOneWidget);
    expect(find.text('In Stock'), findsOneWidget);
    expect(find.text('Out of Stock'), findsOneWidget);
    // Last purchase empty (no record yet).
    expect(find.text('Last purchase · Price history'), findsOneWidget);

    // Stepper: 0.2 + 0.1 (sub-1 values step tenths) → 0.3.
    await tester.tap(find.byTooltip('Increase quantity'));
    await tester.pumpAndSettle();
    expect(inv.updates.single.$1, 'i1');
    expect(inv.updates.single.$2['remaining_quantity'], 0.3);

    // Status button writes stock_status directly.
    await tester.tap(find.text('Out of Stock'));
    await tester.pumpAndSettle();
    expect(inv.updates.last.$2['stock_status'], 'OUT_OF_STOCK');

    // In-page delete confirmation (never a dialog), then back to the list.
    await tester.tap(find.widgetWithText(PillButton, 'Delete Item'));
    await tester.pumpAndSettle();
    expect(find.text('Delete Extra Virgin Olive Oil?'), findsOneWidget);
    expect(find.textContaining('Past purchase records remain'), findsOneWidget);

    await tester.ensureVisible(find.widgetWithText(PillButton, 'Delete'));
    await tester.tap(find.widgetWithText(PillButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(inv.deleted, ['i1']);
    expect(find.text('Item Details'), findsNothing);
    expect(find.text('Al-Mansour · 2 items'), findsOneWidget);
  });

  testWidgets('edit: prefill from the row, save changes', (tester) async {
    final container = await pumpApp(tester);
    container.read(routerProvider).go(AppRoutes.inventoryItemEdit('i1'));
    await tester.pumpAndSettle();

    expect(find.text('Edit Item'), findsOneWidget);
    expect(find.text('Extra Virgin Olive Oil'), findsOneWidget);
    expect(find.text('Dairy'), findsOneWidget); // seeded category dropdown
    expect(find.text('0.2'), findsOneWidget); // seeded quantity
    expect(find.text('Essential'), findsOneWidget); // seeded priority pill

    await tester.enterText(find.byType(TextFormField).first, 'Olive Oil · 1L');
    await tester.ensureVisible(find.widgetWithText(PillButton, 'Save Changes'));
    await tester.tap(find.widgetWithText(PillButton, 'Save Changes'));
    await tester.pumpAndSettle();

    expect(inv.updates.single.$1, 'i1');
    expect(inv.updates.single.$2['name'], 'Olive Oil · 1L');
    expect(find.text('Changes saved.'), findsOneWidget);
  });

  testWidgets('categories: counts, create form, delete confirmation', (
    tester,
  ) async {
    final container = await pumpApp(tester);
    container.read(routerProvider).go(AppRoutes.inventoryCategories);
    await tester.pumpAndSettle();

    expect(find.text('Categories'), findsOneWidget);
    expect(find.text('New'), findsOneWidget);
    expect(find.text('Dairy'), findsOneWidget);
    expect(find.text('1 item'), findsOneWidget);
    expect(find.text('Pantry'), findsOneWidget);
    expect(find.text('0 items'), findsOneWidget);
    // Seeded default keeps the no-delete rule (delete button hidden).
    expect(find.byTooltip('Delete Dairy'), findsOneWidget); // custom → shown
    expect(find.byTooltip('Delete Pantry'), findsNothing); // default → hidden

    // New → in-page form → save creates the row and returns to the list.
    await tester.tap(find.text('New'));
    await tester.pumpAndSettle();
    expect(find.text('Add or Edit Category'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'Spices');
    await tester.ensureVisible(find.widgetWithText(PillButton, 'Save'));
    await tester.tap(find.widgetWithText(PillButton, 'Save'));
    await tester.pumpAndSettle();
    expect(cats.created, hasLength(1));
    expect(cats.created.single['name'], 'Spices');
    expect(find.text('Add or Edit Category'), findsNothing);

    // Delete confirmation body switches on usage (Dairy has 1 item).
    await tester.tap(find.byTooltip('Delete Dairy'));
    await tester.pumpAndSettle();
    expect(find.text('Delete Dairy?'), findsOneWidget);
    expect(find.textContaining('1 item currently uses'), findsOneWidget);
    await tester.tap(find.widgetWithText(PillButton, 'Delete Category'));
    await tester.pumpAndSettle();
    expect(cats.deleted, ['c1']);
    expect(find.text('Delete Dairy?'), findsNothing);
  });
}
