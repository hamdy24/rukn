import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/routing/app_routes.dart';

import '../../core/widgets/ledger_art.dart';
import '../../core/widgets/mistara.dart';
import '../spaces/spaces_providers.dart';
import 'notifications_providers.dart';

/// Chronological activity log + notification prefs (FR-NOT-01/03).
class ActivityScreen extends ConsumerWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spacesAsync = ref.watch(spacesProvider);
    final storedSpaceId = ref.watch(lastActiveSpaceIdProvider).value ?? '';
    final prefsAsync = ref.watch(notificationPrefsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Activity')),
      body: spacesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Could not load: $e')),
        data: (spaces) {
          if (spaces.isEmpty) {
            return EmptyLedger(
              art: const CornerArt(),
              title: 'No space yet',
              body: 'Activity and notification settings live inside a '
                  'space — create your corner or join your partner\u2019s.',
              action: FilledButton(
                onPressed: () => context.push(AppRoutes.spaces),
                child: const Text('Open spaces'),
              ),
            );
          }
          final spaceId =
              resolveActiveSpaceId(spaces, storedSpaceId);
          final muted =
              prefsAsync.value?.isMuted(spaceId) ?? false;

          return Column(
            children: [
              SectionHeading('Notify me', first: true),
              ListTile(
                leading: const Icon(Icons.notifications_outlined),
                title: const Text('Mute notifications for this space'),
                trailing: Switch(
                  value: muted,
                  onChanged: (_) =>
                      ref.read(notificationPrefsProvider.notifier)
                          .toggleMute(spaceId),
                ),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.priority_high),
                title: const Text('URGENT items only'),
                trailing: Switch(
                  value: prefsAsync.value?.urgentOnly ?? false,
                  onChanged: (v) =>
                      ref.read(notificationPrefsProvider.notifier)
                          .setUrgentOnly(v),
                ),
              ),
              SectionHeading('The log'),
              Expanded(
                child: _EventList(spaceId: spaceId),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _EventList extends ConsumerWidget {
  const _EventList({required this.spaceId});

  final String spaceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventsAsync = ref.watch(activityProvider(spaceId));

    return eventsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Could not load activity: $e')),
      data: (events) => events.isEmpty
          ? EmptyLedger(
              art: const CornerArt(),
              title: 'Nothing has happened yet',
              body: 'When someone adds, edits, or buys something, the '
                  'line appears here — the household\u2019s trail of hands.',
            )
          : ListView.separated(
              itemCount: events.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final event = events[index];
                return ListTile(
                  title: Text(event.message),
                  subtitle: Text(
                    event.createdAt.toLocal().toString().substring(0, 16),
                  ),
                );
              },
            ),
    );
  }
}
