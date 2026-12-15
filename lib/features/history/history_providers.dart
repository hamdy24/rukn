import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/app_config.dart';
import '../shopping/shopping_providers.dart';
import 'history_repository.dart';

/// Full purchase list for a space, newest first (FR-HIS-01).
///
/// One cached read per space: the History screen filters date/category
/// client-side (J-19), and the Record Details screen reuses the same
/// snapshot to look up one row — chip toggles never refetch.
final historyProvider = FutureProvider.autoDispose
    .family<List<PurchaseRecord>, String>((ref, spaceId) async {
      if (spaceId.isEmpty || !AppConfig.hasSupabaseConfig) {
        return const [];
      }
      return ref.read(historyRepositoryProvider).historyForSpace(spaceId);
    });

/// Per-item price timeline (FR-HIS-02) — B6 "Item Price History & Trend"
/// (J-18: first UI caller for `historyForItem`).
final itemHistoryProvider = FutureProvider.autoDispose
    .family<List<PurchaseRecord>, String>((ref, itemId) async {
      if (itemId.isEmpty || !AppConfig.hasSupabaseConfig) {
        return const [];
      }
      return ref.read(historyRepositoryProvider).historyForItem(itemId);
    });
