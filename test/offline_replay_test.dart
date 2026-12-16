import 'package:flutter_test/flutter_test.dart';
import 'package:rukn/core/offline/offline_queue.dart';
import 'package:rukn/core/offline/offline_replay.dart';
import 'package:rukn/features/inventory/inventory_item.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late OfflineQueue queue;

  ToggleQueuedOp toggle(String itemId) => ToggleQueuedOp(
    itemId: itemId,
    stockStatus: StockStatus.inStock,
    enqueuedAt: DateTime.now(),
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    queue = OfflineQueue();
    await queue.clear();
  });

  group('replayPendingOps', () {
    test('applies all ops in FIFO order and empties the queue', () async {
      await queue.enqueue(toggle('a'));
      await queue.enqueue(toggle('b'));

      final seen = <String>[];
      final applied = await replayPendingOps(
        queue: queue,
        apply: (op) async => seen.add((op as ToggleQueuedOp).itemId),
      );

      expect(applied, 2);
      expect(seen, ['a', 'b']);
      expect(await queue.pendingCount(), 0);
    });

    test('network error stops replay and keeps remaining ops', () async {
      await queue.enqueue(toggle('a'));
      await queue.enqueue(toggle('b'));
      await queue.enqueue(toggle('c'));

      final seen = <String>[];
      final applied = await replayPendingOps(
        queue: queue,
        apply: (op) async {
          final itemId = (op as ToggleQueuedOp).itemId;
          seen.add(itemId);
          if (itemId == 'b') throw Exception('SocketException: offline');
        },
      );

      expect(applied, 1);
      expect(seen, ['a', 'b']);
      // b and c stay queued in order — b must be retried before c.
      expect(await queue.pendingCount(), 2);
      final remaining = await queue.loadAll();
      expect((remaining.first as ToggleQueuedOp).itemId, 'b');
      expect((remaining.last as ToggleQueuedOp).itemId, 'c');
    });

    test('permanently rejected op is dropped, queue keeps draining', () async {
      await queue.enqueue(toggle('a'));
      await queue.enqueue(toggle('bad'));
      await queue.enqueue(toggle('c'));

      final seen = <String>[];
      final applied = await replayPendingOps(
        queue: queue,
        apply: (op) async {
          final itemId = (op as ToggleQueuedOp).itemId;
          seen.add(itemId);
          if (itemId == 'bad') {
            throw Exception('Row-level security policy violation');
          }
        },
      );

      expect(applied, 2);
      expect(seen, ['a', 'bad', 'c']);
      expect(await queue.pendingCount(), 0);
    });

    test('empty queue is a no-op', () async {
      final applied = await replayPendingOps(
        queue: queue,
        apply: (_) async => fail('should not be called'),
      );
      expect(applied, 0);
    });
  });
}
