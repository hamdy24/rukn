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
    historyId: m['history_id'] as String,
    itemId: m['item_id'] as String,
    spaceId: m['space_id'] as String,
    price: m['price'] as num,
    quantity: m['quantity'] as num,
    unit: m['unit'] as String?,
    purchasedBy: m['purchased_by'] as String?,
    purchasedAt: DateTime.parse(m['purchased_at'] as String),
  );
}
