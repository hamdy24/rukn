import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/config/app_config.dart';
import 'inventory_item.dart';
import 'inventory_repository.dart';

final inventoryRepositoryProvider = Provider<InventoryRepository>((ref) {
  if (!AppConfig.hasSupabaseConfig) {
    throw StateError('Supabase not configured (config.json missing)');
  }
  return InventoryRepository(Supabase.instance.client);
});

/// Realtime item list for the active space (FR-INV-02).
/// Emits an empty list when no space is selected or Supabase is unconfigured.
final itemsProvider =
    StreamProvider.autoDispose.family<List<InventoryItem>, String>(
  (ref, spaceId) {
    if (spaceId.isEmpty || !AppConfig.hasSupabaseConfig) {
      return const Stream.empty();
    }
    return ref.watch(inventoryRepositoryProvider).watchItems(spaceId);
  },
);
