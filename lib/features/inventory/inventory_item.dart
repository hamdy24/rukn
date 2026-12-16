import '../../core/supabase/supabase_schema.dart';

/// Stock status (FR-INV-01).
enum StockStatus {
  inStock('IN_STOCK'),
  lowStock('LOW_STOCK'),
  outOfStock('OUT_OF_STOCK');

  const StockStatus(this.value);
  final String value;

  static StockStatus fromValue(String v) =>
      values.firstWhere((s) => s.value == v, orElse: () => inStock);
}

/// Buy priority (FR-INV-01).
enum Priority {
  urgent('URGENT'),
  essential('ESSENTIAL'),
  optional('OPTIONAL');

  const Priority(this.value);
  final String value;

  static Priority fromValue(String v) =>
      values.firstWhere((p) => p.value == v, orElse: () => essential);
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
  }) => InventoryItem(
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
    lastPurchasedQuantity: lastPurchasedQuantity ?? this.lastPurchasedQuantity,
    lastPurchasedUnit: lastPurchasedUnit ?? this.lastPurchasedUnit,
    lastPurchasedDate: lastPurchasedDate ?? this.lastPurchasedDate,
    notes: notes ?? this.notes,
    updatedBy: updatedBy,
    updatedAt: updatedAt,
  );

  factory InventoryItem.fromMap(Map<String, dynamic> m) => InventoryItem(
    itemId: m[kColItemId] as String,
    spaceId: m[kColSpaceId] as String,
    name: m[kColName] as String,
    categoryId: m[kColCategoryId] as String?,
    stockStatus: StockStatus.fromValue(m[kColStockStatus] as String),
    priority: Priority.fromValue(m[kColPriority] as String),
    remainingQuantity: m[kColRemainingQuantity] as num?,
    remainingUnit: m[kColRemainingUnit] as String?,
    neededQuantity: m[kColNeededQuantity] as num?,
    neededUnit: m[kColNeededUnit] as String?,
    lastPurchasedPrice: m[kColLastPurchasedPrice] as num?,
    lastPurchasedQuantity: m[kColLastPurchasedQuantity] as num?,
    lastPurchasedUnit: m[kColLastPurchasedUnit] as String?,
    lastPurchasedDate: m[kColLastPurchasedDate] == null
        ? null
        : DateTime.parse(m[kColLastPurchasedDate] as String),
    notes: m[kColNotes] as String?,
    updatedBy: m[kColUpdatedBy] as String?,
    updatedAt: m[kColUpdatedAt] == null
        ? null
        : DateTime.parse(m[kColUpdatedAt] as String),
  );

  Map<String, dynamic> toMap() => {
    kColItemId: itemId,
    kColSpaceId: spaceId,
    kColName: name,
    kColCategoryId: categoryId,
    kColStockStatus: stockStatus.value,
    kColPriority: priority.value,
    kColRemainingQuantity: remainingQuantity,
    kColRemainingUnit: remainingUnit,
    kColNeededQuantity: neededQuantity,
    kColNeededUnit: neededUnit,
    kColLastPurchasedPrice: lastPurchasedPrice,
    kColLastPurchasedQuantity: lastPurchasedQuantity,
    kColLastPurchasedUnit: lastPurchasedUnit,
    kColLastPurchasedDate: lastPurchasedDate?.toIso8601String(),
    kColNotes: notes,
    kColUpdatedBy: updatedBy,
  };
}
