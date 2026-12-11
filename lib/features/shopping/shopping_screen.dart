import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/offline/offline_queue.dart';
import '../../core/routing/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/currency.dart';
import '../../core/widgets/button.dart';
import '../../core/widgets/chip.dart';
import '../../core/widgets/input_field.dart';
import '../../core/widgets/nav_dock.dart';
import '../../core/widgets/toast.dart';
import '../../l10n/generated/app_localizations.dart';
import '../categories/categories_providers.dart';
import '../categories/category.dart';
import '../history/history_format.dart';
import '../inventory/inventory_item.dart';
import '../inventory/inventory_providers.dart';
import '../inventory/item_widgets.dart';
import '../spaces/spaces_providers.dart';
import 'shopping_providers.dart';

/// B5 list filters (design preview strip: All / Urgent / Out / Low).
enum _ShopFilter { all, urgent, out, low }

/// One-shot count of replay-pending offline writes for the design's
/// "N purchases queued for sync" banner (same contract as Home / Inventory:
/// the queue exposes no stream — read when the body mounts, invalidate after
/// a checkout queues).
final _queuedOpsProvider = FutureProvider.autoDispose<int>(
  (ref) => ref.watch(offlineQueueProvider).pendingCount(),
);

/// B5 Shopping List (FR-SHP-01…04) to the design: AppBar-less headline
/// header (with the K-7 arrangement toggle kept as an icon button), the
/// emerald "Derived from Low & Out of Stock" summary card, the pending-sync
/// banner, filter chips, and grouped design cards whose status pill +
/// Checkout link open the redesign's bottom sheet. Empty / loading states
/// come from the design's preview strip.
///
/// Two design affordances are deliberately not wired: the EGP/SAR/USD
/// currency switcher (currency is a per-Space setting, changed only in Edit
/// Space with confirmation) and the sheet's "Still Low Stock" outcome
/// (`checkout_item` in migration 0007 hard-sets `IN_STOCK`, and there is no
/// low-stock threshold column). Both are flagged in the PR.
class ShoppingScreen extends ConsumerStatefulWidget {
  const ShoppingScreen({super.key});

  @override
  ConsumerState<ShoppingScreen> createState() => _ShoppingScreenState();
}

class _ShoppingScreenState extends ConsumerState<ShoppingScreen> {
  /// true = group by category (aisle), false = flat priority order (FR-SHP-02).
  /// K-7: the B5 design has no arrangement control, but FRD mandates it —
  /// kept as the header's icon button.
  bool _groupByCategory = true;
  _ShopFilter _filter = _ShopFilter.all;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacesAsync = ref.watch(spacesProvider);
    final storedSpaceId = ref.watch(lastActiveSpaceIdProvider).value ?? '';

    return Scaffold(
      // AppBar-less since the B5 restyle: the status bar must not eat the
      // headline (the pre-refactor screen had an AppBar doing that job).
      body: spacesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(l10n.loadFailed(e))),
        data: (spaces) {
          if (spaces.isEmpty) return noSpaceLedger(context, l10n);
          final spaceId = resolveActiveSpaceId(spaces, storedSpaceId);
          final space = spaces.firstWhere(
            (s) => s.id == spaceId,
            orElse: () => spaces.first,
          );
          return SafeArea(
            child: _ShoppingBody(
              spaceId: spaceId,
              spaceName: space.name,
              currency: space.currency,
              filter: _filter,
              groupByCategory: _groupByCategory,
              onFilter: (f) => setState(() => _filter = f),
              onToggleArrangement: () =>
                  setState(() => _groupByCategory = !_groupByCategory),
            ),
          );
        },
      ),
    );
  }
}

class _ShoppingBody extends ConsumerWidget {
  const _ShoppingBody({
    required this.spaceId,
    required this.spaceName,
    required this.currency,
    required this.filter,
    required this.groupByCategory,
    required this.onFilter,
    required this.onToggleArrangement,
  });

  final String spaceId;
  final String spaceName;
  final String currency;
  final _ShopFilter filter;
  final bool groupByCategory;
  final ValueChanged<_ShopFilter> onFilter;
  final VoidCallback onToggleArrangement;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final itemsAsync = ref.watch(itemsProvider(spaceId));
    final categories =
        ref.watch(categoriesProvider(spaceId)).value ?? const <Category>[];
    final queued = ref.watch(_queuedOpsProvider).value ?? 0;

    final allItems = itemsAsync.value ?? const <InventoryItem>[];
    final needed = filterNeeded(allItems)..sort(compareByPriority);
    final total = estimatedBasketTotal(needed);

    int countOf(_ShopFilter f) => switch (f) {
      _ShopFilter.all => needed.length,
      _ShopFilter.urgent =>
        needed.where((i) => i.priority == Priority.urgent).length,
      _ShopFilter.out =>
        needed.where((i) => i.stockStatus == StockStatus.outOfStock).length,
      _ShopFilter.low =>
        needed.where((i) => i.stockStatus == StockStatus.lowStock).length,
    };
    final visible = needed.where((item) {
      return switch (filter) {
        _ShopFilter.all => true,
        _ShopFilter.urgent => item.priority == Priority.urgent,
        _ShopFilter.out => item.stockStatus == StockStatus.outOfStock,
        _ShopFilter.low => item.stockStatus == StockStatus.lowStock,
      };
    }).toList();

    return Column(
      children: [
        _Header(
          l10n: l10n,
          theme: theme,
          spaceName: spaceName,
          currency: currency,
          groupByCategory: groupByCategory,
          onToggleArrangement: onToggleArrangement,
        ),
        const SizedBox(height: AppTheme.gutterMd),
        _SummaryCard(
          l10n: l10n,
          theme: theme,
          total: total,
          currency: currency,
          count: needed.length,
          urgent: countOf(_ShopFilter.urgent),
        ),
        if (queued > 0) ...[
          const SizedBox(height: AppTheme.gutterMd),
          _SyncBanner(count: queued),
        ],
        const SizedBox(height: AppTheme.gutterMd),
        _FilterRow(
          l10n: l10n,
          filter: filter,
          counts: {for (final f in _ShopFilter.values) f: countOf(f)},
          onFilter: onFilter,
        ),
        Expanded(
          child: _buildBody(
            context,
            l10n,
            theme,
            itemsAsync,
            visible,
            categories,
            currency,
          ),
        ),
      ],
    );
  }

  Widget _buildBody(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
    AsyncValue<List<InventoryItem>> itemsAsync,
    List<InventoryItem> visible,
    List<Category> categories,
    String currency,
  ) {
    if (itemsAsync.hasError) {
      // No design counterpart for a failed derived list — plain answer
      // (flagged in the PR, like the B4 inventory list).
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.pageMargin),
          child: Text(
            'Could not load items: ${itemsAsync.error}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }
    if (!itemsAsync.hasValue) return const _ListSkeleton();

    if (_allEmpty(itemsAsync.value ?? const [])) {
      return _EmptyState(l10n: l10n, theme: theme);
    }
    if (visible.isEmpty) {
      // No design state for a zero-match filter — plain text (flagged).
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.pageMargin),
          child: Text(
            l10n.noResultsBody,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    final groups = <String?, List<InventoryItem>>{};
    if (groupByCategory) {
      for (final item in visible) {
        groups.putIfAbsent(item.categoryId, () => []).add(item);
      }
    } else {
      groups[null] = visible;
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
          _GroupHeading(
            l10n: l10n,
            theme: theme,
            title: categoryLabel(categories, entry.key, or: l10n.uncategorized),
            count: entry.value.length,
          ),
          const SizedBox(height: AppTheme.gutterSm),
          for (final item in entry.value) ...[
            _ShoppingTile(
              item: item,
              categories: categories,
              currency: currency,
            ),
            const SizedBox(height: AppTheme.gutterSm),
          ],
          const SizedBox(height: AppTheme.gutterSm),
        ],
      ],
    );
  }

  bool _allEmpty(List<InventoryItem> items) => filterNeeded(items).isEmpty;
}

/// B5 header: title + auto-derived subtitle on the left, K-7 arrangement
/// icon button and a static active-currency pill on the right.
class _Header extends StatelessWidget {
  const _Header({
    required this.l10n,
    required this.theme,
    required this.spaceName,
    required this.currency,
    required this.groupByCategory,
    required this.onToggleArrangement,
  });

  final AppLocalizations l10n;
  final ThemeData theme;
  final String spaceName;
  final String currency;
  final bool groupByCategory;
  final VoidCallback onToggleArrangement;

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
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.shopTitle,
                  style: theme.textTheme.headlineLarge?.copyWith(
                    fontFamily: AppTheme.displayOf(context),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.shopSubtitle(spaceName),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppTheme.gutterSm),
          PillIconButton(
            icon: groupByCategory ? Icons.sort : Icons.category_outlined,
            tooltip: groupByCategory
                ? l10n.arrangeByPriority
                : l10n.arrangeByCategory,
            onPressed: onToggleArrangement,
          ),
          const SizedBox(width: 6),
          // Design's currency switcher is a preview artifact — currency is
          // a per-Space setting (Edit Space, with confirmation). Show the
          // active code, don't offer a misleading inline switch.
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: scheme.primary,
              borderRadius: BorderRadius.circular(AppTheme.radiusFull),
            ),
            child: Text(
              currency,
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Emerald "Derived from Low & Out of Stock" card with the tabular total and
/// a quiet `Derived` badge (design `card-action`).
class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.l10n,
    required this.theme,
    required this.total,
    required this.currency,
    required this.count,
    required this.urgent,
  });

  final AppLocalizations l10n;
  final ThemeData theme;
  final num total;
  final String currency;
  final int count;
  final int urgent;

  @override
  Widget build(BuildContext context) {
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.pageMargin),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppTheme.gutterLg),
        decoration: BoxDecoration(
          color: scheme.primary,
          // design `rounded-lg` = 24 = AppTheme.radiusMd.
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          boxShadow: AppTheme.shadowSm,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.derivedFromLowOut,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.primaryContainer,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formatMoney(
                      total,
                      currency,
                      Localizations.localeOf(context),
                    ),
                    style: AppTheme.tabular(
                      theme.textTheme.displayMedium?.copyWith(
                        color: scheme.onPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${l10n.catItemsCount(count)} · '
                    '${l10n.shopUrgentCount(urgent)} · ${l10n.tapAnyItem}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.primaryContainer,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppTheme.gutterSm),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(AppTheme.radiusFull),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.auto_awesome,
                    size: 14,
                    color: scheme.onPrimaryContainer,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    l10n.derivedBadge,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Design pending-sync banner: secondary-container row, queued count left,
/// bold "Offline OK" right (no connectivity signal — D-008).
class _SyncBanner extends StatelessWidget {
  const _SyncBanner({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.pageMargin),
      child: Container(
        padding: const EdgeInsets.all(AppTheme.gutterMd),
        decoration: BoxDecoration(
          color: scheme.secondaryContainer,
          borderRadius: BorderRadius.circular(12), // design `rounded-md`
        ),
        child: Row(
          children: [
            Icon(Icons.sync, size: 16, color: scheme.onSecondaryContainer),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                l10n.shopQueuedSync(count),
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
      ),
    );
  }
}

class _FilterRow extends StatelessWidget {
  const _FilterRow({
    required this.l10n,
    required this.filter,
    required this.counts,
    required this.onFilter,
  });

  final AppLocalizations l10n;
  final _ShopFilter filter;
  final Map<_ShopFilter, int> counts;
  final ValueChanged<_ShopFilter> onFilter;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppTheme.pageMargin),
        children: [
          for (final f in _ShopFilter.values) ...[
            PillChip(
              switch (f) {
                _ShopFilter.all => l10n.shopAllChip(counts[f] ?? 0),
                _ShopFilter.urgent => l10n.shopUrgentChip(counts[f] ?? 0),
                _ShopFilter.out => l10n.shopOutChip(counts[f] ?? 0),
                _ShopFilter.low => l10n.shopLowChip(counts[f] ?? 0),
              },
              selected: filter == f,
              onTap: () => onFilter(f),
            ),
            const SizedBox(width: 6),
          ],
        ],
      ),
    );
  }
}

class _GroupHeading extends StatelessWidget {
  const _GroupHeading({
    required this.l10n,
    required this.theme,
    required this.title,
    required this.count,
  });

  final AppLocalizations l10n;
  final ThemeData theme;
  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontFamily: AppTheme.displayOf(context),
            ),
          ),
        ),
        const SizedBox(width: AppTheme.gutterSm),
        Text(
          l10n.catItemsCount(count),
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _ShoppingTile extends ConsumerWidget {
  const _ShoppingTile({
    required this.item,
    required this.categories,
    required this.currency,
  });

  final InventoryItem item;
  final List<Category> categories;
  final String currency;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final radius = BorderRadius.circular(12); // design `rounded-md`

    final qty = historyQty(item.remainingQuantity ?? 0);
    final remaining = item.remainingUnit == null || item.remainingUnit!.isEmpty
        ? qty
        : '$qty ${item.remainingUnit}';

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
          onTap: () => _openCheckout(context, ref),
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
                        l10n.shopCardMeta(
                          remaining,
                          statusLabelOf(l10n, item.stockStatus),
                        ),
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
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    StatusPill(
                      status: item.stockStatus,
                      label: statusLabelOf(
                        l10n,
                        item.stockStatus,
                      ).toUpperCase(),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l10n.checkoutPill,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Icon(
                          Icons.chevron_right,
                          size: 14,
                          color: scheme.primary,
                        ),
                      ],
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

  Future<void> _openCheckout(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final outcome = await showModalBottomSheet<_CheckoutOutcome>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => _CheckoutSheet(
        item: item,
        currency: currency,
        categoryName: categoryLabel(
          categories,
          item.categoryId,
          or: l10n.uncategorized,
        ),
      ),
    );
    if (outcome == _CheckoutOutcome.saved && context.mounted) {
      AppToast.show(
        context,
        l10n.purchasedSnackbar(item.name),
        tone: ToastTone.success,
      );
    }
    // Queued checkouts surface through the list's pending-sync banner
    // (no duplicate SnackBar) — B5's "Banner + pending" gap fix.
  }
}

/// Result of the redesign's checkout sheet.
enum _CheckoutOutcome { cancelled, saved, queued }

/// B5 bottom sheet (design `CheckoutBottomSheet`): item header, inline price
/// / qty validation, the live "resulting status" preview and Cancel /
/// Confirm actions. Network failures queue the existing `checkout` op and
/// close so the list banner shows the pending count; other failures keep
/// the sheet open with the design's error banner.
class _CheckoutSheet extends ConsumerStatefulWidget {
  const _CheckoutSheet({
    required this.item,
    required this.currency,
    required this.categoryName,
  });

  final InventoryItem item;
  final String currency;
  final String categoryName;

  @override
  ConsumerState<_CheckoutSheet> createState() => _CheckoutSheetState();
}

class _CheckoutSheetState extends ConsumerState<_CheckoutSheet> {
  late final TextEditingController _price;
  late final TextEditingController _bought;
  late final TextEditingController _updated;

  String? _priceError;
  String? _boughtError;
  SaveBannerTone? _banner;
  String? _bannerMessage;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _price = TextEditingController(
      text: widget.item.lastPurchasedPrice?.toString() ?? '',
    );
    final needed = widget.item.neededQuantity;
    _bought = TextEditingController(text: needed?.toString() ?? '');
    _updated = TextEditingController(text: needed?.toString() ?? '');
  }

  @override
  void dispose() {
    _price.dispose();
    _bought.dispose();
    _updated.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    final l10n = AppLocalizations.of(context);
    final price = num.tryParse(_price.text.trim());
    final bought = num.tryParse(_bought.text.trim());
    final updated = num.tryParse(_updated.text.trim());

    setState(() {
      _banner = null;
      _bannerMessage = null;
      _priceError = price == null || price <= 0 ? l10n.priceInvalid : null;
      _boughtError = bought == null || bought <= 0 ? l10n.qtyInvalid : null;
    });
    if (_priceError != null || _boughtError != null) return;

    setState(() => _busy = true);
    try {
      await ref
          .read(historyRepositoryProvider)
          .checkout(
            item: widget.item,
            pricePaid: price!,
            quantityBought: bought!,
            updatedHomeStock: updated ?? bought,
          );
      if (!mounted) return;
      Navigator.pop(context, _CheckoutOutcome.saved);
    } catch (e) {
      if (!mounted) return;
      if (isNetworkError(e)) {
        await ref.read(offlineQueueProvider).enqueue({
          'op': kOpCheckout,
          'item_id': widget.item.itemId,
          'space_id': widget.item.spaceId,
          'name': widget.item.name,
          'unit': widget.item.lastPurchasedUnit,
          'price': price,
          'quantity': bought,
          'at': DateTime.now().toIso8601String(),
        });
        if (!mounted) return;
        // Invalidate the list's one-shot count so the pending-sync banner
        // appears as soon as the sheet is popped.
        ref.invalidate(_queuedOpsProvider);
        Navigator.pop(context, _CheckoutOutcome.queued);
      } else {
        setState(() {
          _busy = false;
          _banner = SaveBannerTone.error;
          _bannerMessage = l10n.checkoutFailBanner;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final unit =
        widget.item.remainingUnit ??
        widget.item.lastPurchasedUnit ??
        l10n.unitLabel;
    final current = historyQty(widget.item.remainingQuantity ?? 0);

    return Padding(
      padding: EdgeInsets.only(
        left: AppTheme.pageMargin,
        right: AppTheme.pageMargin,
        top: AppTheme.gutterMd,
        // The floating NavDock sits at the same bottom-16 slot in the
        // underlying shell; lift the sheet's actions above its pill (the
        // design page's `pb-24` clearance) so Confirm stays tappable.
        bottom:
            MediaQuery.viewInsetsOf(context).bottom +
            NavDock.clearanceOf(context),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppTheme.gutterMd,
        children: [
          // Drag handle (design `w-10 h-1 rounded-full`).
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: scheme.outlineVariant,
                borderRadius: BorderRadius.circular(AppTheme.radiusFull),
              ),
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.checkoutItemLabel.toUpperCase(),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.primary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.item.name,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontFamily: AppTheme.displayOf(context),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.checkoutMeta(widget.categoryName, current),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppTheme.gutterSm),
              StatusPill(
                status: widget.item.stockStatus,
                label: statusLabelOf(
                  l10n,
                  widget.item.stockStatus,
                ).toUpperCase(),
              ),
            ],
          ),
          if (_banner != null)
            SaveBanner(tone: _banner!, message: _bannerMessage!),
          InputField(
            label: l10n.actualPurchasePrice,
            controller: _price,
            errorText: _priceError,
            mono: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.next,
            suffixIcon: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                ),
                child: Text(
                  widget.currency,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontFamily: AppTheme.mono,
                  ),
                ),
              ),
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: InputField(
                  label: l10n.qtyBoughtWithUnit(unit),
                  controller: _bought,
                  errorText: _boughtError,
                  mono: true,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  textInputAction: TextInputAction.next,
                ),
              ),
              const SizedBox(width: AppTheme.gutterSm),
              Expanded(
                child: InputField(
                  label: l10n.updatedQtyWithUnit(unit),
                  controller: _updated,
                  mono: true,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  textInputAction: TextInputAction.done,
                ),
              ),
            ],
          ),
          // Result preview: checkout_item (0007) always sets IN_STOCK, so
          // the item always leaves the list — the design's threshold-based
          // "Still Low Stock" outcome is unreachable (flagged in the PR).
          Container(
            padding: const EdgeInsets.all(AppTheme.gutterMd),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.resultingStatus,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.leavesShoppingList,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppTheme.gutterSm),
                StatusPill(
                  status: StockStatus.inStock,
                  label: l10n.badgeInStock,
                ),
              ],
            ),
          ),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: PillButton(
                    l10n.cancel,
                    variant: PillButtonVariant.tertiary,
                    onPressed: _busy
                        ? null
                        : () => Navigator.pop(
                            context,
                            _CheckoutOutcome.cancelled,
                          ),
                  ),
                ),
              ),
              const SizedBox(width: AppTheme.gutterSm),
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: PillButton(
                    l10n.confirmPurchase,
                    busy: _busy,
                    onPressed: _confirm,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Design loading state: three `h-20` skeleton cards (radius 12).
class _ListSkeleton extends StatelessWidget {
  const _ListSkeleton();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.pageMargin),
      child: Column(
        children: [
          for (var i = 0; i < 3; i++) ...[
            Container(
              height: 80,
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

/// Design empty state: primary-container disc + headline + body + the
/// primary "Review Inventory" pill (all inside a `rounded-lg` card).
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
                  color: scheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check_circle,
                  size: 24,
                  color: scheme.onPrimaryContainer,
                ),
              ),
              Text(
                l10n.shopEmptyTitle,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontFamily: AppTheme.displayOf(context),
                ),
                textAlign: TextAlign.center,
              ),
              Text(
                l10n.shopEmptyBody,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppTheme.gutterXs),
              SizedBox(
                height: 44,
                child: PillButton(
                  l10n.reviewInventory,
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
