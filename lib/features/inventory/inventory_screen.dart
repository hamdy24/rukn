import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/offline/offline_queue.dart';
import '../../core/routing/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/button.dart';
import '../../core/widgets/chip.dart';
import '../../core/widgets/input_field.dart';
import '../../core/widgets/ledger_art.dart';
import '../../core/widgets/mistara.dart';
import '../../core/widgets/nav_dock.dart';
import '../../core/widgets/toast.dart';
import '../../l10n/generated/app_localizations.dart';
import '../categories/categories_providers.dart';
import '../categories/category.dart';
import '../../core/utils/formatter.dart';
import '../spaces/space_model.dart';
import '../spaces/spaces_providers.dart';
import 'inventory_item.dart';
import 'inventory_providers.dart';
import 'item_widgets.dart';

/// Prefs flag: the "status toggle" hint shows once, then dismisses for good.
const _kHintToggleFlag = 'hint_inv_toggle';

/// One-shot count of replay-pending offline writes for the design's
/// "N changes queued for sync" banner (the queue exposes no stream —
/// read when the body mounts, same contract as Home's sync pill).
final _queuedOpsProvider = FutureProvider.autoDispose<int>(
  (ref) => ref.watch(offlineQueueProvider).pendingCount(),
);

/// B4 Inventory list (FR-INV-01…03) — no AppBar and no FAB: the headline
/// header carries the Categories / Add pills, then pill search + Status
/// sort, category chips with counts, the pending-sync banner, and design
/// cards where **row tap opens Item Details** while the separate status
/// pill keeps FR-INV-03's OUT → LOW → IN cycle (J-6).
///
/// States per the design's preview strip: populated, empty, no-search,
/// empty-category, loading skeleton, pending sync. The list error state
/// has no design counterpart — it keeps the plain text answer (flagged).
class InventoryScreen extends ConsumerWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final spacesAsync = ref.watch(spacesProvider);
    final storedSpaceId = ref.watch(lastActiveSpaceIdProvider).value ?? '';

    return Scaffold(
      // AppBar-less since the B4 restyle: the status bar must not eat the
      // headline (the pre-refactor screen had an AppBar doing that job).
      body: spacesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(l10n.loadFailed('$e'))),
        data: (spaces) {
          if (spaces.isEmpty) return const _NoSpaces();
          final spaceId = resolveActiveSpaceId(spaces, storedSpaceId);
          Space? space;
          for (final s in spaces) {
            if (s.id == spaceId) {
              space = s;
              break;
            }
          }
          return SafeArea(
            child: _InventoryBody(
              spaceId: spaceId,
              spaceName: space?.name ?? l10n.appTitle,
            ),
          );
        },
      ),
    );
  }
}

class _InventoryBody extends ConsumerStatefulWidget {
  const _InventoryBody({required this.spaceId, required this.spaceName});

  final String spaceId;
  final String spaceName;

  @override
  ConsumerState<_InventoryBody> createState() => _InventoryBodyState();
}

class _InventoryBodyState extends ConsumerState<_InventoryBody> {
  final _search = TextEditingController();
  String _query = '';
  String? _catId; // null → All chip
  bool _sortByStatus = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final itemsSnap = ref.watch(itemsProvider(widget.spaceId));
    final categories =
        ref.watch(categoriesProvider(widget.spaceId)).value ?? const [];
    final queued = ref.watch(_queuedOpsProvider).value ?? 0;
    final items = itemsSnap.value ?? const <InventoryItem>[];

    // Search + category chip filter; the Status toggle sorts OUT → LOW → IN
    // (default order stays the server's created_at sequence).
    final query = _query.trim().toLowerCase();
    final visible = items.where((item) {
      if (_catId != null && item.categoryId != _catId) return false;
      if (query.isNotEmpty && !item.name.toLowerCase().contains(query)) {
        return false;
      }
      return true;
    }).toList();
    if (_sortByStatus) {
      visible.sort(
        (a, b) => b.stockStatus.index.compareTo(a.stockStatus.index),
      );
    }

    return Column(
      children: [
        _Header(
          l10n: l10n,
          theme: theme,
          spaceName: widget.spaceName,
          itemCount: items.length,
        ),
        _SearchRow(
          l10n: l10n,
          controller: _search,
          sortByStatus: _sortByStatus,
          onQueryChanged: (v) => setState(() => _query = v),
          onToggleSort: () => setState(() => _sortByStatus = !_sortByStatus),
        ),
        if (items.isNotEmpty)
          _CategoryChips(
            l10n: l10n,
            categories: categories,
            items: items,
            selectedId: _catId,
            onSelect: (id) => setState(() => _catId = id),
          ),
        if (queued > 0)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppTheme.pageMargin,
              AppTheme.gutterMd,
              AppTheme.pageMargin,
              0,
            ),
            child: _SyncBanner(count: queued),
          ),
        Expanded(child: _buildBody(l10n, theme, items, visible, categories)),
      ],
    );
  }

  Widget _buildBody(
    AppLocalizations l10n,
    ThemeData theme,
    List<InventoryItem> items,
    List<InventoryItem> visible,
    List<Category> categories,
  ) {
    final itemsSnap = ref.watch(itemsProvider(widget.spaceId));
    if (itemsSnap.hasError) {
      // No design state for a failed list — plain answer (flagged in PR).
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.pageMargin),
          child: Text(
            'Could not load items: ${itemsSnap.error}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }
    if (!itemsSnap.hasValue) return const _ListSkeleton();

    if (items.isEmpty) {
      return _EmptyState(
        icon: Icons.inventory_2,
        title: l10n.invEmptyTitle,
        body: l10n.invEmptyBody,
        onAdd: () => context.push(AppRoutes.inventoryAdd),
      );
    }
    if (visible.isEmpty) {
      if (_query.trim().isNotEmpty) {
        return _EmptyState(
          icon: Icons.search_off,
          title: l10n.invNoSearchTitle,
          body: l10n.invNoSearchBody,
          onAdd: () => context.push(AppRoutes.inventoryAdd),
        );
      }
      var name = l10n.uncategorized;
      for (final c in categories) {
        if (c.id == _catId) name = c.name;
      }
      return _EmptyState(
        icon: Icons.category,
        title: l10n.invNoCatTitle(name),
        body: l10n.invNoCatBody(name),
        onAdd: () => context.push(AppRoutes.inventoryAdd),
      );
    }

    return Column(
      children: [
        DismissibleHint(flagKey: _kHintToggleFlag, message: l10n.hintInvToggle),
        Expanded(
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              AppTheme.pageMargin,
              AppTheme.gutterSm,
              AppTheme.pageMargin,
              // Dock clearance (design page `pb-24`): last card ends above
              // the floating pill, scaling with the system inset.
              NavDock.clearanceOf(context),
            ),
            children: [
              for (var i = 0; i < visible.length; i++) ...[
                if (i > 0) const SizedBox(height: AppTheme.gutterSm),
                _ItemCard(
                  item: visible[i],
                  categories: categories,
                  onOpen: () =>
                      context.push(AppRoutes.inventoryItem(visible[i].itemId)),
                  onToggleStatus: () => toggleItem(context, ref, visible[i]),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Headline + Categories / Add pills (design `header`).
class _Header extends StatelessWidget {
  const _Header({
    required this.l10n,
    required this.theme,
    required this.spaceName,
    required this.itemCount,
  });

  final AppLocalizations l10n;
  final ThemeData theme;
  final String spaceName;
  final int itemCount;

  @override
  Widget build(BuildContext context) {
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppTheme.pageMargin,
        AppTheme.gutterLg,
        AppTheme.pageMargin,
        0,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.invTitle,
                  style: theme.textTheme.headlineLarge?.copyWith(
                    fontFamily: AppTheme.displayOf(context),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.invSubtitle(spaceName, itemCount),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppTheme.gutterSm),
          _HeaderPill(
            label: l10n.invCategories,
            icon: Icons.category_outlined,
            primary: false,
            onTap: () => context.push(AppRoutes.inventoryCategories),
          ),
          const SizedBox(width: 6),
          _HeaderPill(
            label: l10n.invAdd,
            icon: Icons.add,
            primary: true,
            onTap: () => context.push(AppRoutes.inventoryAdd),
          ),
        ],
      ),
    );
  }
}

/// Design header pill: `min-h-40`, `label-sm`, white (Categories) or
/// solid primary (Add) with `shadow-sm`.
class _HeaderPill extends StatelessWidget {
  const _HeaderPill({
    required this.label,
    required this.icon,
    required this.primary,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool primary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final background = primary ? scheme.primary : scheme.surfaceContainerLowest;
    final foreground = primary ? scheme.onPrimary : scheme.onSurface;
    final radius = BorderRadius.circular(AppTheme.radiusFull);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: AppTheme.shadowSm,
      ),
      child: Material(
        color: background,
        shape: RoundedRectangleBorder(borderRadius: radius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Container(
            constraints: const BoxConstraints(minHeight: 40),
            padding: EdgeInsets.symmetric(
              horizontal: primary ? 14 : 12,
              vertical: 6,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: primary ? 18 : 16, color: foreground),
                const SizedBox(width: 4),
                Text(
                  label,
                  style: Theme.of(
                    context,
                  ).textTheme.labelSmall?.copyWith(color: foreground),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Pill search field + the Status sort toggle (design `search + sort`).
class _SearchRow extends StatelessWidget {
  const _SearchRow({
    required this.l10n,
    required this.controller,
    required this.sortByStatus,
    required this.onQueryChanged,
    required this.onToggleSort,
  });

  final AppLocalizations l10n;
  final TextEditingController controller;
  final bool sortByStatus;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onToggleSort;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final accent = sortByStatus ? scheme.primary : scheme.onSurface;
    final radius = BorderRadius.circular(AppTheme.radiusFull);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppTheme.pageMargin,
        AppTheme.gutterMd,
        AppTheme.pageMargin,
        0,
      ),
      child: Row(
        children: [
          Expanded(
            child: SearchField(
              hint: l10n.invSearchHint,
              semanticsLabel: l10n.invSearchHint,
              controller: controller,
              onChanged: onQueryChanged,
            ),
          ),
          const SizedBox(width: AppTheme.gutterSm),
          Semantics(
            button: true,
            selected: sortByStatus,
            label: l10n.invSortStatus,
            child: Material(
              color: scheme.surfaceContainerLowest,
              shape: RoundedRectangleBorder(borderRadius: radius),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onToggleSort,
                borderRadius: radius,
                child: Container(
                  constraints: const BoxConstraints(minHeight: 44),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.sort, size: 16, color: accent),
                      const SizedBox(width: 4),
                      Text(
                        l10n.invSortStatus,
                        style: Theme.of(
                          context,
                        ).textTheme.labelSmall?.copyWith(color: accent),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Horizontal category chips with counts — `All (N)` first (design
/// `chip-filter` row; selection uses the solid-primary tone).
class _CategoryChips extends StatelessWidget {
  const _CategoryChips({
    required this.l10n,
    required this.categories,
    required this.items,
    required this.selectedId,
    required this.onSelect,
  });

  final AppLocalizations l10n;
  final List<Category> categories;
  final List<InventoryItem> items;
  final String? selectedId;
  final ValueChanged<String?> onSelect;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppTheme.pageMargin,
        AppTheme.gutterMd,
        AppTheme.pageMargin,
        0,
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          spacing: 6,
          children: [
            PillChip(
              l10n.invAllChip(items.length),
              selected: selectedId == null,
              onTap: () => onSelect(null),
            ),
            for (final c in categories)
              PillChip(
                '${c.name} (${items.where((i) => i.categoryId == c.id).length})',
                selected: selectedId == c.id,
                onTap: () => onSelect(selectedId == c.id ? null : c.id),
              ),
          ],
        ),
      ),
    );
  }
}

/// Design pending-sync banner: secondary-container row, queued count left,
/// bold "Offline OK" right.
class _SyncBanner extends StatelessWidget {
  const _SyncBanner({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppTheme.gutterMd),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        // design `rounded-md` = 12 (no AppTheme token — literal).
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.sync, size: 16, color: scheme.onSecondaryContainer),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              l10n.invQueuedSync(count),
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSecondaryContainer,
              ),
            ),
          ),
          const SizedBox(width: AppTheme.gutterSm),
          Text(
            l10n.offlineOk,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSecondaryContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Design card: name + priority badge over the category/qty/shopping
/// subtitle, with the status pill control and chevron disc on the right.
class _ItemCard extends StatelessWidget {
  const _ItemCard({
    required this.item,
    required this.categories,
    required this.onOpen,
    required this.onToggleStatus,
  });

  final InventoryItem item;
  final List<Category> categories;
  final VoidCallback onOpen;
  final VoidCallback onToggleStatus;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final radius = BorderRadius.circular(12); // design `rounded-md`

    final parts = <String>[
      categoryLabel(categories, item.categoryId, or: l10n.uncategorized),
    ];
    if (item.remainingQuantity != null) {
      final qty = formatQuantity(item.remainingQuantity!);
      final unit = item.remainingUnit;
      parts.add(
        unit == null || unit.isEmpty
            ? l10n.invQtyPartBare(qty)
            : l10n.invQtyPart(qty, unit),
      );
    }
    parts.add(item.isNeeded ? l10n.onShoppingList : l10n.notOnShopping);

    final rtl = Directionality.of(context) == TextDirection.rtl;
    // DecoratedBox carries the shadow (Material's shape would clip it) and
    // Material paints the fill beneath it.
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
          onTap: onOpen,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.all(AppTheme.gutterMd),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              item.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                          const SizedBox(width: 6),
                          PriorityBadge(item.priority),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        parts.join(' · '),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppTheme.gutterSm),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    StatusPill(
                      status: item.stockStatus,
                      label: statusLabelOf(
                        l10n,
                        item.stockStatus,
                      ).toUpperCase(),
                      onTap: onToggleStatus,
                    ),
                    const SizedBox(width: 6),
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerLow,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        rtl ? Icons.chevron_left : Icons.chevron_right,
                        size: 18,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Design loading state: two skeleton cards (title bar + meta bar).
class _ListSkeleton extends StatelessWidget {
  const _ListSkeleton();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(12);
    return ListView(
      padding: EdgeInsets.fromLTRB(
        AppTheme.pageMargin,
        AppTheme.gutterSm,
        AppTheme.pageMargin,
        NavDock.clearanceOf(context),
      ),
      children: [
        for (final width in const [0.67, 0.5])
          Padding(
            padding: const EdgeInsets.only(bottom: AppTheme.gutterSm),
            child: Container(
              padding: const EdgeInsets.all(AppTheme.gutterMd),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLowest,
                borderRadius: radius,
                boxShadow: AppTheme.shadowSm,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 16,
                    width: double.infinity,
                    constraints: BoxConstraints(maxWidth: 400 * width),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  const SizedBox(height: AppTheme.gutterSm),
                  Container(
                    height: 12,
                    width: double.infinity,
                    constraints: BoxConstraints(maxWidth: 400 * width * 0.75),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Design empty state card (`rounded-lg`, icon disc, headline, body,
/// primary CTA) shared by the empty / no-search / no-category answers.
class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.body,
    required this.onAdd,
  });

  final IconData icon;
  final String title;
  final String body;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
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
            children: [
              IconCircle(
                icon,
                background: scheme.primaryContainer,
                foreground: scheme.onPrimaryContainer,
              ),
              const SizedBox(height: AppTheme.gutterLg),
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontFamily: AppTheme.displayOf(context),
                ),
              ),
              const SizedBox(height: AppTheme.gutterSm),
              Text(
                body,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppTheme.gutterLg),
              PillButton(l10n.addFirstItem, onPressed: onAdd),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoSpaces extends StatelessWidget {
  const _NoSpaces();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return EmptyLedger(
      art: const CornerArt(),
      title: l10n.noSpaceTitle,
      body: l10n.invNoSpaceBody,
      action: FilledButton(
        onPressed: () => context.push(AppRoutes.spaces),
        child: Text(l10n.openSpacesAction),
      ),
    );
  }
}

/// 1-tap status toggle (FR-INV-03); queues the mutation when offline.
/// The design's separate status control calls this — the row itself
/// opens Item Details instead.
Future<void> toggleItem(
  BuildContext context,
  WidgetRef ref,
  InventoryItem item,
) async {
  final l10n = AppLocalizations.of(context);
  try {
    await ref.read(inventoryRepositoryProvider).toggleStatus(item);
  } catch (e) {
    if (isNetworkError(e)) {
      await ref.read(offlineQueueProvider).enqueue({
        'op': kOpToggle,
        'item_id': item.itemId,
        'space_id': item.spaceId,
        'stock_status': item.nextStatus.stockStatus.value,
        'at': DateTime.now().toIso8601String(),
      });
      if (!context.mounted) return;
      AppToast.show(context, l10n.offlineQueuedSnackbar);
    } else {
      if (!context.mounted) return;
      AppToast.show(context, '$e', tone: ToastTone.error);
    }
  }
}
