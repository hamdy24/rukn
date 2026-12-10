import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/button.dart';
import '../../core/widgets/card.dart';
import '../../core/widgets/input_field.dart';
import '../../l10n/generated/app_localizations.dart';
import '../inventory/inventory_item.dart';
import '../inventory/inventory_providers.dart';
import '../spaces/spaces_providers.dart';
import '../inventory/item_widgets.dart';
import 'categories_providers.dart';
import 'category.dart';

/// B4 Categories (J-15) — in-page list / form / delete views over the
/// design's preview strip (never a dialog): cards with a tinted icon disc,
/// item counts, edit + delete (hidden for seeded defaults — no-delete
/// rule), an icon/color picker form writing the existing `icon`/`color`
/// columns, and a careful delete confirmation whose body changes with the
/// usage count.
class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

enum _CatView { list, form, delete }

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  _CatView _view = _CatView.list;
  Category? _editing; // null → creating a new category
  Category? _deleteTarget;

  final _name = TextEditingController();
  String? _nameError;
  String _icon = 'category';
  String _color = kCategoryPalette.first;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _openForm([Category? category]) {
    _editing = category;
    _name.text = category?.name ?? '';
    _icon = category?.icon ?? 'category';
    _color = category?.color ?? kCategoryPalette.first;
    setState(() {
      _view = _CatView.form;
      _nameError = null;
    });
  }

  void _openDelete(Category category) {
    _deleteTarget = category;
    setState(() => _view = _CatView.delete);
  }

  Future<void> _save(String spaceId) async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(
        () => _nameError = AppLocalizations.of(context).categoryNameRequired,
      );
      return;
    }
    setState(() {
      _nameError = null;
      _busy = true;
    });
    final repo = ref.read(categoriesRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final editing = _editing;
      if (editing == null) {
        await repo.create(
          spaceId: spaceId,
          name: name,
          icon: _icon,
          color: _color,
        );
      } else {
        await repo.update(
          categoryId: editing.id,
          name: name,
          icon: _icon,
          color: _color,
        );
      }
      if (!mounted) return;
      setState(() {
        _busy = false;
        _view = _CatView.list;
      });
    } catch (e) {
      // Duplicate names are rejected by the DB unique index — no design
      // error state exists for the form, so the answer rides a snackbar.
      if (!mounted) return;
      setState(() => _busy = false);
      messenger.showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> _delete() async {
    final target = _deleteTarget;
    if (target == null) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(categoriesRepositoryProvider).delete(target.id);
      if (!mounted) return;
      setState(() {
        _busy = false;
        _view = _CatView.list;
        _deleteTarget = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      messenger.showSnackBar(SnackBar(content: Text('$e')));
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
          final categoriesAsync = ref.watch(categoriesProvider(spaceId));
          final items =
              ref.watch(itemsProvider(spaceId)).value ??
              const <InventoryItem>[];

          return SafeArea(
            child: Column(
              children: [
                _header(l10n, theme),
                Expanded(
                  child: categoriesAsync.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (e, _) =>
                        Center(child: Text('Could not load categories: $e')),
                    data: (categories) => switch (_view) {
                      _CatView.list => _list(
                        l10n,
                        theme,
                        spaceId,
                        categories,
                        items,
                      ),
                      _CatView.form => _form(l10n, theme, spaceId),
                      _CatView.delete => _deleteCard(l10n, theme, items),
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

  /// Design header: back circle + centered `title-md` + primary New pill.
  Widget _header(AppLocalizations l10n, ThemeData theme) {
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
            child: Center(
              child: Text(
                l10n.categoriesTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontFamily: AppTheme.displayOf(context),
                ),
              ),
            ),
          ),
          // Design New pill: solid primary, `+` icon, `shadow-sm`.
          Material(
            color: scheme.primary,
            shape: RoundedRectangleBorder(borderRadius: radius),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: _view == _CatView.form ? null : () => _openForm(),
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
                    Icon(Icons.add, size: 16, color: scheme.onPrimary),
                    const SizedBox(width: 4),
                    Text(
                      l10n.newAction,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onPrimary,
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

  Widget _list(
    AppLocalizations l10n,
    ThemeData theme,
    String spaceId,
    List<Category> categories,
    List<InventoryItem> items,
  ) {
    if (categories.isEmpty) {
      // Unreachable in practice (every space seeds 7 defaults) — plain
      // answer like the other design-less states.
      return const Center(child: Text('No categories yet.'));
    }
    return ListView(
      padding: EdgeInsets.fromLTRB(
        AppTheme.pageMargin,
        AppTheme.gutterMd,
        AppTheme.pageMargin,
        AppTheme.gutterLg,
      ),
      children: [
        for (final c in categories) ...[
          _CategoryCard(
            category: c,
            itemCount: items.where((i) => i.categoryId == c.id).length,
            onEdit: () => _openForm(c),
            onDelete: c.isDefault ? null : () => _openDelete(c),
          ),
          const SizedBox(height: AppTheme.gutterSm),
        ],
      ],
    );
  }

  Widget _form(AppLocalizations l10n, ThemeData theme, String spaceId) {
    final scheme = theme.colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.pageMargin),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppTheme.gutterMd,
          children: [
            LedgerCard(
              spacing: AppTheme.gutterMd,
              children: [
                Text(
                  l10n.addEditCategory,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontFamily: AppTheme.displayOf(context),
                  ),
                ),
                InputField(
                  label: l10n.categoryNameLabel,
                  controller: _name,
                  errorText: _nameError,
                  textInputAction: TextInputAction.done,
                  onChanged: (_) {
                    if (_nameError != null) setState(() => _nameError = null);
                  },
                ),
                // Icon & color pickers over the existing columns (J-15).
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 6,
                  children: [
                    Text(
                      l10n.iconColorLabel,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    Wrap(
                      spacing: AppTheme.gutterSm,
                      runSpacing: AppTheme.gutterSm,
                      children: [
                        for (final name in kCategoryIcons.keys)
                          _IconDisc(
                            icon: categoryIconOf(name),
                            selected: _icon == name,
                            onTap: () => setState(() => _icon = name),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppTheme.gutterXs),
                    Wrap(
                      spacing: AppTheme.gutterSm,
                      runSpacing: AppTheme.gutterSm,
                      children: [
                        for (final hex in kCategoryPalette)
                          _ColorDot(
                            hex: hex,
                            selected: _color == hex,
                            onTap: () => setState(() => _color = hex),
                          ),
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
                          onPressed: _busy
                              ? null
                              : () => setState(() => _view = _CatView.list),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppTheme.gutterSm),
                    Expanded(
                      child: SizedBox(
                        height: 44,
                        child: PillButton(
                          _editing == null ? l10n.save : l10n.saveChanges,
                          busy: _busy,
                          onPressed: () => _save(spaceId),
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

  Widget _deleteCard(
    AppLocalizations l10n,
    ThemeData theme,
    List<InventoryItem> items,
  ) {
    final scheme = theme.colorScheme;
    final target = _deleteTarget;
    if (target == null) return const SizedBox.shrink();
    final count = items.where((i) => i.categoryId == target.id).length;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.pageMargin),
        child: Container(
          width: double.infinity,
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
                l10n.deleteConfirmTitle(target.name),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: scheme.error,
                ),
              ),
              Text(
                count > 0
                    ? l10n.catDeleteUsedBody(count)
                    : l10n.catDeleteEmptyBody,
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
                    onPressed: _busy
                        ? null
                        : () => setState(() {
                            _view = _CatView.list;
                            _deleteTarget = null;
                          }),
                  ),
                  const SizedBox(width: AppTheme.gutterSm),
                  PillButton(
                    l10n.deleteCategoryAction,
                    variant: PillButtonVariant.destructive,
                    onPressed: _busy ? null : _delete,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Design category row: tinted icon disc + name/count + edit & delete
/// discs (delete hidden for seeded defaults).
class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.category,
    required this.itemCount,
    required this.onEdit,
    this.onDelete,
  });

  final Category category;
  final int itemCount;
  final VoidCallback onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = categoryColorOf(category.color);
    final radius = BorderRadius.circular(12); // design `rounded-md`

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: AppTheme.shadowSm,
      ),
      child: Material(
        color: scheme.surfaceContainerLowest,
        shape: RoundedRectangleBorder(borderRadius: radius),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.gutterMd),
          child: Row(
            children: [
              // Icon disc: category color at ~18% alpha + full-color glyph.
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  categoryIconOf(category.icon),
                  size: 20,
                  color: color,
                ),
              ),
              const SizedBox(width: AppTheme.gutterSm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(category.name, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      l10n.catItemsCount(itemCount),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppTheme.gutterSm),
              _CardAction(
                icon: Icons.edit,
                tooltip: l10n.editCategoryTooltip(category.name),
                color: scheme.onSurfaceVariant,
                onTap: onEdit,
              ),
              if (onDelete != null) ...[
                const SizedBox(width: 4),
                _CardAction(
                  icon: Icons.delete,
                  tooltip: l10n.deleteCategoryTooltip(category.name),
                  color: scheme.error,
                  onTap: onDelete!,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// 36×36 quiet disc button on a category card.
class _CardAction extends StatelessWidget {
  const _CardAction({
    required this.icon,
    required this.tooltip,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(AppTheme.radiusFull);
    return Semantics(
      button: true,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        child: Material(
          color: scheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(borderRadius: radius),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: SizedBox(
              width: 36,
              height: 36,
              child: Icon(icon, size: 18, color: color),
            ),
          ),
        ),
      ),
    );
  }
}

/// 40px icon picker disc — selected gets the design's primary ring.
class _IconDisc extends StatelessWidget {
  const _IconDisc({
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(AppTheme.radiusFull);
    return Material(
      color: selected ? scheme.primaryContainer : scheme.surfaceContainer,
      shape: CircleBorder(
        side: selected
            ? BorderSide(color: scheme.primary, width: 2)
            : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(
            icon,
            size: 20,
            color: selected ? scheme.onPrimaryContainer : scheme.onSurface,
          ),
        ),
      ),
    );
  }
}

/// 32px palette dot — selected gets the design's primary ring.
class _ColorDot extends StatelessWidget {
  const _ColorDot({
    required this.hex,
    required this.selected,
    required this.onTap,
  });

  final String hex;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: Colors.transparent,
      shape: CircleBorder(
        side: BorderSide(
          color: selected ? scheme.primary : scheme.outlineVariant,
          width: selected ? 2 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: categoryColorOf(hex),
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}
