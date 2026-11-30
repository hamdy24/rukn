import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../inventory/inventory_providers.dart';
import '../spaces/spaces_providers.dart';
import '../shopping/shopping_providers.dart';
import '../../core/utils/currency.dart';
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
    final activeSpaceId = ref.watch(lastActiveSpaceIdProvider).value ?? '';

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
          if (spaces.isEmpty) return const Center(child: Text('No spaces yet.'));
          final spaceId =
              activeSpaceId.isEmpty ? spaces.first.id : activeSpaceId;
          final space = spaces.firstWhere(
            (s) => s.id == spaceId,
            orElse: () => spaces.first,
          );
          return _HistoryBody(
            spaceId: spaceId,
            range: _range,
            currency: space.currency,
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
  });

  final String spaceId;
  final DateTimeRange range;
  final String currency;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
          return const Center(child: Text('No purchases in this period.'));
        }

        final total = records.fold<num>(0, (sum, r) => sum + r.price);
        final itemName = {for (final i in items) i.itemId: i.name};

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                Text('Total spent',
                    style: Theme.of(context).textTheme.titleMedium),
                const Spacer(),
                Text(
                  formatMoney(total, currency, Localizations.localeOf(context)),
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final r in records)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(itemName[r.itemId] ?? 'Item'),
                subtitle: Text(
                  '${r.quantity} × ${r.price}  ·  '
                  '${r.purchasedAt.toLocal().toString().substring(0, 16)}',
                ),
                trailing: Text(
                  formatMoney(r.price, currency, Localizations.localeOf(context)),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
          ],
        );
      },
    );
  }
}
