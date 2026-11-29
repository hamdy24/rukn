import 'package:flutter_test/flutter_test.dart';
import 'package:rukn/features/inventory/inventory_item.dart';

void main() {
  InventoryItem item(StockStatus status) => InventoryItem(
        itemId: 'i1',
        spaceId: 's1',
        name: 'Rice',
        stockStatus: status,
        priority: Priority.urgent,
        remainingQuantity: 0.5,
        remainingUnit: 'kg',
        neededQuantity: 1,
        neededUnit: 'kg',
        lastPurchasedPrice: 32.5,
      );

  test('fromMap/toMap round-trips core fields', () {
    final original = item(StockStatus.lowStock);
    final parsed = InventoryItem.fromMap(original.toMap());

    expect(parsed.itemId, 'i1');
    expect(parsed.name, 'Rice');
    expect(parsed.stockStatus, StockStatus.lowStock);
    expect(parsed.priority, Priority.urgent);
    expect(parsed.lastPurchasedPrice, 32.5);
    expect(parsed.neededQuantity, 1);
  });

  test('status toggle cycles IN → LOW → OUT → IN (FR-INV-03)', () {
    var i = item(StockStatus.inStock);
    i = i.nextStatus;
    expect(i.stockStatus, StockStatus.lowStock);
    i = i.nextStatus;
    expect(i.stockStatus, StockStatus.outOfStock);
    i = i.nextStatus;
    expect(i.stockStatus, StockStatus.inStock);
  });

  test('needed = LOW or OUT only (FR-SHP-01)', () {
    expect(item(StockStatus.inStock).isNeeded, isFalse);
    expect(item(StockStatus.lowStock).isNeeded, isTrue);
    expect(item(StockStatus.outOfStock).isNeeded, isTrue);
  });

  test('unknown enum values fall back safely', () {
    expect(StockStatus.fromValue('WEIRD'), StockStatus.inStock);
    expect(Priority.fromValue('WEIRD'), Priority.essential);
  });
}
