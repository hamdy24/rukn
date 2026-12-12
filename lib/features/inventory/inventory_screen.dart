import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/offline/offline_queue.dart';
import '../../core/routing/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/ledger_art.dart';
import '../../core/widgets/mistara.dart';
import '../../core/widgets/nav_dock.dart';
import '../../core/widgets/toast.dart';
import '../../l10n/generated/app_localizations.dart';
import '../categories/manage_categories_dialog.dart';
import '../spaces/spaces_providers.dart';
import 'inventory_item.dart';
import 'inventory_providers.dart';

/// Inventory list for the active space (FR-INV-01…03) — ruled ledger rows
/// with status stamps, one hint at the point of use, illustrated empties.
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
      // The floating shell dock anchors this screen's FAB via contentBottom,
      // so reserve the dock slot height (0 while the keyboard is up) — the
      // FAB then rests 16px above the pill instead of behind it. extendBody
      // keeps the list scrolling under the dock.
      extendBody: true,
      bottomNavigationBar: SizedBox(
        height: MediaQuery.of(context).padding.bottom,
      ),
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
            : () => promptAddItem(context, ref, spaceId),
        child: const Icon(Icons.add),
      ),
    );
  }
}

/// Add-item dialog, shared by the FAB and the empty-state CTA.
Future<void> promptAddItem(
  BuildContext context,
  WidgetRef ref,
  String spaceId,
) async {
  if (spaceId.isEmpty) return;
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
  try {
    await ref
        .read(inventoryRepositoryProvider)
        .createItem(spaceId: spaceId, name: name.trim());
  } catch (e) {
    if (!context.mounted) return;
    AppToast.show(context, '$e', tone: ToastTone.error);
  }
}

class _NoSpaces extends StatelessWidget {
  const _NoSpaces();

  @override
  Widget build(BuildContext context) {
    return EmptyLedger(
      art: const CornerArt(),
      title: 'No space yet',
      body: 'Inventory lives inside a space. Create your home\u2019s corner '
          'or join your partner\u2019s first.',
      action: FilledButton(
        onPressed: () => context.push(AppRoutes.spaces),
        child: const Text('Open spaces'),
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
    final theme = Theme.of(context);

    return itemsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Could not load items: $e')),
      data: (items) {
        if (items.isEmpty) {
          return EmptyLedger(
            art: const ShelfArt(),
            title: 'The shelf is bare',
            body: 'Add what your home keeps — staples, cleaners, '
                'anything. Status and priority turn it into a shopping '
                'list by itself.',
            action: FilledButton.icon(
              onPressed: () => promptAddItem(context, ref, spaceId),
              icon: const Icon(Icons.add),
              label: const Text('Add your first item'),
            ),
          );
        }
        return Column(
          children: [
            DismissibleHint(
              flagKey: 'hint_inv_toggle',
              message: 'Tap a row to flip its status (IN \u2194 LOW \u2194 '
                  'OUT). Anything not IN lands on Shopping automatically.',
            ),
            SectionHeading('All items',
                trailing: Text(
                  '${items.length}',
                  style: theme.textTheme.labelLarge
                      ?.copyWith(color: theme.colorScheme.primary),
                )),
            Expanded(
              child: ListView.separated(
                // Dock clearance (design page `pb-24`): last row ends above
                // the floating pill, scaling with the system inset.
                padding:
                    EdgeInsets.only(bottom: NavDock.clearanceOf(context)),
                itemCount: items.length,
                separatorBuilder: (_, _) =>
                    Divider(indent: 20, endIndent: 20, height: 1),
                itemBuilder: (context, index) {
                  final item = items[index];
                  return _ItemRow(item: item, onTap: () => toggleItem(context, ref, item));
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({required this.item, required this.onTap});

  final InventoryItem item;
  final VoidCallback onTap;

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
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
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
                    '${item.remainingQuantity != null ? ' · ${item.remainingQuantity} ${item.remainingUnit ?? ''}' : ''}',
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

/// 1-tap status toggle (FR-INV-03); queues the mutation when offline.
Future<void> toggleItem(
  BuildContext context,
  WidgetRef ref,
  InventoryItem item,
) async {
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
      AppToast.show(
        context,
        AppLocalizations.of(context).offlineQueued,
        tone: ToastTone.info,
      );
    } else {
      if (!context.mounted) return;
      AppToast.show(context, '$e', tone: ToastTone.error);
    }
  }
}
