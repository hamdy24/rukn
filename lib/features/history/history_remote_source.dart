import '../inventory/inventory_item.dart';
import 'purchase_record.dart';

/// Data-source contract for purchase history (PR #2 review, clean
/// architecture): the repository depends on this abstraction, never on a
/// Supabase client. Row → [PurchaseRecord] conversion happens inside the
/// Supabase implementation.
abstract class HistoryRemoteSource {
  Future<void> checkout({
    required InventoryItem item,
    required num pricePaid,
    required num quantityBought,
    num? updatedHomeStock,
  });

  Future<List<PurchaseRecord>> historyForSpace(
    String spaceId, {
    DateTime? from,
    DateTime? to,
  });

  Future<List<PurchaseRecord>> historyForItem(String itemId);
}
