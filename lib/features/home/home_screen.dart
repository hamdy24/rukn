import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/locale_provider.dart';
import '../../core/offline/offline_queue.dart';
import '../../core/routing/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatter.dart';
import '../../core/widgets/badge.dart';
import '../../core/widgets/button.dart';
import '../../core/widgets/card.dart';
import '../../core/widgets/ledger_art.dart';
import '../../core/widgets/mistara.dart';
import '../../core/widgets/nav_dock.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/auth_providers.dart';
import '../categories/categories_providers.dart';
import '../categories/category.dart';
import '../inventory/inventory_item.dart';
import '../inventory/inventory_providers.dart';
import '../notifications/notifications_providers.dart';
import '../shopping/shopping_providers.dart';
import '../spaces/space_model.dart';
import '../spaces/spaces_providers.dart';
import '../spaces/spaces_screen.dart';

/// Entries of the interim masthead gear popup (until Settings lands).
enum _MastheadMenu { language, signOut }

/// Dismissal flag for the Home "needed items" hint, persisted in prefs.
const _kHintHomeNeededFlag = 'hint_home_needed';

/// One-shot count of replay-pending offline writes for the sync pill
/// (the queue exposes no stream — read when Home mounts, per B1 pill).
final _queuedOpsProvider = FutureProvider.autoDispose<int>(
  (ref) => ref.watch(offlineQueueProvider).pendingCount(),
);

/// Home = the canonical B4 "Home Dashboard": space-switch masthead with
/// sync pill and header actions, the emerald Market-Run summary card
/// (derived from Low & Out of Stock), Recently Updated cards, and
/// Household Updates. Responsive by D-012 — gutters and constraints only.
///
/// Interim affordances kept alive until their stages land (Feature
/// Impact Register): the gear carries the language/sign-out popup (moves
/// to Settings in Stage 7 "home header cleanup"), the masthead opens the
/// B3 quick-switch sheet (Stage 6; "Manage all" inside it opens Spaces),
/// the Replay-intro row stays until Settings exists (J-10 "keep both"),
/// and the B1 bell keeps Activity one tap away (J-20).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final spacesSnap = ref.watch(spacesProvider);
    final spaces = spacesSnap.value ?? const [];
    final storedId = ref.watch(lastActiveSpaceIdProvider).value ?? '';
    final spaceId = resolveActiveSpaceId(spaces, storedId);
    Space? space;
    for (final s in spaces) {
      if (s.id == spaceId) {
        space = s;
        break;
      }
    }

    // Before a space exists the masthead still renders (app-title
    // fallback, old AppBar behavior) and the loading/error/empty answer
    // takes the content slot inside the same ListView.
    final activeSpace = space;
    final itemsSnap = ref.watch(itemsProvider(spaceId));
    final items = itemsSnap.value ?? const [];
    final needed = filterNeeded(items)..sort(compareByPriority);
    final categories = ref.watch(categoriesProvider(spaceId)).value ?? const [];
    final activity = ref.watch(activityProvider(spaceId)).value ?? const [];
    final members = ref.watch(spaceMembersProvider(spaceId)).value;
    final queued = ref.watch(_queuedOpsProvider).value ?? 0;

    // Inventory status counts for the summary strip (design 42 / 6 / 4).
    var inStock = 0;
    var lowStock = 0;
    var outOfStock = 0;
    for (final item in items) {
      switch (item.stockStatus) {
        case StockStatus.inStock:
          inStock++;
        case StockStatus.lowStock:
          lowStock++;
        case StockStatus.outOfStock:
          outOfStock++;
      }
    }

    // Recently Updated: newest first (nulls last), three cards like the
    // design; "View all" carries the full inventory count.
    final recent = [...items]
      ..sort((a, b) {
        final at = a.updatedAt;
        final bt = b.updatedAt;
        if (at == null && bt == null) return 0;
        if (at == null) return 1;
        if (bt == null) return -1;
        return bt.compareTo(at);
      });
    final recentTop = recent.take(3).toList();

    String displayNameOf(String? actorId) {
      if (actorId == null || members == null) return '';
      for (final m in members) {
        if (m.userId == actorId) return (m.displayName ?? '').trim();
      }
      return '';
    }

    final scheme = theme.colorScheme;

    return Scaffold(
      body: ListView(
        // Dock clearance (design page `pb-24`): last section ends above
        // the floating pill, scaling with the system inset.
        padding: EdgeInsets.only(bottom: NavDock.clearanceOf(context)),
        children: [
          // Masthead: space quick-switch + sync pill + bell + gear.
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppTheme.pageMargin,
              AppTheme.gutterLg,
              AppTheme.pageMargin,
              0,
            ),
            child: _Masthead(
              space: activeSpace,
              memberLabel: activeSpace == null
                  ? null
                  : members == null
                  ? activeSpace.currency
                  : '${l10n.membersCount(members.length)} · '
                        '${activeSpace.currency}',
              queued: queued,
              onSwitchSpace: () => showSpaceSwitchSheet(context),
              onActivity: () => context.push(AppRoutes.activity),
              onLanguage: () => ref.read(localeProvider.notifier).toggle(),
              onSignOut: () => ref.read(authRepositoryProvider).signOut(),
            ),
          ),
          if (activeSpace == null)
            // No space yet: the empty/loading/error answer takes the
            // content slot (there is nothing to switch to or summarize).
            spacesSnap.hasError
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppTheme.pageMargin,
                      10,
                      AppTheme.pageMargin,
                      6,
                    ),
                    child: Text(
                      'Could not load spaces: ${spacesSnap.error}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  )
                : !spacesSnap.hasValue
                ? const _SkeletonRows()
                : Padding(
                    padding: _sectionInsets,
                    child: EmptyLedger(
                      art: const CornerArt(),
                      title: l10n.emptyCornerTitle,
                      body: l10n.emptyCornerBody,
                      action: FilledButton(
                        onPressed: () => context.push(AppRoutes.spaces),
                        child: Text(l10n.createOrJoinSpace),
                      ),
                    ),
                  )
          else ...[
            DismissibleHint(
              flagKey: _kHintHomeNeededFlag,
              message: l10n.hintNeeded,
            ),
            if (itemsSnap.hasError)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppTheme.pageMargin,
                  10,
                  AppTheme.pageMargin,
                  6,
                ),
                child: Text(
                  'Could not load items: ${itemsSnap.error}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              )
            else if (!itemsSnap.hasValue)
              const _SkeletonRows()
            else ...[
              // Market-Run summary card (derived basket + status counts).
              Padding(
                padding: _sectionInsets,
                child: _MarketRunCard(
                  money: formatMoney(
                    estimatedBasketTotal(needed),
                    activeSpace.currency,
                    Localizations.localeOf(context),
                  ),
                  readyCount: needed.length,
                  inStock: inStock,
                  lowStock: lowStock,
                  outOfStock: outOfStock,
                  onOpenList: () => context.go(AppRoutes.shopping),
                  onOpenInventory: () => context.go(AppRoutes.inventory),
                ),
              ),

              // Recently Updated.
              if (recentTop.isNotEmpty)
                Padding(
                  padding: _sectionInsets,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.recentlyUpdated,
                              style: theme.textTheme.headlineMedium?.copyWith(
                                color: scheme.onSurface,
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: () => context.go(AppRoutes.inventory),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Text(
                                l10n.viewAllCount(items.length),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: scheme.primary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppTheme.gutterSm),
                      for (final item in recentTop) ...[
                        LedgerCard(
                          variant: LedgerCardVariant.elevated,
                          // Interim target: the B4 ItemDetails surface
                          // arrives with the inventory stage.
                          onTap: () => context.go(AppRoutes.inventory),
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        item.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(color: scheme.onSurface),
                                      ),
                                      Text(
                                        _recentSubtitle(l10n, categories, item),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: scheme.onSurfaceVariant,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: AppTheme.gutterSm),
                                _statusBadge(l10n, item.stockStatus),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: AppTheme.gutterSm),
                      ],
                    ],
                  ),
                ),

              // Household Updates (activity feed restyled; only rendered
              // once events exist, so the section never shows an empty box).
              if (activity.isNotEmpty)
                Padding(
                  padding: _sectionInsets,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.householdUpdates,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: AppTheme.gutterSm),
                      LedgerCard(
                        variant: LedgerCardVariant.interactive,
                        padding: const EdgeInsets.all(AppTheme.gutterMd),
                        children: [
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (var i = 0; i < activity.length; i++)
                                _ActivityRow(
                                  first: i == 0,
                                  tinted: i.isOdd,
                                  initial: switch (displayNameOf(
                                    activity[i].actorId,
                                  )) {
                                    '' => null,
                                    final name =>
                                      name.characters.first.toUpperCase(),
                                  },
                                  message: activity[i].message,
                                  timeLabel: _timeAgo(
                                    context,
                                    activity[i].createdAt,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

              // Interim: Replay intro until Settings exists (J-10).
              Padding(
                padding: _sectionInsets,
                child: _LinkRow(
                  icon: Icons.info_outline,
                  title: l10n.replayTitle,
                  subtitle: l10n.replaySubtitle,
                  onTap: () => context.go(AppRoutes.welcome),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  static const _sectionInsets = EdgeInsets.fromLTRB(
    AppTheme.pageMargin,
    AppTheme.gutterLg,
    AppTheme.pageMargin,
    0,
  );

  /// `Category · 0.2 L left · URGENT` (design sentence: `Dairy · 0.2 L
  /// left · Essential`; priority keeps the existing stamp casing until the
  /// Stage-8 copy pass).
  static String _recentSubtitle(
    AppLocalizations l10n,
    List<Category> categories,
    InventoryItem item,
  ) {
    final parts = <String>[categoryLabel(categories, item.categoryId)];
    final qty = item.remainingQuantity;
    if (qty != null) {
      final n = qty == qty.roundToDouble() ? qty.toInt().toString() : '$qty';
      final unit = item.remainingUnit;
      parts.add(
        l10n.remainingLeft(unit == null || unit.isEmpty ? n : '$n $unit'),
      );
    }
    parts.add(switch (item.priority) {
      Priority.urgent => l10n.priorityUrgent,
      Priority.essential => l10n.priorityEssential,
      Priority.optional => l10n.priorityOptional,
    });
    return parts.join(' · ');
  }

  static StatusBadge _statusBadge(AppLocalizations l10n, StockStatus s) =>
      switch (s) {
        StockStatus.inStock => StatusBadge(
          l10n.badgeInStock,
          tone: BadgeTone.success,
          icon: Icons.check_circle,
        ),
        StockStatus.lowStock => StatusBadge(
          l10n.badgeLowStock,
          tone: BadgeTone.warning,
          icon: Icons.warning,
        ),
        StockStatus.outOfStock => StatusBadge(
          l10n.badgeOutOfStock,
          tone: BadgeTone.error,
          icon: Icons.error,
        ),
      };
}

/// Design-relative time for Household Updates rows: `Just now` →
/// `2 minutes ago` → `3 hours ago` → `Yesterday` / `5 days ago`.
String _timeAgo(BuildContext context, DateTime createdAt) {
  final l10n = AppLocalizations.of(context);
  final diff = DateTime.now().toLocal().difference(createdAt.toLocal());
  if (diff.inMinutes < 1) return l10n.timeAgoJustNow;
  if (diff.inHours < 1) return l10n.timeAgoMinutes(diff.inMinutes);
  if (diff.inDays < 1) return l10n.timeAgoHours(diff.inHours);
  return l10n.timeAgoDays(diff.inDays);
}

/// Masthead row: space quick-switch (avatar + name + `members · CODE`),
/// sync pill, Activity bell, Settings gear.
class _Masthead extends StatelessWidget {
  const _Masthead({
    required this.space,
    required this.memberLabel,
    required this.queued,
    required this.onSwitchSpace,
    required this.onActivity,
    required this.onLanguage,
    required this.onSignOut,
  });

  final Space? space;
  final String? memberLabel;
  final int queued;
  final VoidCallback onSwitchSpace;
  final VoidCallback onActivity;
  final VoidCallback onLanguage;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final scheme = theme.colorScheme;
    return Row(
      children: [
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            onTap: onSwitchSpace,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  const _SpaceAvatar(),
                  const SizedBox(width: AppTheme.gutterSm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                // App-title fallback before a space exists
                                // (old AppBar behavior).
                                space?.name ?? l10n.appTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleMedium,
                              ),
                            ),
                            const SizedBox(width: 2),
                            Icon(
                              Icons.expand_more,
                              size: 18,
                              color: scheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                        if (memberLabel != null)
                          Text(
                            memberLabel!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: AppTheme.gutterSm),
        _SyncPill(queued: queued),
        const SizedBox(width: AppTheme.gutterXs),
        _HeaderIcon(
          icon: Icons.notifications_outlined,
          tooltip: l10n.activityTitle,
          color: scheme.onSurfaceVariant,
          onTap: onActivity,
        ),
        const SizedBox(width: AppTheme.gutterXs),
        // Interim: the gear carries the language/sign-out menu until the
        // Settings screen lands (Stage 7 "home header cleanup").
        PopupMenuButton<_MastheadMenu>(
          onSelected: (value) {
            if (value == _MastheadMenu.language) {
              onLanguage();
            } else {
              onSignOut();
            }
          },
          itemBuilder: (_) => [
            PopupMenuItem(
              value: _MastheadMenu.language,
              child: Text(l10n.languageToggle),
            ),
            PopupMenuItem(
              value: _MastheadMenu.signOut,
              child: Text(l10n.signOut),
            ),
          ],
          child: Tooltip(
            message: l10n.moreOptions,
            child: _HeaderIconSurface(
              child: Icon(Icons.settings, size: 20, color: scheme.onSurface),
            ),
          ),
        ),
      ],
    );
  }
}

/// 40×40 round header button surface (design `min-h-40 min-w-40
/// rounded-full bg-surface-container-lowest shadow-sm`).
class _HeaderIconSurface extends StatelessWidget {
  const _HeaderIconSurface({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        shape: BoxShape.circle,
        boxShadow: AppTheme.shadowSm,
      ),
      child: child,
    );
  }
}

/// Tappable header icon (bell → Activity).
class _HeaderIcon extends StatelessWidget {
  const _HeaderIcon({
    required this.icon,
    required this.tooltip,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: _HeaderIconSurface(child: Icon(icon, size: 20, color: color)),
      ),
    );
  }
}

/// Sync pill: `Synced` (primary-container) or `N Queued`
/// (secondary-container) once offline writes are replay-pending (B1
/// states; the app has no connectivity signal, so only the queue is
/// observable — see OfflineQueue).
class _SyncPill extends StatelessWidget {
  const _SyncPill({required this.queued});

  final int queued;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final pending = queued > 0;
    final scheme = theme.colorScheme;
    return Container(
      constraints: const BoxConstraints(minHeight: 36),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: pending ? scheme.secondaryContainer : scheme.primaryContainer,
        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
      ),
      child: Text(
        pending ? l10n.syncQueued(queued) : l10n.synced,
        style: theme.textTheme.labelSmall?.copyWith(
          color: pending
              ? scheme.onSecondaryContainer
              : scheme.onPrimaryContainer,
        ),
      ),
    );
  }
}

/// The Rukn mark (rounded square + arc) painted from the logo SVG so no
/// untracked asset file is needed; strokes follow the theme container
/// tokens (mint/peach in light, dark equivalents in dark mode).
class _SpaceAvatar extends StatelessWidget {
  const _SpaceAvatar();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(color: scheme.primary, shape: BoxShape.circle),
      child: CustomPaint(
        painter: _RuknMarkPainter(
          square: scheme.primaryContainer,
          arc: scheme.secondaryContainer,
        ),
      ),
    );
  }
}

class _RuknMarkPainter extends CustomPainter {
  const _RuknMarkPainter({required this.square, required this.arc});

  final Color square;
  final Color arc;

  @override
  void paint(Canvas canvas, Size size) {
    // Logo viewBox is 32; the design renders it at 20px inside the 40px
    // avatar — one scale (strokes included), centered.
    final side = size.width < size.height ? size.width : size.height;
    final rendered = side * 0.5;
    canvas.translate((size.width - rendered) / 2, (size.height - rendered) / 2);
    canvas.scale(rendered / 32);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(5, 5, 22, 22),
        const Radius.circular(8.5),
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = square,
    );

    final arcPath = Path()
      ..moveTo(12, 20)
      ..cubicTo(12, 15.5817, 15.5817, 12, 20, 12);
    canvas.drawPath(
      arcPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..color = arc,
    );
  }

  @override
  bool shouldRepaint(_RuknMarkPainter old) =>
      old.square != square || old.arc != arc;
}

/// Emerald Market-Run summary card (`card-action`): derived total +
/// ready count + Open List over the three-count inventory strip; each
/// count links to Inventory.
class _MarketRunCard extends StatelessWidget {
  const _MarketRunCard({
    required this.money,
    required this.readyCount,
    required this.inStock,
    required this.lowStock,
    required this.outOfStock,
    required this.onOpenList,
    required this.onOpenInventory,
  });

  final String money;
  final int readyCount;
  final int inStock;
  final int lowStock;
  final int outOfStock;
  final VoidCallback onOpenList;
  final VoidCallback onOpenInventory;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final scheme = theme.colorScheme;
    final empty = readyCount == 0;
    return LedgerCard(
      variant: LedgerCardVariant.action,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.derivedFromLowOut,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.primaryContainer,
                    ),
                  ),
                  const SizedBox(height: 2),
                  // Money pins LTR in both directions (design `dir="ltr"`).
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      money,
                      style: AppTheme.tabular(
                        theme.textTheme.displayMedium,
                      ).copyWith(color: scheme.onPrimary),
                    ),
                  ),
                  const SizedBox(height: 2),
                  if (empty)
                    Row(
                      children: [
                        StatusStamp(
                          l10n.stampAllIn,
                          color: scheme.primaryContainer,
                        ),
                        const SizedBox(width: AppTheme.gutterSm),
                        Expanded(
                          child: Text(
                            l10n.fullyStocked,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.primaryContainer,
                            ),
                          ),
                        ),
                      ],
                    )
                  else
                    Text(
                      l10n.itemsReadyForShopping(readyCount),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.primaryContainer,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: AppTheme.gutterSm),
            PillButton(
              l10n.openList,
              variant: PillButtonVariant.secondary,
              onPressed: onOpenList,
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.only(top: AppTheme.gutterMd),
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: scheme.onPrimary.withValues(alpha: 0.2)),
            ),
          ),
          child: Row(
            children: [
              for (final (label, count) in [
                (l10n.statInStock, inStock),
                (l10n.statLowStock, lowStock),
                (l10n.statOutOfStock, outOfStock),
              ])
                Expanded(
                  child: InkWell(
                    onTap: onOpenInventory,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            label,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.primaryContainer,
                            ),
                          ),
                          Text(
                            '$count',
                            style: AppTheme.tabular(
                              theme.textTheme.headlineMedium,
                            ).copyWith(color: scheme.onPrimary),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// One Household Updates row: avatar, message, relative time; rows after
/// the first sit under a hairline (design `border-t outline-variant`).
class _ActivityRow extends StatelessWidget {
  const _ActivityRow({
    required this.first,
    required this.tinted,
    required this.initial,
    required this.message,
    required this.timeLabel,
  });

  final bool first;
  final bool tinted;
  final String? initial;
  final String message;
  final String timeLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bg = tinted ? scheme.secondaryContainer : scheme.primaryContainer;
    final fg = tinted ? scheme.onSecondaryContainer : scheme.onPrimaryContainer;
    return Container(
      padding: first
          ? EdgeInsets.zero
          : const EdgeInsets.only(top: AppTheme.gutterSm),
      decoration: first
          ? null
          : BoxDecoration(
              border: Border(top: BorderSide(color: scheme.outlineVariant)),
            ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
            child: initial == null
                ? Icon(Icons.person, size: 18, color: fg)
                : Text(
                    initial!,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: fg,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
          const SizedBox(width: AppTheme.gutterSm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurface,
                  ),
                ),
                Text(
                  timeLabel,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Ruled navigation row (interim Replay-intro entry, J-10).
class _LinkRow extends StatelessWidget {
  const _LinkRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      child: Container(
        // Horizontal inset comes from the section gutter; only the
        // vertical padding and hairline live here.
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: theme.colorScheme.outline)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 22, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleMedium),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const FlowChevron(),
          ],
        ),
      ),
    );
  }
}

/// Loading stand-in: three ruled rows, so a stream that hasn't produced
/// a value yet reads as "board being written", never as "empty" (U2).
class _SkeletonRows extends StatelessWidget {
  const _SkeletonRows();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        for (var i = 0; i < 3; i++)
          Container(
            height: 56,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: theme.colorScheme.outline),
              ),
            ),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Container(
                width: i == 1 ? 140 : 110,
                height: 12,
                decoration: BoxDecoration(
                  color: theme.colorScheme.outline.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
