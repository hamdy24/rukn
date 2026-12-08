import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../inventory/inventory_providers.dart';
import '../spaces/spaces_providers.dart';
import '../shopping/shopping_providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/currency.dart';
import '../../core/widgets/ledger_art.dart';
import '../../core/widgets/mistara.dart';
import '../../core/widgets/nav_dock.dart';
import 'history_repository.dart';

/// Spending + price history views (FR-HIS-01/02).
class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  /// Current month by default (FR-HIS-02 example filter).
  DateTimeRange _range = _defaultRange();

  static DateTimeRange _defaultRange() {
    final now = DateTime.now();
    return DateTimeRange(
      start: DateTime(now.year, now.month, 1),
      end: now,
    );
  }

  Future<void> _pickRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _range,
    );
    if (picked != null && mounted) setState(() => _range = picked);
  }

  @override
  Widget build(BuildContext context) {
    final spacesAsync = ref.watch(spacesProvider);
    final storedSpaceId = ref.watch(lastActiveSpaceIdProvider).value ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        actions: [
          TextButton.icon(
            onPressed: _pickRange,
            icon: const Icon(Icons.date_range),
            label: Text(
              '${_range.start.year}-${_range.start.month} → '
              '${_range.end.year}-${_range.end.month}',
            ),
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
              body: 'The ledger lives inside a space — create your '
                  'corner or join your partner\u2019s first.',
              action: FilledButton(
                onPressed: () => context.push('/spaces'),
                child: const Text('Open spaces'),
              ),
            );
          }
          final spaceId =
              resolveActiveSpaceId(spaces, storedSpaceId);
          final space = spaces.firstWhere(
            (s) => s.id == spaceId,
            orElse: () => spaces.first,
          );
          return _HistoryBody(
            spaceId: spaceId,
            range: _range,
            currency: space.currency,
            onPickRange: _pickRange,
          );
        },
      ),
    );
  }
}

class _HistoryBody extends ConsumerWidget {
  const _HistoryBody({
    required this.spaceId,
    required this.range,
    required this.currency,
    required this.onPickRange,
  });

  final String spaceId;
  final DateTimeRange range;
  final String currency;
  final VoidCallback onPickRange;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final itemsAsync = ref.watch(itemsProvider(spaceId));
    final items = itemsAsync.value ?? const [];

    return FutureBuilder<List<PurchaseRecord>>(
      future: ref.read(historyRepositoryProvider).historyForSpace(
            spaceId,
            from: range.start,
            to: range.end.add(const Duration(days: 1)),
          ),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Could not load history: ${snapshot.error}'));
        }
        final records = snapshot.data ?? const <PurchaseRecord>[];
        if (records.isEmpty) {
          return EmptyLedger(
            art: const ReceiptArt(),
            title: 'No purchases in this period',
            body: 'Every checkout writes an immutable line here — the '
                'price timeline your estimates are built on. Change the '
                'dates or go shopping once.',
            action: FilledButton(
              onPressed: onPickRange,
              child: const Text('Pick dates'),
            ),
          );
        }

        final total = records.fold<num>(0, (sum, r) => sum + r.price);
        final itemName = {for (final i in items) i.itemId: i.name};

        return ListView(
          // Dock clearance (design page `pb-24`): last row ends above the
          // floating pill, scaling with the system inset.
          padding: EdgeInsets.only(bottom: NavDock.clearanceOf(context)),
          children: [
            SectionHeading(
              'Total spent',
              first: true,
              trailing: Text(
                formatMoney(total, currency, Localizations.localeOf(context)),
                style: AppTheme.tabular(theme.textTheme.titleLarge).copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            for (final r in records)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: theme.colorScheme.outline),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            itemName[r.itemId] ?? 'Item',
                            style: theme.textTheme.bodyLarge,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${r.quantity} × ${r.price}  ·  '
                            '${r.purchasedAt.toLocal().toString().substring(0, 16)}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      formatMoney(
                          r.price, currency, Localizations.localeOf(context)),
                      style: AppTheme.tabular(theme.textTheme.titleMedium)
                          .copyWith(
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
