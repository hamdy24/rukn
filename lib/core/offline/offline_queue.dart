import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/inventory/inventory_item.dart';

/// Offline supermarket mode (NFR-01).
///
/// Design (deliberately dependency-free — no connectivity plugin):
/// - Reads: last snapshot of each space's items is cached; the provider
///   yields the cache first, then live Supabase updates overwrite it. When
///   offline the cache is what the user sees.
/// - Writes: mutations that fail with a network error are queued as JSON
///   ops and replayed when connectivity returns (app start, next successful
///   network call, or next cache refresh).
class OfflineQueue {
  static const _kQueueKey = 'offline_mutation_queue';
  static const _cacheKeyPrefix = 'items_cache_';

  /// Saves the latest items snapshot for a space.
  Future<void> saveSnapshot(String spaceId, List<InventoryItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      '$_cacheKeyPrefix$spaceId',
      jsonEncode(items.map((i) => i.toMap()).toList()),
    );
  }

  /// Last known items for a space, or null if never loaded.
  Future<List<InventoryItem>?> loadSnapshot(String spaceId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('$_cacheKeyPrefix$spaceId');
    if (raw == null) return null;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => InventoryItem.fromMap((e as Map).cast<String, dynamic>()))
          .toList();
    } catch (_) {
      return null;
    }
  }

  /// Enqueues a failed mutation. [op] is a stable operation name consumed
  /// by [replay].
  Future<void> enqueue(Map<String, dynamic> op) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kQueueKey);
    final list = raw == null
        ? <dynamic>[]
        : jsonDecode(raw) as List<dynamic>;
    list.add(op);
    await prefs.setString(_kQueueKey, jsonEncode(list));
  }

  Future<int> pendingCount() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kQueueKey);
    if (raw == null) return 0;
    return (jsonDecode(raw) as List).length;
  }

  /// All queued ops in FIFO order (a snapshot copy).
  Future<List<Map<String, dynamic>>> loadAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kQueueKey);
    if (raw == null) return const [];
    return (jsonDecode(raw) as List)
        .map((e) => (e as Map).cast<String, dynamic>())
        .toList();
  }

  /// Drops the first [n] ops — used by the replay loop after each op is
  /// applied (or permanently rejected), preserving the remaining FIFO order.
  Future<void> removeFirst(int n) async {
    if (n <= 0) return;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kQueueKey);
    if (raw == null) return;
    final list = jsonDecode(raw) as List;
    if (n >= list.length) {
      await prefs.remove(_kQueueKey);
      return;
    }
    await prefs.setString(_kQueueKey, jsonEncode(list.sublist(n)));
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kQueueKey);
  }
}

final offlineQueueProvider = Provider<OfflineQueue>((ref) => OfflineQueue());

/// Stable operation names in a queued payload (`enqueue` → replay
/// contract) — the one place the op tags are spelled.
const kOpCheckout = 'checkout';
const kOpToggle = 'toggle';
const kOpCreateItem = 'create_item';

/// Failure markers of a transport-level error, lowercased — the one
/// place the sniffing strings live (the queue, checkout/toggle screens,
/// the join-space offline banner and the auth offline banner all
/// classify through this).
const _transportFailureMarkers = [
  'socketexception',
  'clientexception',
  'failed host lookup',
  'no address associated',
  'connection',
  'timeout',
  'timed out',
  'network',
  'failed to fetch',
];

/// True when [error] looks like a transport failure (queue it) rather than
/// a business/validation error (surface it).
bool isNetworkError(Object error) {
  final text = error.toString().toLowerCase();
  return _transportFailureMarkers.any(text.contains);
}
