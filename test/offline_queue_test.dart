import 'package:flutter_test/flutter_test.dart';
import 'package:rukn/core/offline/offline_queue.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  group('OfflineQueue', () {
    test('enqueue → pendingCount → clear (FR/NFR-01 replay path)', () async {
      final queue = OfflineQueue();
      await queue.clear();
      expect(await queue.pendingCount(), 0);

      await queue.enqueue({'op': kOpCheckout, 'item_id': 'i1', 'price': 10});
      await queue.enqueue({'op': kOpToggle, 'item_id': 'i2'});
      expect(await queue.pendingCount(), 2);

      await queue.clear();
      expect(await queue.pendingCount(), 0);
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
      expect(isNetworkError(Exception('SocketException: connection reset')),
          isTrue);
      expect(isNetworkError('Connection closed before full header was received'),
          isTrue);
      expect(isNetworkError('operation timeout'), isTrue);
      expect(
          isNetworkError(
              'ClientException: No address associated with host example.com'),
          isTrue);
      expect(isNetworkError('No address associated with host example.com'),
          isTrue);
    });

    test('business errors are not queued', () {
      expect(isNetworkError('duplicate key value violates unique constraint'),
          isFalse);
      expect(isNetworkError('Invalid invite code'), isFalse);
      expect(isNetworkError('Row-level security policy violation'), isFalse);
    });
  });
}
