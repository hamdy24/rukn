import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/supabase/supabase_schema.dart';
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
      .from(kTableItems)
      .stream(primaryKey: [kColItemId])
      .eq(kColSpaceId, spaceId)
      .order(kColCreatedAt)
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
      kColSpaceId: spaceId,
      kColName: name,
      kColPriority: priority.value,
      kColUpdatedBy: _client.auth.currentUser?.id,
    };
    if (categoryId != null) payload[kColCategoryId] = categoryId;
    if (neededQuantity != null) payload[kColNeededQuantity] = neededQuantity;
    if (neededUnit != null) payload[kColNeededUnit] = neededUnit;
    final row = await _client
        .from(kTableItems)
        .insert(payload)
        .select()
        .single();
    return InventoryItem.fromMap(row);
  }

  @override
  Future<void> updateItem(String itemId, Map<String, dynamic> patch) async {
    await _client
        .from(kTableItems)
        .update({...patch, kColUpdatedBy: _client.auth.currentUser?.id})
        .eq(kColItemId, itemId);
  }

  @override
  Future<void> deleteItem(String itemId) =>
      _client.from(kTableItems).delete().eq(kColItemId, itemId);
}
