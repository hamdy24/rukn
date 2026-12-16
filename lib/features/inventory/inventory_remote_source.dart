import 'inventory_item.dart';

/// Data-source contract for Inventory (PR #2 review, clean architecture):
/// the repository depends on this abstraction, never on a Supabase client.
/// Row → [InventoryItem] conversion happens inside the Supabase
/// implementation.
abstract class InventoryRemoteSource {
  Stream<List<InventoryItem>> watchItems(String spaceId);

  Future<InventoryItem> createItem({
    required String spaceId,
    required String name,
    String? categoryId,
    required Priority priority,
    num? neededQuantity,
    String? neededUnit,
  });

  Future<void> updateItem(String itemId, Map<String, dynamic> patch);

  Future<void> deleteItem(String itemId);
}
