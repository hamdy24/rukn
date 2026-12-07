import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/locale_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/currency.dart';
import '../../core/widgets/ledger_art.dart';
import '../../core/widgets/mistara.dart';
import '../../core/widgets/nav_dock.dart';
import '../../l10n/generated/app_localizations.dart';
import '../auth/auth_providers.dart';
import '../inventory/inventory_item.dart';
import '../inventory/inventory_providers.dart';
import '../shopping/shopping_providers.dart';
import '../spaces/space_model.dart';
import '../spaces/spaces_providers.dart';

/// Home = the ledger dashboard: space masthead, the derived "Needed now"
/// list with status stamps, the basket estimate, and links to everything
/// outside the bottom nav (Spaces, Activity, intro). Ruled rows, no cards.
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
    final itemsSnap = ref.watch(itemsProvider(spaceId));
    final items = itemsSnap.value ?? const [];
    final needed = filterNeeded(items)..sort(compareByPriority);
    // A "basket total" is only factual once at least one checkout price
    // exists; before that it is an estimate (FR-SHP-03).
    final hasPrice = needed.any((i) => i.lastPurchasedPrice != null);

    return Scaffold(
      appBar: AppBar(
        // U9: the app bar is the masthead — one ruled line with the active
        // space name and its currency stamp.
        title: Row(
          children: [
            Expanded(
              child: Text(
                space?.name ?? AppLocalizations.of(context).appTitle,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleLarge,
              ),
            ),
            if (space != null) ...[
              const SizedBox(width: 10),
              StatusStamp(space.currency, color: theme.colorScheme.primary),
            ],
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            tooltip: l10n.moreOptions,
            onSelected: (value) {
              if (value == 'language') {
                ref.read(localeProvider.notifier).toggle();
              } else {
                ref.read(authRepositoryProvider).signOut();
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'language',
                child: Text(AppLocalizations.of(context).languageToggle),
              ),
              PopupMenuItem(value: 'signout', child: Text(l10n.signOut)),
            ],
          ),
        ],
      ),
      body: ListView(
        // Dock clearance (design page `pb-24`): last row ends above the
        // floating pill, scaling with the system inset.
        padding: EdgeInsets.only(bottom: NavDock.clearanceOf(context)),
        children: [
          if (space != null) ...[
            SectionHeading(
              l10n.neededNow,
              trailing: needed.isEmpty
                  ? null
                  : Text(
                      '${needed.length}',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
            ),
            DismissibleHint(
              flagKey: 'hint_home_needed',
              message: l10n.hintNeeded,
            ),
            // U2: never render empty-state copy before the first value.
            if (itemsSnap.hasError)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
                child: Text(
                  'Could not load items: ${itemsSnap.error}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              )
            else if (!itemsSnap.hasValue)
              const _SkeletonRows()
            else ...[
              if (needed.isEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
                  child: Row(
                    children: [
                      StatusStamp(l10n.stampAllIn, color: AppTheme.inStock),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.fullyStocked,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else ...[
                for (final item in needed.take(5)) _NeededRow(item: item),
                // U3: make the take(5) truncation visible and actionable.
                if (needed.length > 5)
                  InkWell(
                    onTap: () => context.go('/shopping'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 14),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: theme.colorScheme.outline),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.seeAllInShopping(needed.length),
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                          const FlowChevron(),
                        ],
                      ),
                    ),
                  ),
              ],
              // U4: the add affordance, as a ruled row (not a FAB).
              InkWell(
                onTap: () => context.go('/inventory'),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: theme.colorScheme.outline),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.add,
                          size: 22, color: theme.colorScheme.primary),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          l10n.addAnItem,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      const FlowChevron(),
                    ],
                  ),
                ),
              ),
              if (needed.isNotEmpty)
                InkWell(
                  onTap: () => context.go('/shopping'),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            // U8a: factual once a checkout price exists.
                            hasPrice
                                ? l10n.basketTotal
                                : l10n.estimatedBasketTotal,
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                        Text(
                          formatMoney(
                            estimatedBasketTotal(needed),
                            space.currency,
                            Localizations.localeOf(context),
                          ),
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const FlowChevron(size: 18),
                      ],
                    ),
                  ),
                ),
            ],
          ] else if (spacesSnap.hasError)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
              child: Text(
                'Could not load spaces: ${spacesSnap.error}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            )
          else if (!spacesSnap.hasValue)
            const _SkeletonRows()
          else
            EmptyLedger(
              art: const CornerArt(),
              title: l10n.emptyCornerTitle,
              body: l10n.emptyCornerBody,
              action: FilledButton(
                onPressed: () => context.push('/spaces'),
                child: Text(l10n.createOrJoinSpace),
              ),
            ),

          SectionHeading(l10n.aroundTheHome),
          _LinkRow(
            icon: Icons.home_outlined,
            title: l10n.spacesTitle,
            subtitle: l10n.spacesSubtitle,
            onTap: () => context.push('/spaces'),
          ),
          _LinkRow(
            icon: Icons.notifications_outlined,
            title: l10n.activityTitle,
            subtitle: l10n.activitySubtitle,
            onTap: () => context.push('/activity'),
          ),
          _LinkRow(
            icon: Icons.info_outline,
            title: l10n.replayTitle,
            subtitle: l10n.replaySubtitle,
            onTap: () => context.go('/welcome'),
          ),
        ],
      ),
    );
  }
}

/// One derived-list row: name + priority note + status stamp, hairline
/// separated by the list itself.
class _NeededRow extends StatelessWidget {
  const _NeededRow({required this.item});

  final InventoryItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final (label, color, filled) = switch (item.stockStatus) {
      StockStatus.inStock => (l10n.stampIn, AppTheme.inStock, false),
      StockStatus.lowStock => (l10n.stampLow, AppTheme.lowStock, false),
      StockStatus.outOfStock =>
        (l10n.stampOut, theme.colorScheme.primary, true),
    };
    return InkWell(
      onTap: () => context.go('/shopping'),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: theme.colorScheme.outline),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.name, style: theme.textTheme.bodyLarge),
                  Text(
                    switch (item.priority) {
                      Priority.urgent => l10n.priorityUrgent,
                      Priority.essential => l10n.priorityEssential,
                      Priority.optional => l10n.priorityOptional,
                    },
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            StatusStamp(label, color: color, filled: filled),
          ],
        ),
      ),
    );
  }
}

/// Ruled navigation row (not a card).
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
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: theme.colorScheme.outline),
          ),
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

/// Loading stand-in: three ruled rows under the heading, so a stream that
/// hasn't produced a value yet reads as "board being written", never as
/// "your corner is empty" (U2).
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
