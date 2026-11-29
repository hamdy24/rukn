/// Stock status (FR-INV-01).
enum StockStatus {
  inStock('IN_STOCK'),
  lowStock('LOW_STOCK'),
  outOfStock('OUT_OF_STOCK');

  const StockStatus(this.value);
  final String value;

  static StockStatus fromValue(String v) => values.firstWhere(
        (s) => s.value == v,
        orElse: () => inStock,
      );
}

/// Buy priority (FR-INV-01).
enum Priority {
  urgent('URGENT'),
  essential('ESSENTIAL'),
  optional('OPTIONAL');

  const Priority(this.value);
  final String value;

  static Priority fromValue(String v) => values.firstWhere(
        (p) => p.value == v,
        orElse: () => essential,
      );
}

/// Household inventory item — field set per FR-INV-01.
class InventoryItem {
  const InventoryItem({
    required this.itemId,
    required this.spaceId,
    required this.name,
    this.categoryId,
    required this.stockStatus,
    required this.priority,
    this.remainingQuantity,
    this.remainingUnit,
    this.neededQuantity,
    this.neededUnit,
    this.lastPurchasedPrice,
    this.lastPurchasedQuantity,
    this.lastPurchasedUnit,
    this.lastPurchasedDate,
    this.notes,
    this.updatedBy,
    this.updatedAt,
  });

  final String itemId;
  final String spaceId;
  final String name;
  final String? categoryId;
  final StockStatus stockStatus;
  final Priority priority;
  final num? remainingQuantity;
  final String? remainingUnit;
  final num? neededQuantity;
  final String? neededUnit;
  final num? lastPurchasedPrice;
  final num? lastPurchasedQuantity;
  final String? lastPurchasedUnit;
  final DateTime? lastPurchasedDate;
  final String? notes;
  final String? updatedBy;
  final DateTime? updatedAt;

  /// 1-tap toggle cycle (FR-INV-03).
  InventoryItem get nextStatus => copyWith(
        stockStatus: switch (stockStatus) {
          StockStatus.inStock => StockStatus.lowStock,
          StockStatus.lowStock => StockStatus.outOfStock,
          StockStatus.outOfStock => StockStatus.inStock,
        },
      );

  /// Needed on the shopping list (FR-SHP-01).
  bool get isNeeded =>
      stockStatus == StockStatus.lowStock ||
      stockStatus == StockStatus.outOfStock;

  InventoryItem copyWith({
    String? name,
    String? categoryId,
    StockStatus? stockStatus,
    Priority? priority,
    num? remainingQuantity,
    String? remainingUnit,
    num? neededQuantity,
    String? neededUnit,
    num? lastPurchasedPrice,
    num? lastPurchasedQuantity,
    String? lastPurchasedUnit,
    DateTime? lastPurchasedDate,
    String? notes,
  }) =>
      InventoryItem(
        itemId: itemId,
        spaceId: spaceId,
        name: name ?? this.name,
        categoryId: categoryId ?? this.categoryId,
        stockStatus: stockStatus ?? this.stockStatus,
        priority: priority ?? this.priority,
        remainingQuantity: remainingQuantity ?? this.remainingQuantity,
        remainingUnit: remainingUnit ?? this.remainingUnit,
        neededQuantity: neededQuantity ?? this.neededQuantity,
        neededUnit: neededUnit ?? this.neededUnit,
        lastPurchasedPrice: lastPurchasedPrice ?? this.lastPurchasedPrice,
        lastPurchasedQuantity:
            lastPurchasedQuantity ?? this.lastPurchasedQuantity,
        lastPurchasedUnit: lastPurchasedUnit ?? this.lastPurchasedUnit,
        lastPurchasedDate: lastPurchasedDate ?? this.lastPurchasedDate,
        notes: notes ?? this.notes,
        updatedBy: updatedBy,
        updatedAt: updatedAt,
      );

  factory InventoryItem.fromMap(Map<String, dynamic> m) => InventoryItem(
        itemId: m['item_id'] as String,
        spaceId: m['space_id'] as String,
        name: m['name'] as String,
        categoryId: m['category_id'] as String?,
        stockStatus: StockStatus.fromValue(m['stock_status'] as String),
        priority: Priority.fromValue(m['priority'] as String),
        remainingQuantity: m['remaining_quantity'] as num?,
        remainingUnit: m['remaining_unit'] as String?,
        neededQuantity: m['needed_quantity'] as num?,
        neededUnit: m['needed_unit'] as String?,
        lastPurchasedPrice: m['last_purchased_price'] as num?,
        lastPurchasedQuantity: m['last_purchased_quantity'] as num?,
        lastPurchasedUnit: m['last_purchased_unit'] as String?,
        lastPurchasedDate: m['last_purchased_date'] == null
            ? null
            : DateTime.parse(m['last_purchased_date'] as String),
        notes: m['notes'] as String?,
        updatedBy: m['updated_by'] as String?,
        updatedAt: m['updated_at'] == null
            ? null
            : DateTime.parse(m['updated_at'] as String),
      );

  Map<String, dynamic> toMap() => {
        'item_id': itemId,
        'space_id': spaceId,
        'name': name,
        'category_id': categoryId,
        'stock_status': stockStatus.value,
        'priority': priority.value,
        'remaining_quantity': remainingQuantity,
        'remaining_unit': remainingUnit,
        'needed_quantity': neededQuantity,
        'needed_unit': neededUnit,
        'last_purchased_price': lastPurchasedPrice,
        'last_purchased_quantity': lastPurchasedQuantity,
        'last_purchased_unit': lastPurchasedUnit,
        'last_purchased_date': lastPurchasedDate?.toIso8601String(),
        'notes': notes,
        'updated_by': updatedBy,
      };
}
