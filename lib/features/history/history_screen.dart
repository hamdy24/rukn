import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/routing/app_routes.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/currency.dart';
import '../../core/widgets/badge.dart';
import '../../core/widgets/button.dart';
import '../../core/widgets/card.dart';
import '../../core/widgets/chip.dart';
import '../../core/widgets/ledger_art.dart';
import '../../core/widgets/mistara.dart';
import '../../core/widgets/nav_dock.dart';
import '../../l10n/generated/app_localizations.dart';
import '../categories/categories_providers.dart';
import '../categories/category.dart';
import '../inventory/inventory_item.dart';
import '../inventory/inventory_providers.dart';
import '../spaces/spaces_providers.dart';
import 'history_format.dart';
import 'history_providers.dart';
import 'history_repository.dart';

/// Batch-6 "Purchase History & Spending" (FR-HIS-01/02).
///
/// Layout follows the design: header (title + `Space · Append-only` +
/// Trends pill) → emerald spending card with category breakdown → date
/// chips (+ custom range panel) → category chips → "Recorded Purchases"
/// rows. J-19: the AppBar range picker is replaced by the design's date
/// chips + computed total; the B6 designs show **no edit/delete** on
/// records, so history stays immutable append-only (verified 2026-12-08).
///
/// Interim affordances (flagged in `extras/STAGE_BREAKDOWN.md`):
/// * Trends pill → price history of the newest purchase in view (B6's
///   only trends surface is per-item; there is no global trends screen).
/// * Offline banner not implemented — no connectivity signal (D-008).
/// * Uncategorized records are visible under "All categories" but have
///   no chip to filter by (design chips are named categories only).
class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spacesAsync = ref.watch(spacesProvider);
    final storedSpaceId = ref.watch(lastActiveSpaceIdProvider).value ?? '';

    return Scaffold(
      body: spacesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Could not load: $e')),
        data: (spaces) {
          if (spaces.isEmpty) {
            return EmptyLedger(
              art: const CornerArt(),
              title: 'No space yet',
              body:
                  'The ledger lives inside a space — create your '
                  'corner or join your partner’s first.',
              action: FilledButton(
                onPressed: () => context.push(AppRoutes.spaces),
                child: const Text('Open spaces'),
              ),
            );
          }
          final spaceId = resolveActiveSpaceId(spaces, storedSpaceId);
          final space = spaces.firstWhere(
            (s) => s.id == spaceId,
            orElse: () => spaces.first,
          );
          return _HistoryBody(
            spaceId: spaceId,
            spaceName: space.name,
            currency: space.currency,
          );
        },
      ),
    );
  }
}

enum _DateFilter { all, thisMonth, lastMonth, custom }

class _HistoryBody extends ConsumerStatefulWidget {
  const _HistoryBody({
    required this.spaceId,
    required this.spaceName,
    required this.currency,
  });

  final String spaceId;
  final String spaceName;
  final String currency;

  @override
  ConsumerState<_HistoryBody> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<_HistoryBody> {
  _DateFilter _dateFilter = _DateFilter.all;
  DateTime? _customFrom;
  DateTime? _customTo;
  bool _dateError = false;

  /// Category id; null = all categories (design `cf-all`).
  String? _catFilter;

  /// Inclusive local date window for the active chip: (start, exclusive
  /// end). `thisMonth` leaves the end open (records can't be future).
  (DateTime?, DateTime?) _range() {
    final now = DateTime.now();
    return switch (_dateFilter) {
      _DateFilter.all => (null, null),
      _DateFilter.thisMonth => (DateTime(now.year, now.month, 1), null),
      _DateFilter.lastMonth => (
        DateTime(now.year, now.month - 1, 1),
        DateTime(now.year, now.month, 1),
      ),
      _DateFilter.custom => (
        _customFrom,
        _customTo?.add(const Duration(days: 1)),
      ),
    };
  }

  bool _inRange(PurchaseRecord r, DateTime? from, DateTime? toEx) {
    if (from != null && r.purchasedAt.isBefore(from)) return false;
    if (toEx != null && !r.purchasedAt.isBefore(toEx)) return false;
    return true;
  }

  Future<void> _pickDate({required bool isFrom}) async {
    final now = DateTime.now();
    final initial = (isFrom ? _customFrom : _customTo) ?? now;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isAfter(now) ? now : initial,
      firstDate: DateTime(2020),
      lastDate: now,
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (isFrom) {
        _customFrom = picked;
      } else {
        _customTo = picked;
      }
      _dateError = false;
    });
  }

  void _applyCustom() {
    final from = _customFrom;
    final to = _customTo;
    final invalid = from == null || to == null || from.isAfter(to);
    setState(() {
      _dateError = invalid;
      if (!invalid) _dateFilter = _DateFilter.custom;
    });
  }

  void _selectFilter(_DateFilter f) {
    setState(() {
      _dateFilter = f;
      _dateError = false;
    });
  }

  void _resetFilters() {
    setState(() {
      _dateFilter = _DateFilter.all;
      _customFrom = null;
      _customTo = null;
      _catFilter = null;
      _dateError = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final items =
        ref.watch(itemsProvider(widget.spaceId)).value ??
        const <InventoryItem>[];
    final categories =
        ref.watch(categoriesProvider(widget.spaceId)).value ??
        const <Category>[];
    final historyAsync = ref.watch(historyProvider(widget.spaceId));

    return Scaffold(
      body: SafeArea(
        bottom: false, // dock clearance is measured below, not consumed
        child: historyAsync.when(
          loading: () =>
              _scroll([_header(l10n, null), _dateChips(l10n), _skeletons()]),
          error: (e, _) => Center(child: Text('Could not load history: $e')),
          data: (records) {
            final itemsById = {for (final i in items) i.itemId: i};
            final (from, toEx) = _range();
            final dateFiltered = [
              for (final r in records)
                if (_inRange(r, from, toEx)) r,
            ];
            final filtered = _catFilter == null
                ? dateFiltered
                : [
                    for (final r in dateFiltered)
                      if (itemsById[r.itemId]?.categoryId == _catFilter) r,
                  ];

            // Category chips = categories present in the date-filtered
            // view (design shows exactly the categories with records),
            // plus the active selection so it stays visible/deselectable.
            final presentIds = <String?>{};
            for (final r in dateFiltered) {
              presentIds.add(itemsById[r.itemId]?.categoryId);
            }
            final chipCats = [
              for (final c in categories)
                if (presentIds.contains(c.id) || c.id == _catFilter) c,
            ];

            // One currency per Space (FRD NFR) — a single combined total
            // is correct by construction; the design's multi-currency
            // state cannot occur here, so no per-currency split needed.
            final totalSpent = filtered.fold<num>(0, (sum, r) => sum + r.price);
            final byCat = <String?, num>{};
            for (final r in filtered) {
              final id = itemsById[r.itemId]?.categoryId;
              byCat[id] = (byCat[id] ?? 0) + r.price;
            }
            final breakdown = byCat.entries.toList()
              ..sort((a, b) => b.value.compareTo(a.value));

            final periodLabel = _periodLabel(l10n, locale);

            final children = <Widget>[
              _header(
                l10n,
                filtered.isNotEmpty
                    ? filtered.first.itemId
                    : (records.isNotEmpty ? records.first.itemId : null),
              ),
              if (filtered.isEmpty)
                _SpendingEmpty(l10n: l10n)
              else
                _SpendingCard(
                  periodLabel: periodLabel,
                  total: totalSpent,
                  currency: widget.currency,
                  count: filtered.length,
                  breakdown: breakdown,
                  categories: categories,
                ),
              _dateChips(l10n),
              if (_dateFilter == _DateFilter.custom) _customPanel(l10n, locale),
              if (records.isNotEmpty || _catFilter != null)
                _categoryChips(l10n, chipCats),
              if (filtered.isEmpty)
                records.isEmpty
                    ? EmptyLedger(
                        art: IconCircle(
                          Icons.receipt_long,
                          background: Theme.of(
                            context,
                          ).colorScheme.primaryContainer,
                          foreground: Theme.of(
                            context,
                          ).colorScheme.onPrimaryContainer,
                        ),
                        title: l10n.emptyHistoryTitle,
                        body: l10n.emptyHistoryBody,
                        action: PillButton(
                          l10n.goToShoppingList,
                          onPressed: () => context.go(AppRoutes.shopping),
                        ),
                      )
                    : EmptyLedger(
                        art: IconCircle(
                          Icons.filter_alt_off,
                          background: Theme.of(
                            context,
                          ).colorScheme.surfaceContainerLow,
                          foreground: Theme.of(
                            context,
                          ).colorScheme.onSurfaceVariant,
                        ),
                        title: l10n.noResultsTitle,
                        body: l10n.noResultsBody,
                        action: PillButton(
                          l10n.resetFilters,
                          onPressed: _resetFilters,
                        ),
                      )
              else
                _recordsList(l10n, locale, filtered, itemsById, categories),
            ];
            return _scroll(children);
          },
        ),
      ),
    );
  }

  String _periodLabel(AppLocalizations l10n, Locale locale) =>
      switch (_dateFilter) {
        _DateFilter.all => l10n.periodAllTime,
        _DateFilter.thisMonth => l10n.periodThisMonth,
        _DateFilter.lastMonth => l10n.periodLastMonth,
        _DateFilter.custom =>
          (_customFrom != null && _customTo != null)
              ? '${historyDate(_customFrom!, locale)} – '
                    '${historyDate(_customTo!, locale)}'
              : l10n.filterCustom,
      };

  ListView _scroll(List<Widget> children) => ListView(
    // Dock clearance (design page `pb-24`): last row ends above the
    // floating pill, scaling with the system inset.
    padding: EdgeInsets.fromLTRB(
      AppTheme.pageMargin,
      AppTheme.gutterLg,
      AppTheme.pageMargin,
      NavDock.clearanceOf(context),
    ),
    children: [
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppTheme.gutterMd, // design `gap-gutter-md`
        children: children,
      ),
    ],
  );

  Widget _header(AppLocalizations l10n, String? newestItemId) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.historyTitle, style: theme.textTheme.headlineLarge),
              Text(
                '${widget.spaceName} · ${l10n.appendOnly}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppTheme.gutterSm),
        // B6 header pill (quiet surface chip — not a filter chip).
        _TrendsPill(
          label: l10n.trends,
          onTap: () {
            // B6's trends surface is per-item: open the newest purchase
            // in the current view (empty list → the empty state).
            context.push(
              newestItemId == null
                  ? AppRoutes.historyPrice
                  : AppRoutes.historyPriceItem(newestItemId),
            );
          },
        ),
      ],
    );
  }

  Widget _dateChips(AppLocalizations l10n) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: 6, // design `gap-1.5`
        children: [
          PillChip(
            l10n.periodAllTime,
            selected: _dateFilter == _DateFilter.all,
            onTap: () => _selectFilter(_DateFilter.all),
          ),
          PillChip(
            l10n.periodThisMonth,
            selected: _dateFilter == _DateFilter.thisMonth,
            onTap: () => _selectFilter(_DateFilter.thisMonth),
          ),
          PillChip(
            l10n.periodLastMonth,
            selected: _dateFilter == _DateFilter.lastMonth,
            onTap: () => _selectFilter(_DateFilter.lastMonth),
          ),
          _QuietChip(
            label: l10n.filterCustom,
            icon: Icons.calendar_today,
            selected: _dateFilter == _DateFilter.custom,
            onTap: () => _selectFilter(_DateFilter.custom),
          ),
        ],
      ),
    );
  }

  Widget _categoryChips(AppLocalizations l10n, List<Category> chipCats) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: 6,
        children: [
          PillChip(
            l10n.allCategories,
            tone: PillChipTone.secondary,
            selected: _catFilter == null,
            onTap: () => setState(() => _catFilter = null),
          ),
          for (final c in chipCats)
            PillChip(
              c.name,
              tone: PillChipTone.secondary,
              flat: true,
              selected: _catFilter == c.id,
              onTap: () =>
                  setState(() => _catFilter = _catFilter == c.id ? null : c.id),
            ),
        ],
      ),
    );
  }

  Widget _customPanel(AppLocalizations l10n, Locale locale) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppTheme.gutterMd),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        boxShadow: AppTheme.shadowSm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppTheme.gutterSm,
        children: [
          Row(
            children: [
              Expanded(
                child: _DateField(
                  label: l10n.filterFrom,
                  value: _customFrom,
                  locale: locale,
                  onTap: () => _pickDate(isFrom: true),
                ),
              ),
              const SizedBox(width: AppTheme.gutterSm),
              Expanded(
                child: _DateField(
                  label: l10n.filterTo,
                  value: _customTo,
                  locale: locale,
                  onTap: () => _pickDate(isFrom: false),
                ),
              ),
            ],
          ),
          if (_dateError)
            Text(
              l10n.dateRangeError,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.error,
                fontWeight: FontWeight.w500,
              ),
            ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SizedBox.shrink(),
              PillButton(l10n.applyRange, onPressed: _applyCustom),
            ],
          ),
        ],
      ),
    );
  }

  Widget _recordsList(
    AppLocalizations l10n,
    Locale locale,
    List<PurchaseRecord> filtered,
    Map<String, InventoryItem> itemsById,
    List<Category> categories,
  ) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppTheme.gutterSm, // list grid `gap-gutter-sm`
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(l10n.recordedPurchases, style: theme.textTheme.titleLarge),
            Text(
              l10n.recordsCount(filtered.length),
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        for (final r in filtered)
          _HistoryRow(
            record: r,
            itemName: itemsById[r.itemId]?.name ?? 'Item',
            categoryLabel: categoryLabel(
              categories,
              itemsById[r.itemId]?.categoryId,
            ),
            currency: widget.currency,
            locale: locale,
            l10n: l10n,
            onTap: () => context.push(AppRoutes.historyRecord(r.historyId)),
          ),
      ],
    );
  }

  Widget _skeletons() => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppTheme.gutterSm,
    children: List.generate(
      3,
      (_) => Container(
        height: 80, // design loading rows `h-20`
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          boxShadow: AppTheme.shadowSm,
        ),
      ),
    ),
  );
}

/// B6 emerald spending summary (`card-action`): period label, display
/// total, `N purchases · From Checkout`, Immutable badge, and the 2-column
/// category breakdown.
class _SpendingCard extends StatelessWidget {
  const _SpendingCard({
    required this.periodLabel,
    required this.total,
    required this.currency,
    required this.count,
    required this.breakdown,
    required this.categories,
  });

  final String periodLabel;
  final num total;
  final String currency;
  final int count;
  final List<MapEntry<String?, num>> breakdown;
  final List<Category> categories;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);

    return LedgerCard(
      variant: LedgerCardVariant.action,
      padding: const EdgeInsets.all(AppTheme.gutterLg), // design `p-gutter-lg`
      spacing: AppTheme.gutterSm,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    '${l10n.totalSpending} · $periodLabel',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.primaryContainer,
                    ),
                  ),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      formatMoney(total, currency, locale),
                      style: AppTheme.tabular(
                        theme.textTheme.displayMedium,
                      ).copyWith(color: scheme.onPrimary),
                    ),
                  ),
                  Text(
                    l10n.purchasesFromCheckout(count),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.primaryContainer,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppTheme.gutterSm),
            StatusBadge(
              l10n.immutableBadge,
              tone: BadgeTone.success,
              icon: Icons.lock,
            ),
          ],
        ),
        if (breakdown.isNotEmpty) ...[
          Container(height: 1, color: scheme.primaryContainer),
          LayoutBuilder(
            builder: (context, constraints) {
              // 2-column grid (`grid-cols-2`) built from constraints so
              // it stays fluid at 320px and on tablets (D-012).
              final chipW = (constraints.maxWidth - AppTheme.gutterSm) / 2;
              return Wrap(
                spacing: AppTheme.gutterSm,
                runSpacing: AppTheme.gutterSm,
                children: [
                  for (final e in breakdown)
                    SizedBox(
                      width: chipW,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.primaryContainer,
                          borderRadius: BorderRadius.circular(
                            AppTheme.radiusMd,
                          ),
                        ),
                        child: Row(
                          children: [
                            Flexible(
                              child: Text(
                                categoryLabel(categories, e.key),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: scheme.onPrimaryContainer,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppTheme.gutterXs),
                            Directionality(
                              textDirection: TextDirection.ltr,
                              child: Text(
                                formatMoney(e.value, currency, locale),
                                style: AppTheme.tabular(
                                  AppTheme.monoMdOf(context)?.copyWith(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: scheme.onPrimaryContainer,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ],
    );
  }
}

/// `No spending in this view` — spending slot when the filtered view is
/// empty (design `spending-empty`).
class _SpendingEmpty extends StatelessWidget {
  const _SpendingEmpty({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LedgerCard(
      variant: LedgerCardVariant.interactive,
      padding: const EdgeInsets.all(AppTheme.gutterMd),
      spacing: AppTheme.gutterXs,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppTheme.gutterXs,
          children: [
            Text(l10n.spendingEmptyTitle, style: theme.textTheme.titleLarge),
            Text(
              l10n.spendingEmptyBody,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// One immutable purchase row (`hist-row`): title + category pill + date ·
/// Qty meta on the left, mono price + chevron on the right.
class _HistoryRow extends StatelessWidget {
  const _HistoryRow({
    required this.record,
    required this.itemName,
    required this.categoryLabel,
    required this.currency,
    required this.locale,
    required this.l10n,
    required this.onTap,
  });

  final PurchaseRecord record;
  final String itemName;
  final String categoryLabel;
  final String currency;
  final Locale locale;
  final AppLocalizations l10n;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final radius = BorderRadius.circular(AppTheme.radiusMd);
    final qty = record.unit == null
        ? l10n.qtyBare(historyQty(record.quantity))
        : l10n.qtyUnit(historyQty(record.quantity), record.unit!);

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
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppTheme.gutterMd),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4, // design inner `gap-1`
                    children: [
                      Text(
                        itemName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleLarge,
                      ),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: scheme.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(
                                AppTheme.radiusFull,
                              ),
                            ),
                            child: Text(
                              categoryLabel,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                          Text(
                            '${historyDate(record.purchasedAt, locale)} · $qty',
                            style: AppTheme.tabular(
                              theme.textTheme.bodySmall,
                            ).copyWith(color: scheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppTheme.gutterSm),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        formatMoney(record.price, currency, locale),
                        style: AppTheme.tabular(
                          AppTheme.monoMdOf(context)?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: scheme.primary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    const FlowChevron(size: 18),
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

/// B6 `Custom` date chip: neutral surface pill with a leading icon
/// (PillChip's icon variant is primary-container — wrong here).
class _QuietChip extends StatelessWidget {
  const _QuietChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final fg = selected ? scheme.onPrimary : scheme.onSurface;
    final bg = selected ? scheme.primary : scheme.surfaceContainerLowest;
    return Material(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 36),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 16, color: fg),
                const SizedBox(width: 4),
                Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(color: fg),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// B6 header Trends pill: quiet surface, primary label + chart icon.
class _TrendsPill extends StatelessWidget {
  const _TrendsPill({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 36),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.show_chart, size: 16, color: scheme.primary),
                const SizedBox(width: 4),
                Text(
                  label,
                  style: Theme.of(
                    context,
                  ).textTheme.labelSmall?.copyWith(color: scheme.primary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// `From` / `To` field in the custom range panel (B6 date input).
class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.value,
    required this.locale,
    required this.onTap,
  });

  final String label;
  final DateTime? value;
  final Locale locale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
          child: Container(
            constraints: const BoxConstraints(minHeight: 36), // `min-h-9`
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            decoration: BoxDecoration(
              color: scheme.surface,
              border: Border.all(color: scheme.outlineVariant),
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            ),
            child: Text(
              value == null ? '—' : historyDate(value!, locale),
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurface,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
