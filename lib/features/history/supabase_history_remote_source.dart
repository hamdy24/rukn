import 'package:supabase_flutter/supabase_flutter.dart';

import '../inventory/inventory_item.dart';
import 'history_remote_source.dart';
import 'purchase_record.dart';

/// Supabase implementation of [HistoryRemoteSource]: owns the client, the
/// queries/RPCs and the row → entity conversion (PR #2 review, clean
/// architecture).
class SupabaseHistoryRemoteSource implements HistoryRemoteSource {
  SupabaseHistoryRemoteSource(this._client);

  final SupabaseClient _client;

  /// Checkout (FR-SHP-04): a single batched RPC — updates the item and
  /// appends the immutable history row in one round trip (NFR-03 quota).
  /// Defined in migration 0007 (membership-checked, security definer).
  @override
  Future<void> checkout({
    required InventoryItem item,
    required num pricePaid,
    required num quantityBought,
    num? updatedHomeStock,
  }) async {
    await _client.rpc(
      'checkout_item',
      params: {
        'p_item_id': item.itemId,
        'p_price': pricePaid,
        'p_quantity': quantityBought,
        'p_unit': item.lastPurchasedUnit,
        'p_updated_stock': updatedHomeStock,
      },
    );
  }

  @override
  Future<List<PurchaseRecord>> historyForSpace(
    String spaceId, {
    DateTime? from,
    DateTime? to,
  }) async {
    var query = _client
        .from('purchase_history')
        .select()
        .eq('space_id', spaceId);
    if (from != null) query = query.gte('purchased_at', from.toIso8601String());
    if (to != null) query = query.lte('purchased_at', to.toIso8601String());
    final rows = await query.order('purchased_at', ascending: false);
    return rows.map(PurchaseRecord.fromMap).toList();
  }

  @override
  Future<List<PurchaseRecord>> historyForItem(String itemId) async {
    final rows = await _client
        .from('purchase_history')
        .select()
        .eq('item_id', itemId)
        .order('purchased_at', ascending: false);
    return rows.map(PurchaseRecord.fromMap).toList();
  }
}
