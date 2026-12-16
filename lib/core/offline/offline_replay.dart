import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/history/history_repository.dart';
import '../../features/inventory/inventory_item.dart';
import '../../features/inventory/inventory_providers.dart';
import '../../features/inventory/inventory_repository.dart';
import '../../features/shopping/shopping_providers.dart';
import '../config/app_config.dart';
import '../supabase/supabase_schema.dart';
import 'offline_queue.dart';

/// Replays queued offline mutations once connectivity returns (NFR-01).
///
/// Dependencies (repositories, queue) arrive by constructor and are wired
/// in [offlineReplayProvider] — nothing is constructed inside the logic
/// (PR #2 review, dependency injection rule).
///
/// Contract for [_apply]: it executes one op and throws on failure.
/// - success        → op is dropped (applied remotely)
/// - network error  → stop replaying; the op and everything after it stay
///                    queued (FIFO order is preserved — a checkout must not
///                    overtake an earlier edit)
/// - any other error → the op is dropped as permanently rejected (e.g. the
///                    item was deleted while we were offline) so one bad op
///                    can't wedge the queue.
class OfflineReplay {
  OfflineReplay({
    required this.history,
    required this.inventory,
    required this.queue,
  });

  final HistoryRepository history;
  final InventoryRepository inventory;
  final OfflineQueue queue;

  /// Guard against overlapping replays (app start + auth refresh can race);
  /// double-applying a checkout would double-count history.
  bool _replaying = false;

  /// Production entry point: drains the queue through the injected
  /// repositories. No-ops when Supabase isn't configured or a replay is
  /// already running. Best-effort — never throws, queued ops stay for the
  /// next attempt. Returns the number of ops successfully applied.
  Future<int> replay() async {
    if (!AppConfig.hasSupabaseConfig || _replaying) return 0;
    _replaying = true;
    try {
      return await replayPendingOps(queue: queue, apply: _apply);
    } catch (_) {
      // Replay is best-effort — never crash the app for it.
      return 0;
    } finally {
      _replaying = false;
    }
  }

  Future<void> _apply(QueuedOp op) => switch (op) {
    CheckoutQueuedOp(
      :final itemId,
      :final spaceId,
      :final name,
      :final unit,
      :final price,
      :final quantity,
    ) =>
      history.checkout(
        item: InventoryItem(
          itemId: itemId,
          spaceId: spaceId,
          name: name,
          stockStatus: StockStatus.inStock,
          priority: Priority.essential,
          lastPurchasedUnit: unit,
        ),
        pricePaid: price,
        quantityBought: quantity,
        updatedHomeStock: quantity,
      ),
    ToggleQueuedOp(:final itemId, :final stockStatus) => inventory.updateItem(
      itemId,
      {kColStockStatus: stockStatus.value},
    ),
  };
}

/// Replays [queue] through [apply] in FIFO order until it drains or a
/// network error stops the run. Returns the number of ops successfully
/// applied.
Future<int> replayPendingOps({
  required OfflineQueue queue,
  required Future<void> Function(QueuedOp op) apply,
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

/// DI wiring (PR #2 review): the replay pipeline built from the feature
/// providers, read by the auth listener in app.dart and the live item
/// stream in inventory_providers.dart.
final offlineReplayProvider = Provider<OfflineReplay>(
  (ref) => OfflineReplay(
    history: ref.watch(historyRepositoryProvider),
    inventory: ref.watch(inventoryRepositoryProvider),
    queue: ref.watch(offlineQueueProvider),
  ),
);
