import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/l10n/locale_codes.dart';
import '../../core/offline/offline_queue.dart';
import '../../core/routing/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/button.dart';
import '../../core/widgets/ledger_art.dart';
import '../../core/widgets/mistara.dart';
import '../../core/widgets/nav_dock.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/auth_providers.dart';
import '../inventory/inventory_item.dart';
import '../spaces/space_model.dart';
import '../spaces/spaces_screen.dart';
import '../inventory/item_widgets.dart';
import '../spaces/spaces_providers.dart';
import 'notifications_providers.dart';

final _activityQueuedProvider = FutureProvider.autoDispose<int>(
  (ref) => ref.watch(offlineQueueProvider).pendingCount(),
);

/// B7 Activity Feed (FR-NOT-01/03) to design: a dated chronological feed of
/// the four event types with icon discs and per-event chevrons; notification
/// preferences moved to their own `/notifications` screen (J-12). The header
/// keeps the space switcher and exposes the bell route one tap away.
class ActivityScreen extends ConsumerWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final spacesAsync = ref.watch(spacesProvider);
    final storedSpaceId = ref.watch(lastActiveSpaceIdProvider).value ?? '';
    final queued = ref.watch(_activityQueuedProvider).value ?? 0;

    return Scaffold(
      body: SafeArea(
        child: spacesAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text(l10n.loadFailed('$e'))),
          data: (spaces) {
            if (spaces.isEmpty) {
              return _NoSpace(l10n: l10n, theme: theme);
            }
            final spaceId = resolveActiveSpaceId(spaces, storedSpaceId);
            Space? space;
            for (final s in spaces) {
              if (s.id == spaceId) {
                space = s;
                break;
              }
            }
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.pageMargin,
                  ).copyWith(top: AppTheme.gutterLg),
                  child: Row(
                    children: [
                      PillIconButton(
                        icon: Icons.arrow_back,
                        tooltip: MaterialLocalizations.of(
                          context,
                        ).backButtonTooltip,
                        onPressed: () => context.canPop()
                            ? context.pop()
                            : context.go(AppRoutes.home),
                      ),
                      const SizedBox(width: AppTheme.gutterSm),
                      Expanded(
                        child: InkWell(
                          onTap: () => showSpaceSwitchSheet(context),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.activityTitle,
                                style: theme.textTheme.headlineLarge?.copyWith(
                                  fontFamily: AppTheme.displayOf(context),
                                ),
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Flexible(
                                    child: Text(
                                      '${space?.name ?? l10n.appTitle} · '
                                      '${space?.currency ?? ''}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: scheme.onSurfaceVariant,
                                          ),
                                    ),
                                  ),
                                  Icon(
                                    Icons.expand_more,
                                    size: 16,
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: AppTheme.gutterSm),
                      PillIconButton(
                        icon: Icons.notifications_outlined,
                        tooltip: l10n.notificationPrefs,
                        onPressed: () => context.push(AppRoutes.notifications),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppTheme.gutterMd),
                if (queued > 0)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.pageMargin,
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(AppTheme.gutterMd),
                      decoration: BoxDecoration(
                        color: scheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.sync,
                            size: 16,
                            color: scheme.onSecondaryContainer,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              l10n.invQueuedSync(queued),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSecondaryContainer,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                Expanded(child: _EventList(spaceId: spaceId)),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _EventList extends ConsumerWidget {
  const _EventList({required this.spaceId});

  final String spaceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final spaces = ref.watch(spacesProvider).value ?? const [];
    final members = ref.watch(spaceMembersProvider(spaceId)).value;
    final currentUser = ref.watch(currentUserProvider);
    final eventsAsync = ref.watch(activityProvider(spaceId));
    final locale = Localizations.localeOf(context).toString();

    return eventsAsync.when(
      loading: () => const _Skeleton(),
      error: (e, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.pageMargin),
          child: Text(l10n.loadFailedActivity('$e')),
        ),
      ),
      data: (events) {
        if (events.isEmpty) {
          return _EmptyState(l10n: l10n, theme: theme);
        }
        final groups = <String, List<ActivityEvent>>{};
        for (final event in events) {
          groups
              .putIfAbsent(_dayLabel(event.createdAt, locale, l10n), () => [])
              .add(event);
        }

        return ListView(
          padding: EdgeInsets.fromLTRB(
            AppTheme.pageMargin,
            AppTheme.gutterSm,
            AppTheme.pageMargin,
            NavDock.clearanceOf(context),
          ),
          children: [
            for (final entry in groups.entries) ...[
              Row(
                children: [
                  Expanded(
                    child: Text(
                      entry.key,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  // Design shows the cap hint on the first (Today) group
                  // only — repeating it on every date would be noise.
                  if (entry.key == groups.keys.first) ...[
                    const SizedBox(width: AppTheme.gutterSm),
                    Text(
                      l10n.activityLatest50,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: AppTheme.gutterSm),
              for (final event in entry.value) ...[
                _EventCard(
                  event: event,
                  actor: _actorOf(event, members, currentUser?.id, l10n),
                  locale: locale,
                ),
                const SizedBox(height: AppTheme.gutterSm),
              ],
              const SizedBox(height: AppTheme.gutterSm),
            ],
            Text(
              l10n.showingUpTo50(
                spaces.isEmpty
                    ? l10n.appTitle
                    : spaces
                          .firstWhere(
                            (s) => s.id == spaceId,
                            orElse: () => spaces.first,
                          )
                          .name,
              ),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        );
      },
    );
  }

  String _dayLabel(DateTime date, String locale, AppLocalizations l10n) {
    final local = date.toLocal();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(local.year, local.month, local.day);
    if (day == today) return l10n.activityToday;
    if (day == today.subtract(const Duration(days: 1))) {
      return l10n.activityYesterday;
    }
    return DateFormat.MMMd(locale).format(local);
  }

  String _actorOf(
    ActivityEvent event,
    List<SpaceMember>? members,
    String? currentUserId,
    AppLocalizations l10n,
  ) {
    if (event.actorId != null && event.actorId == currentUserId) {
      return l10n.memberYou(l10n.someone);
    }
    if (members != null) {
      for (final member in members) {
        if (member.userId == event.actorId) {
          final name = member.displayName?.trim() ?? '';
          if (name.isNotEmpty) return name;
        }
      }
    }
    return l10n.someone;
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({
    required this.event,
    required this.actor,
    required this.locale,
  });

  final ActivityEvent event;
  final String actor;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final radius = BorderRadius.circular(12); // design `rounded-md`

    final (IconData icon, Color bg, Color fg, String title, String note) =
        _eventView(context, l10n, event);
    final time = DateFormat.jm(locale).format(event.createdAt.toLocal());

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: AppTheme.shadowSm,
      ),
      child: Material(
        color: scheme.surfaceContainerLowest,
        shape: RoundedRectangleBorder(borderRadius: radius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: event.itemId == null
              ? null
              : () => context.push(AppRoutes.inventoryItem(event.itemId!)),
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.all(AppTheme.gutterMd),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
                  child: Icon(icon, size: 20, color: fg),
                ),
                const SizedBox(width: AppTheme.gutterSm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.bodyLarge,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        [if (note.isNotEmpty) note, time].join(' · '),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                if (event.itemId != null) ...[
                  const SizedBox(width: AppTheme.gutterSm),
                  Icon(
                    Localizations.localeOf(context).languageCode == kLocaleAr
                        ? Icons.chevron_left
                        : Icons.chevron_right,
                    size: 18,
                    color: scheme.onSurfaceVariant,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  (IconData, Color, Color, String, String) _eventView(
    BuildContext context,
    AppLocalizations l10n,
    ActivityEvent event,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final item =
        event.payload['item_name'] as String? ?? l10n.categoryFieldLabel;
    final status = StockStatus.fromValue(
      event.payload['stock_status'] as String? ?? 'IN_STOCK',
    );
    return switch (event.eventType) {
      'ITEM_ADDED' => (
        Icons.add_circle,
        scheme.surfaceContainer,
        scheme.primary,
        l10n.eventAdded(actor, item),
        '',
      ),
      'ITEM_EDITED' => (
        Icons.edit,
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
        l10n.eventEdited(actor, item, statusLabelOf(l10n, status)),
        '',
      ),
      'ITEM_PURCHASED' => (
        Icons.shopping_bag,
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
        l10n.eventPurchased(actor, item),
        '',
      ),
      'MEMBER_JOINED' => (
        Icons.person_add,
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
        l10n.eventMemberJoined(
          actor,
          event.payload['space_name'] as String? ?? l10n.appTitle,
        ),
        l10n.equalMemberNote,
      ),
      _ => (
        Icons.history,
        scheme.surfaceContainer,
        scheme.onSurfaceVariant,
        event.eventType,
        l10n.activityTitle,
      ),
    };
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.l10n, required this.theme});

  final AppLocalizations l10n;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    final scheme = theme.colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.pageMargin),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppTheme.gutterXl),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            boxShadow: AppTheme.shadowSm,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            spacing: AppTheme.gutterMd,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: scheme.surfaceContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.history,
                  size: 24,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              Text(
                l10n.activityNoTitle,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontFamily: AppTheme.displayOf(context),
                ),
                textAlign: TextAlign.center,
              ),
              Text(
                l10n.activityNoBody,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppTheme.gutterXs),
              SizedBox(
                height: 44,
                child: PillButton(
                  l10n.openInventory,
                  onPressed: () => context.go(AppRoutes.inventory),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoSpace extends StatelessWidget {
  const _NoSpace({required this.l10n, required this.theme});

  final AppLocalizations l10n;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return EmptyLedger(
      art: const CornerArt(),
      title: l10n.activityNoSpaceTitle,
      body: l10n.activityNoSpaceBody,
      action: PillButton(
        l10n.chooseSpace,
        onPressed: () => context.push(AppRoutes.spaces),
      ),
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.pageMargin),
      child: Column(
        children: [
          for (var i = 0; i < 3; i++) ...[
            Container(
              height: 64,
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(12),
                boxShadow: AppTheme.shadowSm,
              ),
            ),
            if (i < 2) const SizedBox(height: AppTheme.gutterSm),
          ],
        ],
      ),
    );
  }
}
