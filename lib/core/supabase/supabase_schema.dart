// The one place Supabase identifiers are spelled (PR #2 review): table
// names, column names, RPC names, RPC parameter names and the keys inside
// the JSONB payload column. Queries, insert/update payloads and row
// mappers read these constants instead of string literals, so a rename or
// a typo surfaces at the analyzer and every call site stays consistent.
//
// Stored enum-style values (stock status, priority) are typed in their
// domain enums, not here.

// Tables.

const kTableSpaces = 'spaces';
const kTableSpaceMembers = 'space_members';
const kTableProfiles = 'profiles';
const kTableCategories = 'categories';
const kTableItems = 'items';
const kTablePurchaseHistory = 'purchase_history';
const kTableActivityEvents = 'activity_events';

// Columns.

const kColId = 'id';
const kColHistoryId = 'history_id';
const kColItemId = 'item_id';
const kColSpaceId = 'space_id';
const kColOwnerId = 'owner_id';
const kColInviteCode = 'invite_code';
const kColCurrency = 'currency';
const kColRole = 'role';
const kColCreatedAt = 'created_at';
const kColJoinedAt = 'joined_at';
const kColUserId = 'user_id';
const kColEmail = 'email';
const kColDisplayName = 'display_name';
const kColName = 'name';
const kColIcon = 'icon';
const kColColor = 'color';
const kColIsDefault = 'is_default';
const kColCategoryId = 'category_id';
const kColPriority = 'priority';
const kColStockStatus = 'stock_status';
const kColRemainingQuantity = 'remaining_quantity';
const kColRemainingUnit = 'remaining_unit';
const kColNeededQuantity = 'needed_quantity';
const kColNeededUnit = 'needed_unit';
const kColLastPurchasedPrice = 'last_purchased_price';
const kColLastPurchasedQuantity = 'last_purchased_quantity';
const kColLastPurchasedUnit = 'last_purchased_unit';
const kColLastPurchasedDate = 'last_purchased_date';
const kColNotes = 'notes';
const kColUpdatedBy = 'updated_by';
const kColUpdatedAt = 'updated_at';
const kColPrice = 'price';
const kColQuantity = 'quantity';
const kColUnit = 'unit';
const kColPurchasedBy = 'purchased_by';
const kColPurchasedAt = 'purchased_at';
const kColEventId = 'event_id';
const kColActorId = 'actor_id';
const kColEventType = 'event_type';
const kColPayload = 'payload';

// RPCs.

const kRpcJoinSpaceByCode = 'join_space_by_code';
const kRpcCheckoutItem = 'checkout_item';

// RPC parameters.

const kParamCode = 'p_code';
const kParamItemId = 'p_item_id';
const kParamPrice = 'p_price';
const kParamQuantity = 'p_quantity';
const kParamUnit = 'p_unit';
const kParamUpdatedStock = 'p_updated_stock';

// Keys inside the activity payload JSONB column.

const kPayloadItemName = 'item_name';
const kPayloadSpaceName = 'space_name';
