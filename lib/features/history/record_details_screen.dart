import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/routing/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatter.dart';
import '../../core/widgets/badge.dart';
import '../../core/widgets/button.dart';
import '../../core/widgets/card.dart';
import '../../core/widgets/ledger_art.dart';
import '../../core/widgets/mistara.dart';
import '../../l10n/generated/app_localizations.dart';
import '../categories/categories_providers.dart';
import '../categories/category.dart';
import '../inventory/inventory_item.dart';
import '../inventory/inventory_providers.dart';
import '../spaces/space_model.dart';
import '../spaces/spaces_providers.dart';
import 'history_providers.dart';
import 'history_repository.dart';

/// Batch-6 "Purchase Details" (FR-HIS-01): one immutable checkout record —
/// summary card (category, title, Checkout pill, recorded + unit price,
/// 2×2 attributes), append-only trust notice, and the routes out to Item
/// Price History / Inventory.
///
/// J-19 verified (2026-12-08): the B6 design explicitly carries **no edit
/// or delete affordances** ("immutable append-only record") — nothing is
/// removed here, the surface is new.
class RecordDetailsScreen extends ConsumerWidget {
  const RecordDetailsScreen({super.key, required this.historyId});

  final String historyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final spacesAsync = ref.watch(spacesProvider);
    final spaces = spacesAsync.value ?? const <Space>[];
    final stored = ref.watch(lastActiveSpaceIdProvider).value ?? '';
    final spaceId = spaces.isEmpty ? '' : resolveActiveSpaceId(spaces, stored);
    // One currency per Space (FRD NFR) — resolved once, passed down.
    final space = spaces.isEmpty
        ? null
        : spaces.firstWhere((s) => s.id == spaceId, orElse: () => spaces.first);

    // One snapshot serves the lookup (J-19: single read, no refetches).
    final historyAsync = ref.watch(historyProvider(spaceId));
    final items =
        ref.watch(itemsProvider(spaceId)).value ?? const <InventoryItem>[];
    final members = ref.watch(spaceMembersProvider(spaceId)).value;
    final categories =
        ref.watch(categoriesProvider(spaceId)).value ?? const <Category>[];

    return Scaffold(
      body: SafeArea(
        child: spacesAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text(l10n.loadFailed('$e'))),
          data: (_) => historyAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) =>
                Center(child: Text(l10n.loadFailedHistory('$e'))),
            data: (records) {
              PurchaseRecord? record;
              for (final r in records) {
                if (r.historyId == historyId) {
                  record = r;
                  break;
                }
              }
              if (record == null) {
                return EmptyLedger(
                  art: const CornerArt(),
                  title: l10n.recordNotFoundTitle,
                  body: l10n.recordNotFoundBody,
                  action: PillButton(
                    l10n.goBackHistory,
                    onPressed: () => context.go(AppRoutes.history),
                  ),
                );
              }
              return _RecordBody(
                record: record,
                item: _findItem(items, record.itemId),
                memberLabel: _memberLabel(members, record.purchasedBy),
                categories: categories,
                currency: space?.currency ?? '—',
              );
            },
          ),
        ),
      ),
    );
  }

  static InventoryItem? _findItem(List<InventoryItem> items, String itemId) {
    for (final i in items) {
      if (i.itemId == itemId) return i;
    }
    return null;
  }

  static String _memberLabel(List<SpaceMember>? members, String? userId) {
    if (userId == null || userId.isEmpty) return '—';
    for (final m in members ?? const <SpaceMember>[]) {
      if (m.userId == userId) {
        return m.displayName?.isNotEmpty == true
            ? m.displayName!
            : (m.email ?? userId);
      }
    }
    return userId;
  }
}

class _RecordBody extends StatelessWidget {
  const _RecordBody({
    required this.record,
    required this.item,
    required this.memberLabel,
    required this.categories,
    required this.currency,
  });

  final PurchaseRecord record;
  final InventoryItem? item;
  final String memberLabel;
  final List<Category> categories;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);

    final itemName = item?.name ?? l10n.itemNameFallback;
    final qtyText =
        '${formatQuantity(record.quantity)}${record.unit != null ? ' ${record.unit}' : ''}';
    final qty = record.quantity;
    final unitPrice = qty > 0 ? record.price / qty : record.price;
    final unitPriceText = record.unit == null
        ? formatMoneyDigits(unitPrice)
        : '${formatMoneyDigits(unitPrice)} / ${record.unit}';

    return Column(
      children: [
        // Contextual header: back circle + title + Immutable badge
        // (no edit/delete — immutable append-only record).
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
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: () => context.pop(),
              ),
              const SizedBox(width: AppTheme.gutterSm),
              Expanded(
                child: Text(
                  l10n.purchaseDetails,
                  style: theme.textTheme.titleLarge,
                ),
              ),
              _NeutralPill(label: l10n.immutableBadge, icon: Icons.lock),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppTheme.pageMargin,
              AppTheme.gutterMd,
              AppTheme.pageMargin,
              AppTheme.gutterLg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppTheme.gutterMd,
              children: [
                // Primary purchase summary card.
                LedgerCard(
                  padding: const EdgeInsets.all(AppTheme.gutterLg),
                  spacing: AppTheme.gutterMd,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 6,
                            children: [
                              _NeutralPill(
                                label: categoryLabel(
                                  categories,
                                  item?.categoryId,
                                ),
                              ),
                              Text(
                                itemName,
                                style: theme.textTheme.headlineLarge,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppTheme.gutterSm),
                        StatusBadge(l10n.checkoutPill),
                      ],
                    ),
                    // Recorded price block.
                    Container(
                      padding: const EdgeInsets.all(AppTheme.gutterMd),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.actualRecordedPrice,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                                Directionality(
                                  textDirection: TextDirection.ltr,
                                  child: Text(
                                    formatMoney(record.price, currency, locale),
                                    style: AppTheme.tabular(
                                      theme.textTheme.displayMedium,
                                    ).copyWith(color: scheme.primary),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppTheme.gutterSm),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                l10n.unitPrice,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                              Directionality(
                                textDirection: TextDirection.ltr,
                                child: Text(
                                  unitPriceText,
                                  style: AppTheme.tabular(
                                    AppTheme.monoMdOf(context),
                                  ).copyWith(color: scheme.onSurface),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Container(height: 1, color: scheme.outlineVariant),
                    // Record attributes (2×2, constraint-driven — D-012).
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final cellW =
                            (constraints.maxWidth - AppTheme.gutterSm) / 2;
                        return Wrap(
                          spacing: AppTheme.gutterSm,
                          runSpacing: AppTheme.gutterMd,
                          children: [
                            _Attribute(
                              width: cellW,
                              label: l10n.purchaseDate,
                              value: formatDate(record.purchasedAt, locale),
                              mono: true,
                            ),
                            _Attribute(
                              width: cellW,
                              label: l10n.quantityBought,
                              value: qtyText,
                              mono: true,
                              pinLtr: true,
                            ),
                            _Attribute(
                              width: cellW,
                              label: l10n.currencyAtCheckout,
                              value: currency,
                              mono: true,
                              pinLtr: true,
                            ),
                            _Attribute(
                              width: cellW,
                              label: l10n.recordedBy,
                              value: memberLabel,
                              mono: false,
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
                // Append-only trust notice.
                Container(
                  padding: const EdgeInsets.all(AppTheme.gutterMd),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.verified_user,
                        size: 18,
                        color: scheme.primary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          l10n.recordImmutableNotice,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Direct navigation to Item Price History (J-18).
                SizedBox(
                  width: double.infinity,
                  child: PillButton(
                    l10n.viewPriceHistory,
                    icon: Icons.show_chart,
                    onPressed: () =>
                        context.push(AppRoutes.historyPriceItem(record.itemId)),
                  ),
                ),
              ],
            ),
          ),
        ),
        // Open-in-inventory link (interim → ItemDetails, J-6).
        Padding(
          padding: const EdgeInsets.only(
            left: AppTheme.pageMargin,
            right: AppTheme.pageMargin,
            bottom: AppTheme.gutterLg,
          ),
          child: Center(
            child: TextButton(
              onPressed: () => context.go(AppRoutes.inventory),
              child: Text(
                l10n.openInInventory(item?.name ?? ''),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.primary,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Quiet surface pill (category / Immutable) — B6 label-sm chips on the
/// record card (`bg-surface-container-low`, optional 14px glyph).
class _NeutralPill extends StatelessWidget {
  const _NeutralPill({required this.label, this.icon});

  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: scheme.onSurfaceVariant),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// One label/value cell of the 2×2 record-attributes grid (design:
/// body-sm label over mono-md value; [pinLtr] for qty/currency values
/// that must not mirror in RTL).
class _Attribute extends StatelessWidget {
  const _Attribute({
    required this.width,
    required this.label,
    required this.value,
    required this.mono,
    this.pinLtr = false,
  });

  final double width;
  final String label;
  final String value;
  final bool mono;
  final bool pinLtr;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final valueStyle = mono
        ? AppTheme.tabular(
            AppTheme.monoMdOf(context),
          ).copyWith(color: scheme.onSurface)
        : theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
            color: scheme.onSurface,
          );
    final text = Text(
      value,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: valueStyle,
    );
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          pinLtr
              ? Directionality(textDirection: TextDirection.ltr, child: text)
              : text,
        ],
      ),
    );
  }
}
