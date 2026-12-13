import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/offline/offline_queue.dart';
import '../../core/routing/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/button.dart';
import '../../core/widgets/card.dart';
import '../../core/widgets/chip.dart';
import '../../core/widgets/input_field.dart';
import '../../core/widgets/mistara.dart';
import '../../l10n/generated/app_localizations.dart';
import '../categories/categories_providers.dart';
import '../categories/category.dart';
import '../spaces/spaces_providers.dart';
import 'inventory_item.dart';
import 'inventory_providers.dart';
import 'item_widgets.dart';

/// Unit dropdown options from the Add design's `<select>`
/// (`pcs` / `L` / `kg` / `bottles`). Edit keeps a free-text unit.
const kItemUnits = <String>['pcs', 'L', 'kg', 'bottles'];

/// B4 Add Inventory Item (J-5) — the design's field groups: name, category
/// chips (+ Manage link), quantity + unit dropdown, priority pills, and the
/// full-width Save over a bordered card. Banner states mirror the design's
/// preview strip: saved, saved offline (queued `create_item`), failed.
/// Save locks after a successful write until any field changes so a tap
/// cannot create duplicate rows.
class AddItemScreen extends ConsumerStatefulWidget {
  const AddItemScreen({super.key});

  @override
  ConsumerState<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends ConsumerState<AddItemScreen> {
  final _name = TextEditingController();
  final _quantity = TextEditingController();

  String? _categoryId;
  String _unit = kItemUnits.first;
  Priority _priority = Priority.essential;

  String? _nameError;
  SaveBannerTone? _bannerTone;
  String? _bannerMessage;
  bool _saving = false;
  bool _saved = false;

  @override
  void dispose() {
    _name.dispose();
    _quantity.dispose();
    super.dispose();
  }

  /// Any field edit re-enables Save and clears stale error/banner state.
  void _onChanged() {
    if (_nameError == null && _bannerTone == null && !_saved) return;
    setState(() {
      _nameError = null;
      _bannerTone = null;
      _bannerMessage = null;
      _saved = false;
    });
  }

  Future<void> _save(AppLocalizations l10n, String spaceId) async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() {
        _nameError = l10n.itemNameRequired;
        _bannerTone = null;
        _bannerMessage = null;
      });
      return;
    }
    setState(() {
      _nameError = null;
      _saving = true;
    });

    final qty = num.tryParse(_quantity.text.trim());
    final categories =
        ref.read(categoriesProvider(spaceId)).value ?? const <Category>[];
    String? categoryName;
    for (final c in categories) {
      if (c.id == _categoryId) categoryName = c.name;
    }

    try {
      await ref
          .read(inventoryRepositoryProvider)
          .createItem(
            spaceId: spaceId,
            name: name,
            categoryId: _categoryId,
            priority: _priority,
            remainingQuantity: qty,
            remainingUnit: qty == null ? null : _unit,
          );
      ref.invalidate(itemsProvider(spaceId));
      if (!mounted) return;
      setState(() {
        _saving = false;
        _saved = true;
        _bannerTone = SaveBannerTone.success;
        _bannerMessage = categoryName == null
            ? l10n.itemSaved(name)
            : l10n.itemSavedTo(name, categoryName);
      });
    } catch (e) {
      if (!mounted) return;
      if (isNetworkError(e)) {
        // Offline: queue the whole form payload (replayed by
        // `create_item` in offline_replay) and show the design's
        // "Saved locally" state — Save locks like a success so the row
        // cannot be queued twice.
        await ref.read(offlineQueueProvider).enqueue({
          'op': kOpCreateItem,
          'space_id': spaceId,
          'name': name,
          'category_id': _categoryId,
          'priority': _priority.value,
          'needed_quantity': null,
          'needed_unit': null,
          'remaining_quantity': qty,
          'remaining_unit': qty == null ? null : _unit,
          'at': DateTime.now().toIso8601String(),
        });
        if (!mounted) return;
        setState(() {
          _saving = false;
          _saved = true;
          _bannerTone = SaveBannerTone.offline;
          _bannerMessage = l10n.savedOffline;
        });
      } else {
        setState(() {
          _saving = false;
          _bannerTone = SaveBannerTone.error;
          _bannerMessage = l10n.saveItemFailed;
        });
      }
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
        error: (e, _) => Center(child: Text(l10n.loadFailed('$e'))),
        data: (spaces) {
          if (spaces.isEmpty) return noSpaceLedger(context, l10n);
          final spaceId = resolveActiveSpaceId(spaces, storedSpaceId);
          return SafeArea(
            child: Column(
              children: [
                centeredHeader(
                  context,
                  l10n.addTitle,
                  fallbackPath: '/inventory',
                ),
                Expanded(child: _form(l10n, theme, spaceId)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _form(AppLocalizations l10n, ThemeData theme, String spaceId) {
    final scheme = theme.colorScheme;
    final categories =
        ref.watch(categoriesProvider(spaceId)).value ?? const <Category>[];

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.pageMargin),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppTheme.gutterMd,
          children: [
            if (_bannerTone != null)
              SaveBanner(tone: _bannerTone!, message: _bannerMessage!),
            LedgerCard(
              spacing: AppTheme.gutterMd,
              children: [
                InputField(
                  label: l10n.itemNameLabel,
                  hint: l10n.itemNameHint,
                  controller: _name,
                  errorText: _nameError,
                  textInputAction: TextInputAction.next,
                  onChanged: (_) => _onChanged(),
                ),
                // Category chips + Manage link (design `Category` group).
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 6, // gap-1.5
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.categoryFieldLabel,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        TextButton(
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppTheme.gutterSm,
                            ),
                            minimumSize: const Size(0, 36),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          onPressed: () =>
                              context.push(AppRoutes.inventoryCategories),
                          child: Text(
                            l10n.manageAction,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final c in categories)
                          PillChip(
                            c.name,
                            flat: true,
                            selected: _categoryId == c.id,
                            onTap: () {
                              // Design has no "Uncategorized" chip —
                              // tapping the selected chip again clears it.
                              setState(
                                () => _categoryId = _categoryId == c.id
                                    ? null
                                    : c.id,
                              );
                              _onChanged();
                            },
                          ),
                      ],
                    ),
                  ],
                ),
                // Quantity + unit dropdown (design 2-column grid).
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: InputField(
                        label: l10n.quantityLabel,
                        controller: _quantity,
                        mono: true,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        textInputAction: TextInputAction.next,
                        onChanged: (_) => _onChanged(),
                      ),
                    ),
                    const SizedBox(width: AppTheme.gutterSm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 6,
                        children: [
                          Text(
                            l10n.unitLabel,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          DropdownButtonFormField<String>(
                            initialValue: _unit,
                            items: [
                              for (final u in kItemUnits)
                                DropdownMenuItem(value: u, child: Text(u)),
                            ],
                            onChanged: (v) {
                              if (v == null) return;
                              setState(() => _unit = v);
                              _onChanged();
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                // Priority pills — selected tone follows the design
                // (Urgent = secondary, Essential/Optional = primary).
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 6,
                  children: [
                    Text(
                      l10n.priorityFieldLabel,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    Row(
                      children: [
                        for (final p in Priority.values) ...[
                          if (p != Priority.values.first)
                            const SizedBox(width: AppTheme.gutterSm),
                          Expanded(
                            child: PillChip(
                              switch (p) {
                                Priority.urgent => l10n.priorityUrgentLabel,
                                Priority.essential =>
                                  l10n.priorityEssentialLabel,
                                Priority.optional => l10n.priorityOptionalLabel,
                              },
                              flat: true,
                              tone: p == Priority.urgent
                                  ? PillChipTone.secondary
                                  : PillChipTone.primary,
                              selected: _priority == p,
                              onTap: () {
                                setState(() => _priority = p);
                                _onChanged();
                              },
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.gutterXs),
                SizedBox(
                  height: 48,
                  child: PillButton(
                    l10n.saveItem,
                    busy: _saving,
                    onPressed: _saved ? null : () => _save(l10n, spaceId),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
