import '../../core/supabase/supabase_schema.dart';

/// One immutable purchase record (FR-HIS-01).
///
/// Lives in its own file so both the repository and its remote source can
/// depend on it without an import cycle (PR #2 review, clean architecture).
class PurchaseRecord {
  const PurchaseRecord({
    required this.historyId,
    required this.itemId,
    required this.spaceId,
    required this.price,
    required this.quantity,
    required this.purchasedBy,
    required this.purchasedAt,
    this.unit,
  });

  final String historyId;
  final String itemId;
  final String spaceId;
  final num price;
  final num quantity;
  final String? unit;
  final String? purchasedBy;
  final DateTime purchasedAt;

  factory PurchaseRecord.fromMap(Map<String, dynamic> m) => PurchaseRecord(
    historyId: m[kColHistoryId] as String,
    itemId: m[kColItemId] as String,
    spaceId: m[kColSpaceId] as String,
    price: m[kColPrice] as num,
    quantity: m[kColQuantity] as num,
    unit: m[kColUnit] as String?,
    purchasedBy: m[kColPurchasedBy] as String?,
    purchasedAt: DateTime.parse(m[kColPurchasedAt] as String),
  );
}
