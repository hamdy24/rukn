import 'inventory_item.dart';
import 'inventory_remote_source.dart';

/// Item CRUD + realtime sync (FR-INV-02) and 1-tap toggle (FR-INV-03).
///
/// Domain-facing facade over [InventoryRemoteSource] (PR #2 review, clean
/// architecture): no Supabase client, row → entity conversion in the remote
/// source.
class InventoryRepository {
  InventoryRepository(this._remoteSource);

  final InventoryRemoteSource _remoteSource;

  Stream<List<InventoryItem>> watchItems(String spaceId) =>
      _remoteSource.watchItems(spaceId);

  Future<InventoryItem> createItem({
    required String spaceId,
    required String name,
    String? categoryId,
    Priority priority = Priority.essential,
    num? neededQuantity,
    String? neededUnit,
  }) => _remoteSource.createItem(
    spaceId: spaceId,
    name: name,
    categoryId: categoryId,
    priority: priority,
    neededQuantity: neededQuantity,
    neededUnit: neededUnit,
  );

  Future<void> updateItem(String itemId, Map<String, dynamic> patch) =>
      _remoteSource.updateItem(itemId, patch);

  /// 1-tap status toggle (FR-INV-03): pass the item's current status.
  Future<void> toggleStatus(InventoryItem item) => updateItem(item.itemId, {
    'stock_status': item.nextStatus.stockStatus.value,
  });

  Future<void> deleteItem(String itemId) => _remoteSource.deleteItem(itemId);
}
