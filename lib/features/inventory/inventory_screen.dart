import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/offline/offline_queue.dart';
import '../categories/manage_categories_dialog.dart';
import '../spaces/spaces_providers.dart';
import 'inventory_item.dart';
import 'inventory_providers.dart';

/// Inventory list for the active space (FR-INV-01…03).
class InventoryScreen extends ConsumerWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spacesAsync = ref.watch(spacesProvider);
    final storedSpaceId = ref.watch(lastActiveSpaceIdProvider).value ?? '';
    // Falls back to the first space when the stored id went stale
    // (space left/deleted) — also feeds the add-item FAB.
    final spaceId =
        resolveActiveSpaceId(spacesAsync.value ?? const [], storedSpaceId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory'),
        actions: [
          IconButton(
            tooltip: 'Categories',
            icon: const Icon(Icons.category_outlined),
            onPressed: spaceId.isEmpty
                ? null
                : () => showDialog<void>(
                      context: context,
                      builder: (_) =>
                          ManageCategoriesDialog(spaceId: spaceId),
                    ),
          ),
        ],
      ),
      body: spacesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Could not load: $e')),
        data: (spaces) {
          if (spaces.isEmpty) return const _NoSpaces();
          return _ItemList(spaceId: spaceId);
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: spaceId.isEmpty
            ? null
            : () => _promptAdd(context, ref, spaceId),
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _promptAdd(
    BuildContext context,
    WidgetRef ref,
    String spaceId,
  ) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add item'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Item name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    if (!context.mounted || name == null || name.trim().isEmpty) return;
    if (spaceId.isEmpty) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(inventoryRepositoryProvider)
          .createItem(spaceId: spaceId, name: name.trim());
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('$e')));
    }
  }
}

class _NoSpaces extends StatelessWidget {
  const _NoSpaces();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Text('Create or join a space first.', textAlign: TextAlign.center),
      ),
    );
  }
}

class _ItemList extends ConsumerWidget {
  const _ItemList({required this.spaceId});

  final String spaceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync = ref.watch(itemsProvider(spaceId));

    return itemsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Could not load items: $e')),
      data: (items) => items.isEmpty
          ? const Center(child: Text('No items yet — add one.'))
          : ListView.builder(
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return ListTile(
                  title: Text(item.name),
                  subtitle: Text(
                    '${item.priority.name.toUpperCase()}'
                    '${item.remainingQuantity != null ? ' · ${item.remainingQuantity} ${item.remainingUnit ?? ''}' : ''}',
                  ),
                  trailing: _StatusChip(item: item),
                  onTap: () => _toggle(context, ref, item),
                );
              },
            ),
    );
  }

  /// 1-tap status toggle (FR-INV-03); queues the mutation when offline.
  Future<void> _toggle(
    BuildContext context,
    WidgetRef ref,
    InventoryItem item,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(inventoryRepositoryProvider).toggleStatus(item);
    } catch (e) {
      if (isNetworkError(e)) {
        await ref.read(offlineQueueProvider).enqueue({
          'op': 'toggle',
          'item_id': item.itemId,
          'space_id': item.spaceId,
          'stock_status': item.nextStatus.stockStatus.value,
          'at': DateTime.now().toIso8601String(),
        });
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Offline — will sync when back online'),
          ),
        );
      } else {
        messenger.showSnackBar(SnackBar(content: Text('$e')));
      }
    }
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.item});

  final InventoryItem item;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (item.stockStatus) {
      StockStatus.inStock => (
          'IN STOCK',
          Theme.of(context).colorScheme.primary,
        ),
      StockStatus.lowStock => (
          'LOW',
          Theme.of(context).colorScheme.tertiary,
        ),
      StockStatus.outOfStock => (
          'OUT',
          Theme.of(context).colorScheme.error,
        ),
    };
    return Chip(
      label: Text(label),
      side: BorderSide(color: color),
      labelStyle: TextStyle(color: color, fontSize: 12),
    );
  }
}
