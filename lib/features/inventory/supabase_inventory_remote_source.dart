import 'package:supabase_flutter/supabase_flutter.dart';

import 'inventory_item.dart';
import 'inventory_remote_source.dart';

/// Supabase implementation of [InventoryRemoteSource]: owns the client,
/// the queries (including the `updated_by` stamp) and the row → entity
/// conversion (PR #2 review, clean architecture).
class SupabaseInventoryRemoteSource implements InventoryRemoteSource {
  SupabaseInventoryRemoteSource(this._client);

  final SupabaseClient _client;

  @override
  Stream<List<InventoryItem>> watchItems(String spaceId) => _client
      .from('items')
      .stream(primaryKey: ['item_id'])
      .eq('space_id', spaceId)
      .order('created_at')
      .map((rows) => rows.map(InventoryItem.fromMap).toList());

  @override
  Future<InventoryItem> createItem({
    required String spaceId,
    required String name,
    String? categoryId,
    required Priority priority,
    num? neededQuantity,
    String? neededUnit,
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
    final row = await _client.from('items').insert(payload).select().single();
    return InventoryItem.fromMap(row);
  }

  @override
  Future<void> updateItem(String itemId, Map<String, dynamic> patch) async {
    await _client
        .from('items')
        .update({...patch, 'updated_by': _client.auth.currentUser?.id})
        .eq('item_id', itemId);
  }

  @override
  Future<void> deleteItem(String itemId) =>
      _client.from('items').delete().eq('item_id', itemId);
}
