import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/routing/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/button.dart';
import '../../core/widgets/card.dart';
import '../../core/widgets/chip.dart';
import '../../core/widgets/input_field.dart';
import '../../core/widgets/ledger_art.dart';
import '../../core/widgets/mistara.dart';
import '../../l10n/generated/app_localizations.dart';
import '../categories/categories_providers.dart';
import '../categories/category.dart';
import '../../core/utils/formatter.dart';
import '../spaces/spaces_providers.dart';
import 'inventory_item.dart';
import 'inventory_providers.dart';
import 'item_widgets.dart';

/// B4 Edit Item (J-6) — same field groups as Add but pre-filled from the
/// row: category becomes a dropdown (design `select`), unit becomes free
/// text (design `input`), and the footer is Cancel / Save Changes. Banner
/// states: changes saved / failed (no offline queue here — an edit that
/// could not reach the server fails loudly instead of silently diverging,
/// flagged in the PR). Save re-enables on any change like Edit Space.
class EditItemScreen extends ConsumerStatefulWidget {
  const EditItemScreen({super.key, required this.itemId});

  final String itemId;

  @override
  ConsumerState<EditItemScreen> createState() => _EditItemScreenState();
}

class _EditItemScreenState extends ConsumerState<EditItemScreen> {
  final _name = TextEditingController();
  final _quantity = TextEditingController();
  final _unit = TextEditingController();

  String? _categoryId;
  Priority _priority = Priority.essential;

  String? _nameError;
  SaveBannerTone? _bannerTone;
  String? _bannerMessage;
  bool _saving = false;
  bool _seeded = false;

  @override
  void dispose() {
    _name.dispose();
    _quantity.dispose();
    _unit.dispose();
    super.dispose();
  }

  void _onChanged() {
    if (_nameError == null && _bannerTone == null) return;
    setState(() {
      _nameError = null;
      _bannerTone = null;
      _bannerMessage = null;
    });
  }

  Future<void> _save(AppLocalizations l10n) async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() {
        _nameError = l10n.itemNameEmpty;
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
    final unit = _unit.text.trim();

    try {
      await ref.read(inventoryRepositoryProvider).updateItem(widget.itemId, {
        'name': name,
        'category_id': _categoryId,
        'remaining_quantity': qty,
        'remaining_unit': unit.isEmpty ? null : unit,
        'priority': _priority.value,
      });
      if (!mounted) return;
      setState(() {
        _saving = false;
        _bannerTone = SaveBannerTone.success;
        _bannerMessage = l10n.changesSaved;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _bannerTone = SaveBannerTone.error;
        _bannerMessage = l10n.saveChangesFailed;
      });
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
          final itemsAsync = ref.watch(itemsProvider(spaceId));

          return SafeArea(
            child: Column(
              children: [
                centeredHeader(
                  context,
                  l10n.editTitle,
                  fallbackPath: '/inventory/item/${widget.itemId}',
                ),
                Expanded(
                  child: itemsAsync.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (e, _) => Center(child: Text(l10n.loadFailed('$e'))),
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
                        return EmptyLedger(
                          art: const CornerArt(),
                          title: l10n.itemNotFoundTitle,
                          body: l10n.itemNotFoundBody,
                          action: PillButton(
                            l10n.goBackInventory,
                            variant: PillButtonVariant.tertiary,
                            onPressed: () => context.go(AppRoutes.inventory),
                          ),
                        );
                      }
                      _seed(resolved);
                      return _form(l10n, theme, spaceId);
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Fill the controllers once, after the async item resolves (same
  /// contract as Edit Space — the value is not there in initState).
  void _seed(InventoryItem item) {
    if (_seeded) return;
    _seeded = true;
    final seeded = item;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _name.text = seeded.name;
      _quantity.text = seeded.remainingQuantity == null
          ? ''
          : formatQuantity(seeded.remainingQuantity!);
      _unit.text = seeded.remainingUnit ?? '';
      setState(() {
        _categoryId = seeded.categoryId;
        _priority = seeded.priority;
      });
    });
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
                  controller: _name,
                  errorText: _nameError,
                  textInputAction: TextInputAction.next,
                  onChanged: (_) => _onChanged(),
                ),
                // Category dropdown (design `select`, incl. an
                // "Uncategorized" option for a cleared category).
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 6,
                  children: [
                    Text(
                      l10n.categoryFieldLabel,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    DropdownButtonFormField<String>(
                      // Keyed on the value: the post-frame seed changes
                      // `_categoryId` after first build, and a FormField's
                      // initialValue only applies to its initial state.
                      key: ValueKey(_categoryId ?? ''),
                      initialValue: _categoryId ?? '',
                      items: [
                        DropdownMenuItem(
                          value: '',
                          child: Text(l10n.uncategorized),
                        ),
                        for (final c in categories)
                          DropdownMenuItem(value: c.id, child: Text(c.name)),
                      ],
                      onChanged: (v) {
                        setState(
                          () => _categoryId = v == null || v.isEmpty ? null : v,
                        );
                        _onChanged();
                      },
                    ),
                  ],
                ),
                // Quantity + free-text unit (design 2-column grid).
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
                      child: InputField(
                        label: l10n.unitLabel,
                        controller: _unit,
                        textInputAction: TextInputAction.done,
                        onChanged: (_) => _onChanged(),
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
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 44,
                        child: PillButton(
                          l10n.cancel,
                          variant: PillButtonVariant.tertiary,
                          onPressed: _saving
                              ? null
                              : () => context.canPop()
                                    ? context.pop()
                                    : context.go(AppRoutes.inventory),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppTheme.gutterSm),
                    Expanded(
                      child: SizedBox(
                        height: 44,
                        child: PillButton(
                          l10n.saveChanges,
                          busy: _saving,
                          onPressed: () => _save(l10n),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
