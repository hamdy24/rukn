import 'package:supabase_flutter/supabase_flutter.dart';

import '../inventory/inventory_item.dart';

/// One immutable purchase record (FR-HIS-01).
class PurchaseRecord {
  const PurchaseRecord({
    required this.historyId,
    required this.itemId,
    required this.spaceId,
    required this.price,
    required this.quantity,
    required this.purchasedBy,
    required this.purchasedAt,
    this.unit,
  });

  final String historyId;
  final String itemId;
  final String spaceId;
  final num price;
  final num quantity;
  final String? unit;
  final String? purchasedBy;
  final DateTime purchasedAt;

  factory PurchaseRecord.fromMap(Map<String, dynamic> m) => PurchaseRecord(
        historyId: m['history_id'] as String,
        itemId: m['item_id'] as String,
        spaceId: m['space_id'] as String,
        price: m['price'] as num,
        quantity: m['quantity'] as num,
        unit: m['unit'] as String?,
        purchasedBy: m['purchased_by'] as String?,
        purchasedAt: DateTime.parse(m['purchased_at'] as String),
      );
}

class HistoryRepository {
  HistoryRepository(this._client);

  final SupabaseClient _client;

  /// Checkout (FR-SHP-04): one batched client write —
  /// updates the item and appends the immutable history row (NFR-03).
  Future<void> checkout({
    required InventoryItem item,
    required num pricePaid,
    required num quantityBought,
    num? updatedHomeStock,
  }) async {
    final userId = _client.auth.currentUser?.id;
    final itemPatch = <String, dynamic>{
      'stock_status': StockStatus.inStock.value,
      'last_purchased_price': pricePaid,
      'last_purchased_quantity': quantityBought,
      'last_purchased_date': DateTime.now().toUtc().toIso8601String(),
    };
    if (item.lastPurchasedUnit != null) {
      itemPatch['last_purchased_unit'] = item.lastPurchasedUnit;
    }
    if (updatedHomeStock != null) {
      itemPatch['remaining_quantity'] = updatedHomeStock;
    }
    if (userId != null) itemPatch['updated_by'] = userId;
    await _client
        .from('items')
        .update(itemPatch)
        .eq('item_id', item.itemId);

    final historyRow = <String, dynamic>{
      'item_id': item.itemId,
      'space_id': item.spaceId,
      'price': pricePaid,
      'quantity': quantityBought,
      'unit': item.lastPurchasedUnit,
    };
    if (userId != null) historyRow['purchased_by'] = userId;
    await _client.from('purchase_history').insert(historyRow);
  }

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
    final rows =
        await query.order('purchased_at', ascending: false);
    return rows.map(PurchaseRecord.fromMap).toList();
  }

  /// Per-item price timeline (FR-HIS-02).
  Future<List<PurchaseRecord>> historyForItem(String itemId) async {
    final rows = await _client
        .from('purchase_history')
        .select()
        .eq('item_id', itemId)
        .order('purchased_at', ascending: false);
    return rows.map(PurchaseRecord.fromMap).toList();
  }
}
