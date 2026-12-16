import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/config/app_config.dart';
import '../history/history_repository.dart';
import '../history/supabase_history_remote_source.dart';
import '../inventory/inventory_item.dart';

final historyRepositoryProvider = Provider<HistoryRepository>((ref) {
  if (!AppConfig.hasSupabaseConfig) {
    throw StateError('Supabase not configured (config.json missing)');
  }
  return HistoryRepository(
    SupabaseHistoryRemoteSource(Supabase.instance.client),
  );
});

/// Items the shopper needs: LOW_STOCK or OUT_OF_STOCK (FR-SHP-01).
List<InventoryItem> filterNeeded(List<InventoryItem> items) =>
    items.where((i) => i.isNeeded).toList();

/// Estimated basket total: Σ lastPurchasedPrice of needed items (FR-SHP-03).
/// Items never purchased contribute 0 (no price data yet).
double estimatedBasketTotal(Iterable<InventoryItem> needed) =>
    needed.fold(0, (sum, item) => sum + (item.lastPurchasedPrice ?? 0));

/// Sorts by priority with URGENT pinned first (FR-SHP-02);
/// group key is the item's categoryId for aisle-style grouping.
int compareByPriority(InventoryItem a, InventoryItem b) {
  const rank = {
    Priority.urgent: 0,
    Priority.essential: 1,
    Priority.optional: 2,
  };
  return rank[a.priority]!.compareTo(rank[b.priority]!);
}
