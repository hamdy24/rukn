import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/offline/offline_queue.dart';
import '../../core/routing/app_nav.dart';
import '../../core/routing/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatter.dart';
import '../../core/widgets/input_field.dart';
import '../../core/widgets/ledger_art.dart';
import '../../core/widgets/mistara.dart';
import '../../core/widgets/nav_dock.dart';
import '../../core/widgets/toast.dart';
import '../../l10n/generated/app_localizations.dart';
import '../categories/categories_providers.dart';
import '../inventory/inventory_item.dart';
import '../inventory/inventory_providers.dart';
import '../spaces/spaces_providers.dart';
import 'shopping_providers.dart';

/// Dismissal flag for the checkout hint, persisted in prefs.
const _kHintCheckoutFlag = 'hint_shp_checkout';

/// Auto-filtered shopping list + checkout (FR-SHP-01…04).
class ShoppingScreen extends ConsumerStatefulWidget {
  const ShoppingScreen({super.key});

  @override
  ConsumerState<ShoppingScreen> createState() => _ShoppingScreenState();
}

class _ShoppingScreenState extends ConsumerState<ShoppingScreen> {
  /// true = group by category (aisle), false = sort by priority (FR-SHP-02).
  bool _groupByCategory = true;

  @override
  Widget build(BuildContext context) {
    final spacesAsync = ref.watch(spacesProvider);
    final storedSpaceId = ref.watch(lastActiveSpaceIdProvider).value ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping'),
        actions: [
          IconButton(
            tooltip: _groupByCategory
                ? 'Sort by priority'
                : 'Group by category',
            icon: Icon(_groupByCategory ? Icons.sort : Icons.category_outlined),
            onPressed: () =>
                setState(() => _groupByCategory = !_groupByCategory),
          ),
        ],
      ),
      body: spacesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Could not load: $e')),
        data: (spaces) {
          if (spaces.isEmpty) {
            return EmptyLedger(
              art: const CornerArt(),
              title: 'No space yet',
              body:
                  'Shopping lists live inside a space — create your '
                  'corner or join your partner\u2019s.',
              action: FilledButton(
                onPressed: () => AppNav.push(context, AppRoutes.spaces),
                child: const Text('Open spaces'),
              ),
            );
          }
          final spaceId = resolveActiveSpaceId(spaces, storedSpaceId);
          final space = spaces.firstWhere(
            (s) => s.id == spaceId,
            orElse: () => spaces.first,
          );
          return _ShoppingList(
            spaceId: spaceId,
            groupByCategory: _groupByCategory,
            currency: space.currency,
          );
        },
      ),
    );
  }
}

class _ShoppingList extends ConsumerWidget {
  const _ShoppingList({
    required this.spaceId,
    required this.groupByCategory,
    required this.currency,
  });

  final String spaceId;
  final bool groupByCategory;
  final String currency;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync = ref.watch(itemsProvider(spaceId));
    final categories = ref.watch(categoriesProvider(spaceId)).value ?? const [];

    return itemsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Could not load items: $e')),
      data: (allItems) {
        final needed = filterNeeded(allItems)..sort(compareByPriority);
        final total = estimatedBasketTotal(needed);

        if (needed.isEmpty) {
          return EmptyLedger(
            art: const BasketArt(),
            title: 'Nothing needed',
            body:
                'You are fully stocked. Anything that runs low in '
                'Inventory appears here by itself — no list to maintain.',
            action: FilledButton(
              onPressed: () => AppNav.go(context, AppRoutes.inventory),
              child: const Text('View inventory'),
            ),
          );
        }

        final groups = _group(needed);

        return Column(
          children: [
            DismissibleHint(
              flagKey: _kHintCheckoutFlag,
              message:
                  'Tap an item to record what you paid at the till — '
                  'one tap updates stock and writes it to the ledger.',
            ),
            SectionHeading(
              'Estimated total',
              trailing: Text(
                formatMoney(total, currency, Localizations.localeOf(context)),
                style: AppTheme.tabular(Theme.of(context).textTheme.titleLarge)
                    .copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
            Expanded(
              child: ListView(
                // Dock clearance (design page `pb-24`): last tile ends above
                // the floating pill, scaling with the system inset.
                padding: EdgeInsets.only(bottom: NavDock.clearanceOf(context)),
                children: [
                  for (final entry in groups) ...[
                    SectionHeading(
                      categoryLabel(categories, entry.key),
                      first: true,
                    ),
                    for (final item in entry.value) _ShoppingTile(item: item),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  /// Group label = category id (shown as generic bucket until M3's category
  /// lookup is surfaced); null group = uncategorized. Within groups priority
  /// order is preserved (URGENT first).
  List<MapEntry<String?, List<InventoryItem>>> _group(
    List<InventoryItem> needed,
  ) {
    if (!groupByCategory) {
      return [MapEntry(null, needed)];
    }
    final byCategory = <String?, List<InventoryItem>>{};
    for (final item in needed) {
      byCategory.putIfAbsent(item.categoryId, () => []).add(item);
    }
    return byCategory.entries.toList();
  }
}

class _ShoppingTile extends ConsumerWidget {
  const _ShoppingTile({required this.item});

  final InventoryItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final urgent = item.priority == Priority.urgent;
    return InkWell(
      // FR-SHP-04: checkout bottom sheet, then confirm.
      onTap: () => _openCheckout(context, ref),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: theme.colorScheme.outline)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.name, style: theme.textTheme.bodyLarge),
                  const SizedBox(height: 2),
                  Text(
                    '${switch (item.priority) {
                      Priority.urgent => l10n.priorityUrgent,
                      Priority.essential => l10n.priorityEssential,
                      Priority.optional => l10n.priorityOptional,
                    }}'
                    '${item.lastPurchasedPrice != null ? ' · ${l10n.shoppingLastPrice('${item.lastPurchasedPrice}')}' : ''}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (urgent)
              StatusStamp(
                'URGENT',
                color: theme.colorScheme.primary,
                filled: true,
              )
            else
              Icon(
                Icons.shopping_basket_outlined,
                size: 20,
                color: theme.colorScheme.onSurfaceVariant,
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _openCheckout(BuildContext context, WidgetRef ref) async {
    final priceController = TextEditingController(
      text: item.lastPurchasedPrice?.toString() ?? '',
    );
    final qtyController = TextEditingController(
      text: item.neededQuantity?.toString() ?? '',
    );

    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(item.name, style: Theme.of(sheetContext).textTheme.titleLarge),
            const SizedBox(height: 16),
            InputField(
              label: 'Price paid',
              controller: priceController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              mono: true,
            ),
            const SizedBox(height: 12),
            InputField(
              label: 'Quantity bought',
              controller: qtyController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              mono: true,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => Navigator.pop(sheetContext, true),
              child: const Text('Confirm purchase'),
            ),
          ],
        ),
      ),
    );

    if (confirmed != true || !context.mounted) return;
    final price = num.tryParse(priceController.text.trim());
    final qty = num.tryParse(qtyController.text.trim());
    if (price == null || qty == null) {
      AppToast.show(
        context,
        AppLocalizations.of(context).checkoutInvalidInput,
        tone: ToastTone.error,
      );
      return;
    }

    try {
      // FR-SHP-04: IN_STOCK + lastPurchased* update + immutable history row.
      await ref
          .read(historyRepositoryProvider)
          .checkout(
            item: item,
            pricePaid: price,
            quantityBought: qty,
            updatedHomeStock: qty,
          );
      if (!context.mounted) return;
      AppToast.show(
        context,
        AppLocalizations.of(context).itemPurchased(item.name),
        tone: ToastTone.success,
      );
    } catch (e) {
      if (isNetworkError(e)) {
        // Offline mode (NFR-01): queue for replay when connectivity returns.
        await ref
            .read(offlineQueueProvider)
            .enqueue(
              CheckoutQueuedOp(
                itemId: item.itemId,
                spaceId: item.spaceId,
                name: item.name,
                unit: item.lastPurchasedUnit,
                price: price,
                quantity: qty,
                enqueuedAt: DateTime.now(),
              ),
            );
        if (!context.mounted) return;
        AppToast.show(
          context,
          AppLocalizations.of(context).offlineSavedQueued(item.name),
          tone: ToastTone.info,
        );
      } else {
        if (!context.mounted) return;
        AppToast.show(context, '$e', tone: ToastTone.error);
      }
    }
  }
}
