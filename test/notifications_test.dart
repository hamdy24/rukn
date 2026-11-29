import 'package:flutter_test/flutter_test.dart';
import 'package:rukn/features/notifications/notifications_providers.dart';

void main() {
  test('activity event message follows FR-NOT-01 templates', () {
    final added = ActivityEvent(
      eventId: 'e1',
      spaceId: 's1',
      eventType: 'ITEM_ADDED',
      createdAt: DateTime(2026, 1, 1),
      payload: {
        'item_name': 'Rice',
        'space_name': 'Our Home',
        'stock_status': 'OUT_OF_STOCK',
      },
    );
    expect(added.message, 'Added Rice to Our Home');

    final bought = ActivityEvent(
      eventId: 'e2',
      spaceId: 's1',
      eventType: 'ITEM_PURCHASED',
      createdAt: DateTime(2026, 1, 1),
      payload: {'item_name': 'Milk'},
    );
    expect(bought.message, 'Bought Milk');

    final joined = ActivityEvent(
      eventId: 'e3',
      spaceId: 's1',
      eventType: 'MEMBER_JOINED',
      createdAt: DateTime(2026, 1, 1),
    );
    expect(joined.message, 'A member joined');
  });

  test('mute preference matches space id only', () {
    const prefs = NotificationPrefs(mutedSpaceIds: {'s1'});
    expect(prefs.isMuted('s1'), isTrue);
    expect(prefs.isMuted('s2'), isFalse);
    expect(const NotificationPrefs().isMuted('s1'), isFalse);
  });
}
