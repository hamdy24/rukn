import 'package:flutter_test/flutter_test.dart';
import 'package:rukn/features/inventory/inventory_item.dart';
import 'package:rukn/features/shopping/shopping_providers.dart';

InventoryItem item({
  required StockStatus status,
  required Priority priority,
  num? lastPrice,
  String? categoryId,
}) =>
    InventoryItem(
      itemId: 'i',
      spaceId: 's',
      name: 'x',
      stockStatus: status,
      priority: priority,
      lastPurchasedPrice: lastPrice,
      categoryId: categoryId,
    );

void main() {
  final rice = item(
    status: StockStatus.outOfStock,
    priority: Priority.urgent,
    lastPrice: 30,
  );
  final milk = item(
    status: StockStatus.lowStock,
    priority: Priority.essential,
    lastPrice: 25.5,
  );
  final soap = item(
    status: StockStatus.inStock,
    priority: Priority.urgent,
    lastPrice: 99,
  );
  final neverBought = item(
    status: StockStatus.outOfStock,
    priority: Priority.optional,
    lastPrice: null,
  );

  test('shopping list keeps only LOW/OUT items (FR-SHP-01)', () {
    final needed = filterNeeded([rice, milk, soap, neverBought]);
    expect(needed, hasLength(3));
    expect(needed, isNot(contains(soap)));
  });

  test('basket total sums lastPurchasedPrice of needed items (FR-SHP-03)', () {
    final needed = filterNeeded([rice, milk, soap, neverBought]);
    expect(estimatedBasketTotal(needed), 55.5);
  });

  test('priority sort pins URGENT first (FR-SHP-02)', () {
    final needed = filterNeeded([rice, milk, neverBought])
      ..sort(compareByPriority);
    expect(needed.first.priority, Priority.urgent);
    expect(needed.last.priority, Priority.optional);
  });
}
