import 'package:flutter_test/flutter_test.dart';
import 'package:rukn/core/offline/offline_queue.dart';
import 'package:rukn/features/inventory/inventory_item.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  group('OfflineQueue', () {
    test('enqueue → pendingCount → clear (FR/NFR-01 replay path)', () async {
      final queue = OfflineQueue();
      await queue.clear();
      expect(await queue.pendingCount(), 0);

      await queue.enqueue(
        CheckoutQueuedOp(
          itemId: 'i1',
          spaceId: 's1',
          name: 'Milk',
          price: 10,
          quantity: 1,
          enqueuedAt: DateTime.now(),
        ),
      );
      await queue.enqueue(
        ToggleQueuedOp(
          itemId: 'i2',
          stockStatus: StockStatus.outOfStock,
          enqueuedAt: DateTime.now(),
        ),
      );
      expect(await queue.pendingCount(), 2);

      await queue.clear();
      expect(await queue.pendingCount(), 0);
    });

    test('typed ops round-trip through their JSON mappers', () async {
      final queue = OfflineQueue();
      await queue.clear();
      final enqueuedAt = DateTime.now();
      await queue.enqueue(
        CheckoutQueuedOp(
          itemId: 'i1',
          spaceId: 's1',
          name: 'Milk',
          unit: 'L',
          price: 12.5,
          quantity: 2,
          enqueuedAt: enqueuedAt,
        ),
      );

      final ops = await queue.loadAll();
      expect(ops, hasLength(1));
      final op = ops.single as CheckoutQueuedOp;
      expect(op.itemId, 'i1');
      expect(op.spaceId, 's1');
      expect(op.name, 'Milk');
      expect(op.unit, 'L');
      expect(op.price, 12.5);
      expect(op.quantity, 2);
      expect(op.enqueuedAt, enqueuedAt);
    });

    test('unknown wire tag is rejected by the mapper', () async {
      final queue = OfflineQueue();
      // Simulate a corrupt/foreign entry straight through the storage layer.
      SharedPreferences.setMockInitialValues({
        'offline_mutation_queue': '[{"op":"future_kind"}]',
      });
      await expectLater(queue.loadAll(), throwsA(isA<StateError>()));
      SharedPreferences.setMockInitialValues({});
      await queue.clear();
    });

    test('snapshot round-trips items JSON', () async {
      final queue = OfflineQueue();
      await queue.saveSnapshot('space-x', []);
      expect(await queue.loadSnapshot('space-x'), isEmpty);
      expect(await queue.loadSnapshot('never-saved'), isNull);
    });
  });

  group('isNetworkError', () {
    test('detects transport failures', () {
      expect(
        isNetworkError(Exception('SocketException: connection reset')),
        isTrue,
      );
      expect(
        isNetworkError('Connection closed before full header was received'),
        isTrue,
      );
      expect(isNetworkError('operation timeout'), isTrue);
      expect(
        isNetworkError(
          'ClientException: No address associated with host example.com',
        ),
        isTrue,
      );
      expect(
        isNetworkError('No address associated with host example.com'),
        isTrue,
      );
    });

    test('business errors are not queued', () {
      expect(
        isNetworkError('duplicate key value violates unique constraint'),
        isFalse,
      );
      expect(isNetworkError('Invalid invite code'), isFalse);
      expect(isNetworkError('Row-level security policy violation'), isFalse);
    });
  });
}
