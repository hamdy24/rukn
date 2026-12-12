import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/routing/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatter.dart';
import '../../core/widgets/badge.dart';
import '../../core/widgets/button.dart';
import '../../core/widgets/card.dart';
import '../../core/widgets/mistara.dart';
import '../../core/widgets/trend_chart.dart';
import '../../l10n/generated/app_localizations.dart';
import '../inventory/inventory_item.dart';
import '../inventory/inventory_providers.dart';
import '../spaces/space_model.dart';
import '../spaces/spaces_providers.dart';
import 'history_providers.dart';
import 'history_repository.dart';

/// Batch-6 "Item Price History & Trend" (FR-HIS-02, J-18: first UI caller
/// for `historyForItem`).
///
/// Layout follows the design: contextual header (back + `Price History`
/// + item subtitle + currency pill) → emerald summary banner (latest unit
/// price, delta badge, Lowest/Highest/Records strip) → Price Trend chart
/// card (≥2 purchases) or the single-purchase card (1) → Recorded Prices
/// list. Empty → `EmptyLedger` with the design's copy + Shopping action.
///
/// All money is LTR-pinned Western digits (D-011/D-015); dates follow
/// the locale; the chart interior stays LTR (plan §F).
class PriceHistoryScreen extends ConsumerWidget {
  const PriceHistoryScreen({super.key, this.itemId});

  /// Optional (route `/history/price/:itemId?`) — no id → empty state.
  final String? itemId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final spacesAsync = ref.watch(spacesProvider);
    final spaces = spacesAsync.value ?? const <Space>[];
    final stored = ref.watch(lastActiveSpaceIdProvider).value ?? '';
    final spaceId = spaces.isEmpty ? '' : resolveActiveSpaceId(spaces, stored);
    final space = spaces.isEmpty
        ? null
        : spaces.firstWhere((s) => s.id == spaceId, orElse: () => spaces.first);

    final id = itemId ?? '';
    final historyAsync = ref.watch(itemHistoryProvider(id));
    final items =
        ref.watch(itemsProvider(spaceId)).value ?? const <InventoryItem>[];
    InventoryItem? item;
    for (final i in items) {
      if (i.itemId == id) {
        item = i;
        break;
      }
    }

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Contextual header: back circle + title/subtitle + currency pill.
            Padding(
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
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).backButtonTooltip,
                    onPressed: () => context.canPop()
                        ? context.pop()
                        : context.go(AppRoutes.history),
                  ),
                  const SizedBox(width: AppTheme.gutterSm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.priceHistory,
                          style: theme.textTheme.titleLarge,
                        ),
                        if (item != null)
                          Text(
                            item.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (space != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(
                          AppTheme.radiusFull,
                        ),
                      ),
                      child: Text(
                        space.currency,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: historyAsync.when(
                loading: () => _skeleton(context),
                error: (e, _) =>
                    Center(child: Text('Could not load price history: $e')),
                data: (records) {
                  if (records.isEmpty) {
                    return EmptyLedger(
                      art: IconCircle(
                        Icons.show_chart,
                        background: scheme.primaryContainer,
                        foreground: scheme.onPrimaryContainer,
                      ),
                      title: l10n.noPriceHistoryTitle,
                      body: l10n.noPriceHistoryBody,
                      action: PillButton(
                        l10n.openShoppingList,
                        onPressed: () => context.go(AppRoutes.shopping),
                      ),
                    );
                  }
                  // Chronological (oldest → newest) for the trend line;
                  // the list renders newest first like the design.
                  final sorted = [...records]
                    ..sort((a, b) => a.purchasedAt.compareTo(b.purchasedAt));
                  final locale = Localizations.localeOf(context);
                  final currency = space?.currency ?? '';
                  final unitPrices = [for (final r in sorted) _unitPrice(r)];
                  final low = unitPrices.reduce((a, b) => a < b ? a : b);
                  final high = unitPrices.reduce((a, b) => a > b ? a : b);
                  final newest = sorted.last;
                  final newestUnit = unitPrices.last;
                  final prevUnit = sorted.length > 1
                      ? unitPrices[unitPrices.length - 2]
                      : null;
                  final unit = newest.unit;

                  return ListView(
                    padding: EdgeInsets.fromLTRB(
                      AppTheme.pageMargin,
                      AppTheme.gutterMd,
                      AppTheme.pageMargin,
                      AppTheme.gutterLg,
                    ),
                    children: [
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: AppTheme.gutterMd,
                        children: [
                          _banner(
                            context: context,
                            l10n: l10n,
                            locale: locale,
                            currency: currency,
                            newest: newest,
                            newestUnit: newestUnit,
                            prevUnit: prevUnit,
                            low: low,
                            high: high,
                            count: sorted.length,
                          ),
                          if (sorted.length >= 2)
                            _chartCard(
                              context: context,
                              l10n: l10n,
                              locale: locale,
                              currency: currency,
                              unit: unit,
                              sorted: sorted,
                              unitPrices: unitPrices,
                              low: low,
                              high: high,
                            )
                          else
                            _singleCard(
                              context: context,
                              l10n: l10n,
                              locale: locale,
                              currency: currency,
                              record: newest,
                            ),
                          _recordedList(
                            context: context,
                            l10n: l10n,
                            locale: locale,
                            currency: currency,
                            sorted: sorted,
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  static double _unitPrice(PurchaseRecord r) =>
      r.quantity > 0 ? r.price / r.quantity : r.price.toDouble();

  /// Emerald summary banner (`card-action`): latest unit price + delta
  /// badge, then the Lowest / Highest / Records strip.
  Widget _banner({
    required BuildContext context,
    required AppLocalizations l10n,
    required Locale locale,
    required String currency,
    required PurchaseRecord newest,
    required double newestUnit,
    required double? prevUnit,
    required double low,
    required double high,
    required int count,
  }) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final delta = prevUnit == null ? null : newestUnit - prevUnit;
    final deltaText = delta == null
        ? null
        : '${delta >= 0 ? '+' : '−'}${formatMoneyDigits(delta.abs())} $currency';

    return LedgerCard(
      variant: LedgerCardVariant.action,
      padding: const EdgeInsets.all(AppTheme.gutterLg),
      spacing: AppTheme.gutterSm,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.latestUnitPrice(
                      formatDate(newest.purchasedAt, locale),
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.primaryContainer,
                    ),
                  ),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      '${formatMoneyDigits(newestUnit)} $currency',
                      style: AppTheme.tabular(
                        theme.textTheme.displayMedium,
                      ).copyWith(color: scheme.onPrimary),
                    ),
                  ),
                ],
              ),
            ),
            if (deltaText != null) ...[
              const SizedBox(width: AppTheme.gutterSm),
              StatusBadge(
                deltaText,
                tone: delta! >= 0 ? BadgeTone.success : BadgeTone.warning,
                icon: delta >= 0 ? Icons.trending_up : Icons.trending_down,
              ),
            ],
          ],
        ),
        Container(height: 1, color: scheme.primaryContainer),
        Row(
          children: [
            _stripCell(context, l10n.lowest, formatMoneyDigits(low), scheme),
            _stripCell(context, l10n.highest, formatMoneyDigits(high), scheme),
            _stripCell(context, l10n.recordsLabel, '$count', scheme),
          ],
        ),
      ],
    );
  }

  Widget _stripCell(
    BuildContext context,
    String label,
    String value,
    ColorScheme scheme,
  ) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.primaryContainer,
            ),
          ),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              value,
              style: AppTheme.tabular(
                AppTheme.monoMdOf(context)?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: scheme.onPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Price Trend card: title + range chip, the chart, currency note.
  Widget _chartCard({
    required BuildContext context,
    required AppLocalizations l10n,
    required Locale locale,
    required String currency,
    required String? unit,
    required List<PurchaseRecord> sorted,
    required List<double> unitPrices,
    required double low,
    required double high,
  }) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return LedgerCard(
      padding: const EdgeInsets.all(AppTheme.gutterMd),
      spacing: AppTheme.gutterSm,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                unit == null
                    ? l10n.priceTrendBare(currency)
                    : l10n.priceTrend(currency, unit),
                style: theme.textTheme.titleLarge,
              ),
            ),
            const SizedBox(width: AppTheme.gutterSm),
            Text(
              formatMonthRange(
                sorted.first.purchasedAt,
                sorted.last.purchasedAt,
                locale,
              ),
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        TrendChart(
          values: unitPrices,
          labels: [for (final r in sorted) formatMonthDay(r.purchasedAt)],
          semanticLabel: '$currency ${formatMoneyDigits(low)} – ${formatMoneyDigits(high)}',
        ),
        Text(
          l10n.chartCurrencyNote(currency),
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  /// Single-purchase state (design state 2): one price + the note that a
  /// trend line appears from 2 purchases.
  Widget _singleCard({
    required BuildContext context,
    required AppLocalizations l10n,
    required Locale locale,
    required String currency,
    required PurchaseRecord record,
  }) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final unitPrice = _unitPrice(record);
    final qty = record.unit == null
        ? formatQuantity(record.quantity)
        : '${formatQuantity(record.quantity)} ${record.unit}';
    return LedgerCard(
      padding: const EdgeInsets.all(AppTheme.gutterLg),
      spacing: AppTheme.gutterSm,
      children: [
        Text(
          l10n.singlePurchase,
          style: theme.textTheme.labelSmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            record.unit == null
                ? '${formatMoneyDigits(unitPrice)} $currency'
                : '${formatMoneyDigits(unitPrice)} $currency / ${record.unit}',
            style: AppTheme.tabular(
              theme.textTheme.displayMedium,
            ).copyWith(color: scheme.primary),
          ),
        ),
        Text(
          l10n.recordedOn(
            formatDate(record.purchasedAt, locale),
            qty,
            formatMoney(record.price, currency, locale),
          ),
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        Container(
          padding: const EdgeInsets.all(AppTheme.gutterMd),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          ),
          child: Text(
            l10n.trendNote,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }

  /// Recorded Prices list — newest first, unit price right (primary on
  /// the newest row, like the design).
  Widget _recordedList({
    required BuildContext context,
    required AppLocalizations l10n,
    required Locale locale,
    required String currency,
    required List<PurchaseRecord> sorted,
  }) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final newestFirst = sorted.reversed.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppTheme.gutterSm,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(l10n.recordedPrices, style: theme.textTheme.titleLarge),
            Text(
              l10n.recordsCount(newestFirst.length),
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        for (var i = 0; i < newestFirst.length; i++)
          _priceRow(
            context: context,
            l10n: l10n,
            locale: locale,
            currency: currency,
            record: newestFirst[i],
            newest: i == 0,
          ),
      ],
    );
  }

  Widget _priceRow({
    required BuildContext context,
    required AppLocalizations l10n,
    required Locale locale,
    required String currency,
    required PurchaseRecord record,
    required bool newest,
  }) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final qty = record.unit == null
        ? formatQuantity(record.quantity)
        : '${formatQuantity(record.quantity)} ${record.unit}';
    final unitPrice = _unitPrice(record);
    return Container(
      padding: const EdgeInsets.all(AppTheme.gutterMd),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        boxShadow: AppTheme.shadowSm,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  formatDate(record.purchasedAt, locale),
                  style: theme.textTheme.titleLarge,
                ),
                Text(
                  l10n.qtyTotal(
                    qty,
                    formatMoney(record.price, currency, locale),
                  ),
                  style: AppTheme.tabular(
                    theme.textTheme.bodySmall,
                  ).copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppTheme.gutterSm),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              record.unit == null
                  ? '${formatMoneyDigits(unitPrice)} $currency'
                  : '${formatMoneyDigits(unitPrice)} $currency / ${record.unit}',
              style: AppTheme.tabular(
                AppTheme.monoMdOf(context)?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: newest ? scheme.primary : scheme.onSurface,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Loading: header skeleton blocks (banner + chart + rows), matching
  /// the design's `animate-pulse` blocks.
  Widget _skeleton(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerLowest;
    final radius = BorderRadius.circular(AppTheme.radiusLg);
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppTheme.pageMargin,
        AppTheme.gutterMd,
        AppTheme.pageMargin,
        AppTheme.gutterLg,
      ),
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppTheme.gutterMd,
          children: [
            Container(
              height: 132,
              decoration: BoxDecoration(color: color, borderRadius: radius),
            ),
            Container(
              height: 220,
              decoration: BoxDecoration(color: color, borderRadius: radius),
            ),
            Container(
              height: 64,
              decoration: BoxDecoration(color: color, borderRadius: radius),
            ),
            Container(
              height: 64,
              decoration: BoxDecoration(color: color, borderRadius: radius),
            ),
          ],
        ),
      ],
    );
  }
}
