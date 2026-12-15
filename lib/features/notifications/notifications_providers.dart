import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/config/app_config.dart';

/// One row of the chronological activity log (FR-NOT-03).
class ActivityEvent {
  const ActivityEvent({
    required this.eventId,
    required this.spaceId,
    required this.eventType,
    required this.createdAt,
    this.actorId,
    this.itemId,
    this.payload = const {},
  });

  final String eventId;
  final String? actorId;

  /// Item this event refers to (null for MEMBER_JOINED / deleted rows) —
  /// the B7 feed uses it for the design's chevron navigation.
  final String? itemId;
  final String spaceId;
  final String eventType;
  final Map<String, dynamic> payload;
  final DateTime createdAt;

  factory ActivityEvent.fromMap(Map<String, dynamic> m) => ActivityEvent(
    eventId: m['event_id'] as String,
    actorId: m['actor_id'] as String?,
    itemId: m['item_id'] as String?,
    spaceId: m['space_id'] as String,
    eventType: m['event_type'] as String,
    payload: (m['payload'] as Map?)?.cast<String, dynamic>() ?? const {},
    createdAt: DateTime.parse(m['created_at'] as String),
  );

  /// Human-readable line per FR-NOT-01 templates.
  String get message {
    final item = payload['item_name'] as String? ?? 'an item';
    final space = payload['space_name'] as String?;
    return switch (eventType) {
      'ITEM_ADDED' => 'Added $item${space != null ? ' to $space' : ''}',
      'ITEM_EDITED' => 'Updated $item',
      'ITEM_PURCHASED' => 'Bought $item',
      'MEMBER_JOINED' => 'A member joined${space != null ? ' $space' : ''}',
      _ => eventType,
    };
  }
}

final activityProvider = StreamProvider.autoDispose
    .family<List<ActivityEvent>, String>((ref, spaceId) {
      if (spaceId.isEmpty || !AppConfig.hasSupabaseConfig) {
        return const Stream.empty();
      }
      return Supabase.instance.client
          .from('activity_events')
          .stream(primaryKey: ['event_id'])
          .eq('space_id', spaceId)
          .order('created_at', ascending: false)
          .limit(50)
          .map((rows) => rows.map(ActivityEvent.fromMap).toList());
    });

const _kMutedSpacesKey = 'muted_space_ids';
const _kUrgentOnlyKey = 'notifications_urgent_only';

/// Per-space mute + priority filter preferences (FR-NOT-03).
class NotificationPrefs {
  const NotificationPrefs({
    this.mutedSpaceIds = const {},
    this.urgentOnly = false,
  });

  final Set<String> mutedSpaceIds;
  final bool urgentOnly;

  bool isMuted(String spaceId) => mutedSpaceIds.contains(spaceId);
}

class NotificationPrefsNotifier extends AsyncNotifier<NotificationPrefs> {
  @override
  Future<NotificationPrefs> build() async {
    final prefs = await SharedPreferences.getInstance();
    return NotificationPrefs(
      mutedSpaceIds: (prefs.getStringList(_kMutedSpacesKey) ?? []).toSet(),
      urgentOnly: prefs.getBool(_kUrgentOnlyKey) ?? false,
    );
  }

  Future<void> toggleMute(String spaceId) async {
    final prefs = await SharedPreferences.getInstance();
    final previous = state.value ?? const NotificationPrefs();
    final current = {...previous.mutedSpaceIds};
    current.contains(spaceId) ? current.remove(spaceId) : current.add(spaceId);
    await prefs.setStringList(_kMutedSpacesKey, current.toList());
    state = AsyncData(
      NotificationPrefs(
        mutedSpaceIds: current,
        urgentOnly: previous.urgentOnly,
      ),
    );
  }

  Future<void> setUrgentOnly(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kUrgentOnlyKey, value);
    state = AsyncData(
      NotificationPrefs(
        mutedSpaceIds: (state.value ?? const NotificationPrefs()).mutedSpaceIds,
        urgentOnly: value,
      ),
    );
  }
}

final notificationPrefsProvider =
    AsyncNotifierProvider<NotificationPrefsNotifier, NotificationPrefs>(
      NotificationPrefsNotifier.new,
    );
