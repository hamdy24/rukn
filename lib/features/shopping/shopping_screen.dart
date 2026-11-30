import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/offline/offline_queue.dart';
import '../../core/utils/currency.dart';
import '../categories/categories_providers.dart';
import '../inventory/inventory_item.dart';
import '../inventory/inventory_providers.dart';
import '../spaces/spaces_providers.dart';
import 'shopping_providers.dart';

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
            tooltip: _groupByCategory ? 'Sort by priority' : 'Group by category',
            icon: Icon(
              _groupByCategory ? Icons.sort : Icons.category_outlined,
            ),
            onPressed: () =>
                setState(() => _groupByCategory = !_groupByCategory),
          ),
        ],
      ),
      body: spacesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Could not load: $e')),
        data: (spaces) {
          if (spaces.isEmpty) return const Center(child: Text('No spaces yet.'));
          final spaceId =
              resolveActiveSpaceId(spaces, storedSpaceId);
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
          return const Center(
            child: Text('Nothing needed — you are fully stocked.'),
          );
        }

        final groups = _group(needed);

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Text(
                    'Estimated total',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const Spacer(),
                  Text(
                    formatMoney(total, currency, Localizations.localeOf(context)),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                children: [
                  for (final entry in groups) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                      child: Text(
                        categoryLabel(categories, entry.key),
                        style: Theme.of(context)
                            .textTheme
                            .labelLarge
                            ?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                            ),
                      ),
                    ),
                    for (final item in entry.value)
                      _ShoppingTile(item: item),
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
    return ListTile(
      title: Text(item.name),
      subtitle: Text(
        '${item.priority.value}'
        '${item.lastPurchasedPrice != null ? ' · last ${item.lastPurchasedPrice}' : ''}',
      ),
      trailing: item.priority == Priority.urgent
          ? Icon(Icons.priority_high,
              color: Theme.of(context).colorScheme.error)
          : const Icon(Icons.check),
      // FR-SHP-04: checkout bottom sheet, then confirm.
      onTap: () => _openCheckout(context, ref),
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
            TextField(
              controller: priceController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Price paid'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: qtyController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Quantity bought'),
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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid price and quantity')),
      );
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    try {
      // FR-SHP-04: IN_STOCK + lastPurchased* update + immutable history row.
      await ref.read(historyRepositoryProvider).checkout(
            item: item,
            pricePaid: price,
            quantityBought: qty,
            updatedHomeStock: qty,
          );
      messenger.showSnackBar(
        SnackBar(content: Text('${item.name} purchased')),
      );
    } catch (e) {
      if (isNetworkError(e)) {
        // Offline mode (NFR-01): queue for replay when connectivity returns.
        await ref.read(offlineQueueProvider).enqueue({
          'op': 'checkout',
          'item_id': item.itemId,
          'space_id': item.spaceId,
          'name': item.name,
          'unit': item.lastPurchasedUnit,
          'price': price,
          'quantity': qty,
          'at': DateTime.now().toIso8601String(),
        });
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              'Offline — ${item.name} saved, will sync when back online',
            ),
          ),
        );
      } else {
        messenger.showSnackBar(SnackBar(content: Text('$e')));
      }
    }
  }
}
