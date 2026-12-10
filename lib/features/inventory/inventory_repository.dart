import 'package:supabase_flutter/supabase_flutter.dart';

import 'inventory_item.dart';

/// Item CRUD + realtime sync (FR-INV-02) and 1-tap toggle (FR-INV-03).
class InventoryRepository {
  InventoryRepository(this._client);

  final SupabaseClient _client;

  Stream<List<InventoryItem>> watchItems(String spaceId) => _client
      .from('items')
      .stream(primaryKey: ['item_id'])
      .eq('space_id', spaceId)
      .order('created_at')
      .map((rows) => rows.map(InventoryItem.fromMap).toList());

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
    final payload = <String, dynamic>{
      'space_id': spaceId,
      'name': name,
      'priority': priority.value,
      'updated_by': _client.auth.currentUser?.id,
    };
    if (categoryId != null) payload['category_id'] = categoryId;
    if (neededQuantity != null) payload['needed_quantity'] = neededQuantity;
    if (neededUnit != null) payload['needed_unit'] = neededUnit;
    if (remainingQuantity != null) {
      payload['remaining_quantity'] = remainingQuantity;
    }
    if (remainingUnit != null) payload['remaining_unit'] = remainingUnit;
    final row = await _client.from('items').insert(payload).select().single();
    return InventoryItem.fromMap(row);
  }

  Future<void> updateItem(String itemId, Map<String, dynamic> patch) async {
    await _client
        .from('items')
        .update({...patch, 'updated_by': _client.auth.currentUser?.id})
        .eq('item_id', itemId);
  }

  /// 1-tap status toggle (FR-INV-03): pass the item's current status.
  Future<void> toggleStatus(InventoryItem item) => updateItem(item.itemId, {
    'stock_status': item.nextStatus.stockStatus.value,
  });

  Future<void> deleteItem(String itemId) =>
      _client.from('items').delete().eq('item_id', itemId);
}
