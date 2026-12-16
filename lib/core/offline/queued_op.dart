import '../../features/inventory/inventory_item.dart';
import '../supabase/supabase_schema.dart';

/// Wire-format keys of a queued op (PR #2 review): the JSON stored in the
/// queue stays a map at the serialization boundary only — the typed model
/// below is what the app passes around.
const _kTagKey = 'op';
const _kEnqueuedAtKey = 'at';
const _kCheckoutTag = 'checkout';
const _kToggleTag = 'toggle';

/// One queued offline mutation (NFR-01) — typed instead of a raw
/// `Map<String, dynamic>` (PR #2 review). [QueuedOp.fromJson] is the
/// mapper from the stored JSON, [toJson] the one back.
sealed class QueuedOp {
  const QueuedOp({required this.enqueuedAt});

  /// When the mutation was queued (kept for diagnostics).
  final DateTime enqueuedAt;

  Map<String, dynamic> toJson();

  factory QueuedOp.fromJson(Map<String, dynamic> json) =>
      switch (json[_kTagKey]) {
        _kCheckoutTag => CheckoutQueuedOp(
          itemId: json[kColItemId] as String,
          spaceId: json[kColSpaceId] as String,
          name: json[kColName] as String? ?? '',
          unit: json[kColUnit] as String?,
          price: json[kColPrice] as num,
          quantity: json[kColQuantity] as num,
          enqueuedAt: DateTime.parse(json[_kEnqueuedAtKey] as String),
        ),
        _kToggleTag => ToggleQueuedOp(
          itemId: json[kColItemId] as String,
          stockStatus: StockStatus.fromValue(json[kColStockStatus] as String),
          enqueuedAt: DateTime.parse(json[_kEnqueuedAtKey] as String),
        ),
        _ => throw StateError('Unknown queued op: ${json[_kTagKey]}'),
      };
}

/// A checkout that failed offline (FR-SHP-04 replay).
final class CheckoutQueuedOp extends QueuedOp {
  const CheckoutQueuedOp({
    required this.itemId,
    required this.spaceId,
    required this.name,
    required this.price,
    required this.quantity,
    required super.enqueuedAt,
    this.unit,
  });

  final String itemId;
  final String spaceId;
  final String name;
  final String? unit;
  final num price;
  final num quantity;

  @override
  Map<String, dynamic> toJson() => {
    _kTagKey: _kCheckoutTag,
    kColItemId: itemId,
    kColSpaceId: spaceId,
    kColName: name,
    kColUnit: unit,
    kColPrice: price,
    kColQuantity: quantity,
    _kEnqueuedAtKey: enqueuedAt.toIso8601String(),
  };
}

/// A 1-tap status toggle that failed offline (FR-INV-03 replay).
final class ToggleQueuedOp extends QueuedOp {
  const ToggleQueuedOp({
    required this.itemId,
    required this.stockStatus,
    required super.enqueuedAt,
  });

  final String itemId;
  final StockStatus stockStatus;

  @override
  Map<String, dynamic> toJson() => {
    _kTagKey: _kToggleTag,
    kColItemId: itemId,
    kColStockStatus: stockStatus.value,
    _kEnqueuedAtKey: enqueuedAt.toIso8601String(),
  };
}
