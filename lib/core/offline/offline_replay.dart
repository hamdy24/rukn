import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/history/history_repository.dart';
import '../../features/inventory/inventory_item.dart';
import '../../features/inventory/inventory_repository.dart';
import '../config/app_config.dart';
import 'offline_queue.dart';

/// Replays queued offline mutations once connectivity returns (NFR-01).
///
/// Contract for [apply]: it executes one op and throws on failure.
/// - success        → op is dropped (applied remotely)
/// - network error  → stop replaying; the op and everything after it stay
///                    queued (FIFO order is preserved — a checkout must not
///                    overtake an earlier edit)
/// - any other error → the op is dropped as permanently rejected (e.g. the
///                    item was deleted while we were offline) so one bad op
///                    can't wedge the queue.
///
/// Returns the number of ops successfully applied.
Future<int> replayPendingOps({
  required OfflineQueue queue,
  required Future<void> Function(Map<String, dynamic> op) apply,
}) async {
  final ops = await queue.loadAll();
  var applied = 0;
  var removed = 0;
  for (final op in ops) {
    try {
      await apply(op);
      applied++;
    } catch (e) {
      if (isNetworkError(e)) break;
      // Permanent rejection: drop it and keep draining.
    }
    removed++;
    await queue.removeFirst(removed);
  }
  return applied;
}

/// Guard against overlapping replays (app start + auth refresh can race);
/// double-applying a checkout would double-count history.
bool _replaying = false;

/// Production wiring: replays through the real Supabase repositories.
/// No-ops when Supabase isn't configured or a replay is already running.
Future<void> replayWithSupabase() async {
  if (!AppConfig.hasSupabaseConfig || _replaying) return;
  _replaying = true;
  try {
    final client = Supabase.instance.client;
    final history = HistoryRepository(client);
    final inventory = InventoryRepository(client);
    await replayPendingOps(
      queue: OfflineQueue(),
      apply: (op) => _applyOp(op, history, inventory),
    );
  } catch (_) {
    // Replay is best-effort — never crash the app for it; queued ops stay
    // for the next attempt.
  } finally {
    _replaying = false;
  }
}

Future<void> _applyOp(
  Map<String, dynamic> op,
  HistoryRepository history,
  InventoryRepository inventory,
) async {
  switch (op['op']) {
    case kOpCheckout:
      await history.checkout(
        item: InventoryItem(
          itemId: op['item_id'] as String,
          spaceId: op['space_id'] as String,
          name: op['name'] as String? ?? '',
          stockStatus: StockStatus.inStock,
          priority: Priority.essential,
          lastPurchasedUnit: op['unit'] as String?,
        ),
        pricePaid: op['price'] as num,
        quantityBought: op['quantity'] as num,
        updatedHomeStock: op['quantity'] as num,
      );
    case kOpToggle:
      await inventory.updateItem(op['item_id'] as String, {
        'stock_status': op['stock_status'] as String,
      });
    // Add Item queued while offline (B4 design's "Saved locally" state):
    // the whole form payload rides along so the row appears on replay.
    case kOpCreateItem:
      await inventory.createItem(
        spaceId: op['space_id'] as String,
        name: op['name'] as String,
        categoryId: op['category_id'] as String?,
        priority: Priority.fromValue(
          op['priority'] as String? ?? Priority.essential.value,
        ),
        neededQuantity: op['needed_quantity'] as num?,
        neededUnit: op['needed_unit'] as String?,
        remainingQuantity: op['remaining_quantity'] as num?,
        remainingUnit: op['remaining_unit'] as String?,
      );
    default:
      throw StateError('Unknown queued op: ${op['op']}');
  }
}
