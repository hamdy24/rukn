import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/config/app_config.dart';
import '../../core/offline/offline_queue.dart';
import '../../core/offline/offline_replay.dart';
import 'inventory_item.dart';
import 'inventory_repository.dart';
import 'supabase_inventory_remote_source.dart';

final inventoryRepositoryProvider = Provider<InventoryRepository>((ref) {
  if (!AppConfig.hasSupabaseConfig) {
    throw StateError('Supabase not configured (config.json missing)');
  }
  return InventoryRepository(
    SupabaseInventoryRemoteSource(Supabase.instance.client),
  );
});

/// Realtime item list for the active space (FR-INV-02) with offline
/// fallback (NFR-01): cached snapshot first, live updates after.
final itemsProvider = StreamProvider.autoDispose
    .family<List<InventoryItem>, String>((ref, spaceId) async* {
      if (spaceId.isEmpty) {
        yield const [];
        return;
      }

      final offline = ref.read(offlineQueueProvider);
      final cached = await offline.loadSnapshot(spaceId);
      if (cached != null) yield cached;

      if (!AppConfig.hasSupabaseConfig) return;

      try {
        await for (final items
            in ref.watch(inventoryRepositoryProvider).watchItems(spaceId)) {
          await offline.saveSnapshot(spaceId, items);
          yield items;
          // Live stream flowing = we are online → drain any queued mutations.
          unawaited(replayWithSupabase());
        }
      } catch (e) {
        // Network failure while live-streaming: keep whatever the cache gave.
        if (cached == null) rethrow;
      }
    });
