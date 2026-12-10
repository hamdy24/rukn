import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/offline/offline_queue.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/button.dart';
import '../../core/widgets/card.dart';
import '../../core/widgets/ledger_art.dart';
import '../../core/widgets/mistara.dart';
import '../../l10n/generated/app_localizations.dart';
import '../categories/categories_providers.dart';
import '../categories/category.dart';
import '../history/history_format.dart';
import '../spaces/space_model.dart';
import '../spaces/spaces_providers.dart';
import 'inventory_item.dart';
import 'inventory_providers.dart';
import 'item_widgets.dart';

/// B4 Item Details (J-6) — summary card with category chip, priority badge,
/// current-quantity stepper (± writes `remaining_quantity`), the three
/// status buttons (direct `stock_status` write; offline → queued `toggle`),
/// the derived shopping-list notice, last purchase → Price History, and an
/// in-page delete confirmation (never a dialog — design `del-item-dlg`).
///
/// The design's "Low-stock threshold" metadata cell is not rendered: no
/// `low_stock_threshold` column exists (migration 0003) and the plan has no
/// threshold row — deferred and flagged in the PR.
class ItemDetailsScreen extends ConsumerStatefulWidget {
  const ItemDetailsScreen({super.key, required this.itemId});

  final String itemId;

  @override
  ConsumerState<ItemDetailsScreen> createState() => _ItemDetailsScreenState();
}

class _ItemDetailsScreenState extends ConsumerState<ItemDetailsScreen> {
  bool _confirmingDelete = false;

  /// Design step: whole units at ≥1, tenths below (`0.2 → 0.3`).
  num _step(num v) => v >= 1 ? 1 : 0.1;

  Future<void> _bumpQty(InventoryItem item, {required bool up}) async {
    final current = item.remainingQuantity ?? 0;
    final next = up ? current + _step(current) : current - _step(current);
    final clamped = next < 0 ? 0 : next;
    // Kill float noise (0.2 + 0.1 → 0.30000000000000004) without
    // rounding away real precision the user entered.
    final cleaned = (clamped * 1e10).roundToDouble() / 1e10;
    if (cleaned == current) return;
    try {
      await ref.read(inventoryRepositoryProvider).updateItem(widget.itemId, {
        'remaining_quantity': cleaned,
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).saveChangesFailed)),
      );
    }
  }

  Future<void> _setStatus(InventoryItem item, StockStatus target) async {
    if (item.stockStatus == target) return;
    try {
      await ref.read(inventoryRepositoryProvider).updateItem(widget.itemId, {
        'stock_status': target.value,
      });
    } catch (e) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      if (isNetworkError(e)) {
        // Same op shape the 1-tap list toggle queues — replay applies
        // `stock_status` verbatim, so any target status rides along.
        await ref.read(offlineQueueProvider).enqueue({
          'op': 'toggle',
          'item_id': widget.itemId,
          'space_id': item.spaceId,
          'stock_status': target.value,
          'at': DateTime.now().toIso8601String(),
        });
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.offlineQueuedSnackbar)));
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.saveChangesFailed)));
      }
    }
  }

  Future<void> _delete(AppLocalizations l10n) async {
    try {
      await ref.read(inventoryRepositoryProvider).deleteItem(widget.itemId);
      if (!mounted) return;
      context.go('/inventory');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.saveChangesFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final spacesAsync = ref.watch(spacesProvider);
    final storedSpaceId = ref.watch(lastActiveSpaceIdProvider).value ?? '';

    return Scaffold(
      body: spacesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Could not load: $e')),
        data: (spaces) {
          if (spaces.isEmpty) return noSpaceLedger(context, l10n);
          final spaceId = resolveActiveSpaceId(spaces, storedSpaceId);
          Space? space;
          for (final s in spaces) {
            if (s.id == spaceId) {
              space = s;
              break;
            }
          }
          final itemsAsync = ref.watch(itemsProvider(spaceId));
          final categories =
              ref.watch(categoriesProvider(spaceId)).value ??
              const <Category>[];

          return SafeArea(
            child: itemsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppTheme.pageMargin),
                  child: Text('Could not load item: $e'),
                ),
              ),
              data: (items) {
                InventoryItem? item;
                for (final i in items) {
                  if (i.itemId == widget.itemId) {
                    item = i;
                    break;
                  }
                }
                final resolved = item;
                if (resolved == null) {
                  // Loaded but gone (deleted elsewhere / wrong space).
                  return EmptyLedger(
                    art: const CornerArt(),
                    title: l10n.itemNotFoundTitle,
                    body: l10n.itemNotFoundBody,
                    action: PillButton(
                      l10n.goBackInventory,
                      variant: PillButtonVariant.tertiary,
                      onPressed: () => context.go('/inventory'),
                    ),
                  );
                }
                return _body(l10n, theme, resolved, categories, space);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _body(
    AppLocalizations l10n,
    ThemeData theme,
    InventoryItem item,
    List<Category> categories,
    Space? space,
  ) {
    final scheme = theme.colorScheme;
    return Column(
      children: [
        _header(l10n, theme, item),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppTheme.pageMargin),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppTheme.gutterMd,
              children: [
                _summaryCard(l10n, theme, item, categories, space),
                // Delete + in-page confirmation (design `del-item-dlg`).
                SizedBox(
                  height: 44,
                  child: PillButton(
                    l10n.deleteItemAction,
                    variant: PillButtonVariant.destructive,
                    icon: Icons.delete,
                    onPressed: () => setState(() => _confirmingDelete = true),
                  ),
                ),
                if (_confirmingDelete)
                  Container(
                    padding: const EdgeInsets.all(AppTheme.gutterLg),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                      border: Border.all(color: scheme.error, width: 2),
                      boxShadow: AppTheme.shadowMd,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppTheme.gutterMd,
                      children: [
                        Text(
                          l10n.deleteConfirmTitle(item.name),
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: scheme.error,
                          ),
                        ),
                        Text(
                          l10n.deleteItemBody(space?.name ?? l10n.appTitle),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            PillButton(
                              l10n.cancel,
                              variant: PillButtonVariant.tertiary,
                              onPressed: () =>
                                  setState(() => _confirmingDelete = false),
                            ),
                            const SizedBox(width: AppTheme.gutterSm),
                            PillButton(
                              l10n.deleteAction,
                              variant: PillButtonVariant.destructive,
                              onPressed: () => _delete(l10n),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Design header: back circle + left-aligned `title-md` + Edit pill right.
  Widget _header(AppLocalizations l10n, ThemeData theme, InventoryItem item) {
    final scheme = theme.colorScheme;
    final radius = BorderRadius.circular(AppTheme.radiusFull);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppTheme.pageMargin,
        AppTheme.gutterLg,
        AppTheme.pageMargin,
        0,
      ),
      child: Row(
        children: [
          PillIconButton(
            icon: Icons.arrow_back,
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: () =>
                context.canPop() ? context.pop() : context.go('/inventory'),
          ),
          const SizedBox(width: AppTheme.gutterSm),
          Expanded(
            child: Text(
              l10n.itemDetailsTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                fontFamily: AppTheme.displayOf(context),
              ),
            ),
          ),
          // Design Edit pill: white + primary label + `shadow-sm`.
          Material(
            color: scheme.surfaceContainerLowest,
            shape: RoundedRectangleBorder(borderRadius: radius),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => context.push('/inventory/item/${item.itemId}/edit'),
              borderRadius: radius,
              child: Container(
                constraints: const BoxConstraints(minHeight: 40),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.gutterLg,
                  vertical: 6,
                ),
                decoration: BoxDecoration(boxShadow: AppTheme.shadowSm),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.edit, size: 16, color: scheme.primary),
                    const SizedBox(width: 4),
                    Text(
                      l10n.editAction,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryCard(
    AppLocalizations l10n,
    ThemeData theme,
    InventoryItem item,
    List<Category> categories,
    Space? space,
  ) {
    final scheme = theme.colorScheme;
    final catName = categoryLabel(
      categories,
      item.categoryId,
      or: l10n.uncategorized,
    );
    final qtyValue = historyQty(item.remainingQuantity ?? 0);
    final qtyText = item.remainingUnit == null || item.remainingUnit!.isEmpty
        ? qtyValue
        : '$qtyValue ${item.remainingUnit}';

    return LedgerCard(
      spacing: AppTheme.gutterMd,
      children: [
        // Category chip + headline + priority badge.
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                    ),
                    child: Text(
                      catName,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.name,
                    style: theme.textTheme.headlineLarge?.copyWith(
                      fontFamily: AppTheme.displayOf(context),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppTheme.gutterSm),
            PriorityBadge(item.priority),
          ],
        ),
        // Quantity stepper + status buttons (design `surface-container-low`
        // block with a hairline split).
        Container(
          padding: const EdgeInsets.all(AppTheme.gutterMd),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            // design `rounded-md` = 12 (no AppTheme token — literal).
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.currentQtyLabel,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          qtyText,
                          style: AppTheme.monoMdOf(context)?.copyWith(
                            fontSize: 24,
                            fontWeight: FontWeight.w600,
                            color: scheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _QtyButton(
                    icon: Icons.remove,
                    label: l10n.decreaseQty,
                    primary: false,
                    onTap: () => _bumpQty(item, up: false),
                  ),
                  const SizedBox(width: AppTheme.gutterSm),
                  _QtyButton(
                    icon: Icons.add,
                    label: l10n.increaseQty,
                    primary: true,
                    onTap: () => _bumpQty(item, up: true),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.gutterMd),
              Container(height: 1, color: scheme.outlineVariant),
              const SizedBox(height: AppTheme.gutterMd),
              Row(
                children: [
                  for (final s in StockStatus.values) ...[
                    if (s != StockStatus.values.first) const SizedBox(width: 6),
                    Expanded(
                      child: _StatusButton(
                        status: s,
                        label: statusLabelOf(l10n, s),
                        selected: item.stockStatus == s,
                        onTap: () => _setStatus(item, s),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        // Derived shopping relationship (static per design copy).
        Container(
          padding: const EdgeInsets.all(AppTheme.gutterMd),
          decoration: BoxDecoration(
            color: scheme.secondaryContainer.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.shopping_bag,
                size: 18,
                color: scheme.onSecondaryContainer,
              ),
              const SizedBox(width: AppTheme.gutterSm),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSecondaryContainer,
                    ),
                    children: [
                      TextSpan(text: l10n.shoppingNoticeA),
                      TextSpan(
                        text: l10n.statusLowStock.toUpperCase(),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      TextSpan(text: l10n.shoppingNoticeB),
                      TextSpan(
                        text: l10n.statusOutOfStock.toUpperCase(),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const TextSpan(text: '.'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        // Metadata: last purchase → per-item Price History (B6). The
        // design's threshold cell has no column behind it — omitted + flagged.
        Container(
          padding: const EdgeInsets.only(top: AppTheme.gutterMd),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: scheme.outlineVariant)),
          ),
          child: _lastPurchase(l10n, theme, item, space),
        ),
      ],
    );
  }

  Widget _lastPurchase(
    AppLocalizations l10n,
    ThemeData theme,
    InventoryItem item,
    Space? space,
  ) {
    final scheme = theme.colorScheme;
    final date = item.lastPurchasedDate;
    final price = item.lastPurchasedPrice;
    if (date == null || price == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.lastPurchaseLabel,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '—',
            style: AppTheme.monoMdOf(
              context,
            )?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      );
    }
    final locale = Localizations.localeOf(context).toString();
    final value =
        '${moneyDigits(price)} ${space?.currency ?? ''} · '
        '${DateFormat.MMMd(locale).format(date.toLocal())}';
    return InkWell(
      onTap: () => context.push('/history/price/${item.itemId}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.lastPurchaseLabel,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value.trim(),
            style: AppTheme.monoMdOf(context)?.copyWith(
              color: scheme.primary,
              decoration: TextDecoration.underline,
              decorationColor: scheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}

/// 40×40 stepper disc (design `w-10 h-10 rounded-full`): quiet surface for
/// decrease, solid primary for increase; [label] is the accessible name.
class _QtyButton extends StatelessWidget {
  const _QtyButton({
    required this.icon,
    required this.label,
    required this.primary,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool primary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(AppTheme.radiusFull);
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        label: label,
        child: Material(
          color: primary ? scheme.primary : scheme.surfaceContainerLowest,
          shape: RoundedRectangleBorder(borderRadius: radius),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: Container(
              width: 40,
              height: 40,
              decoration: primary
                  ? null
                  : BoxDecoration(boxShadow: AppTheme.shadowSm),
              child: Icon(
                icon,
                size: 18,
                color: primary ? scheme.onPrimary : scheme.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One of the three design status buttons: tonal fill when it is the
/// item's current status, quiet surface otherwise.
class _StatusButton extends StatelessWidget {
  const _StatusButton({
    required this.status,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final StockStatus status;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final (Color background, Color foreground) = selected
        ? statusToneOf(scheme, status)
        : (scheme.surfaceContainerLowest, scheme.onSurface);
    final radius = BorderRadius.circular(AppTheme.radiusFull);
    return Material(
      color: background,
      shape: RoundedRectangleBorder(borderRadius: radius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          constraints: const BoxConstraints(minHeight: 36),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(color: foreground),
          ),
        ),
      ),
    );
  }
}
