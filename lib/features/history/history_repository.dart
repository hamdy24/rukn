import '../inventory/inventory_item.dart';
import 'history_remote_source.dart';
import 'purchase_record.dart';

// Re-exported so existing importers of this file keep getting the entity
// from the feature's primary entry point.
export 'purchase_record.dart';

/// Purchase-history reads and checkout (FR-HIS-01, FR-SHP-04).
///
/// Domain-facing facade over [HistoryRemoteSource] (PR #2 review, clean
/// architecture): no Supabase client, row → [PurchaseRecord] conversion in
/// the remote source.
class HistoryRepository {
  HistoryRepository(this._remoteSource);

  final HistoryRemoteSource _remoteSource;

  /// Checkout (FR-SHP-04): a single batched RPC — updates the item and
  /// appends the immutable history row in one round trip (NFR-03 quota).
  Future<void> checkout({
    required InventoryItem item,
    required num pricePaid,
    required num quantityBought,
    num? updatedHomeStock,
  }) => _remoteSource.checkout(
    item: item,
    pricePaid: pricePaid,
    quantityBought: quantityBought,
    updatedHomeStock: updatedHomeStock,
  );

  Future<List<PurchaseRecord>> historyForSpace(
    String spaceId, {
    DateTime? from,
    DateTime? to,
  }) => _remoteSource.historyForSpace(spaceId, from: from, to: to);

  /// Per-item price timeline (FR-HIS-02).
  Future<List<PurchaseRecord>> historyForItem(String itemId) =>
      _remoteSource.historyForItem(itemId);
}
