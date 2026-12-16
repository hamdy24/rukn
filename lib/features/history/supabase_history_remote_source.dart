import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/supabase/supabase_schema.dart';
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
      kRpcCheckoutItem,
      params: {
        kParamItemId: item.itemId,
        kParamPrice: pricePaid,
        kParamQuantity: quantityBought,
        kParamUnit: item.lastPurchasedUnit,
        kParamUpdatedStock: updatedHomeStock,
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
        .from(kTablePurchaseHistory)
        .select()
        .eq(kColSpaceId, spaceId);
    if (from != null) {
      query = query.gte(kColPurchasedAt, from.toIso8601String());
    }
    if (to != null) {
      query = query.lte(kColPurchasedAt, to.toIso8601String());
    }
    final rows = await query.order(kColPurchasedAt, ascending: false);
    return rows.map(PurchaseRecord.fromMap).toList();
  }

  @override
  Future<List<PurchaseRecord>> historyForItem(String itemId) async {
    final rows = await _client
        .from(kTablePurchaseHistory)
        .select()
        .eq(kColItemId, itemId)
        .order(kColPurchasedAt, ascending: false);
    return rows.map(PurchaseRecord.fromMap).toList();
  }
}
