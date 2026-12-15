/// The single source of truth for every route path in the app.
///
/// Magic-string rule (PR #1 review): navigation never spells a path
/// literal. `context.go` / `context.push`, the router's `path:`
/// declarations, redirect guards and test navigation all read from here.
/// Pattern constants (with `:param` placeholders) declare routes, the
/// `*()` methods build concrete paths with a passed parameter.
abstract final class AppRoutes {
  AppRoutes._();

  // Path parameter names — each identifier appears once here, in both the
  // route pattern and the `state.pathParameters[...]` lookup.
  static const spaceIdParam = 'spaceId';
  static const historyIdParam = 'historyId';
  static const itemIdParam = 'itemId';

  // Shell + top-level surfaces.
  static const home = '/';
  static const welcome = '/welcome';
  static const auth = '/auth';
  static const inventory = '/inventory';
  static const shopping = '/shopping';
  static const history = '/history';
  static const activity = '/activity';

  // Spaces (B3).
  static const spaces = '/spaces';
  static const spacesCreate = '/spaces/create';
  static const spacesJoin = '/spaces/join';
  static const spaceDetailsPattern = '/spaces/details/:$spaceIdParam';
  static const spaceEditPattern =
      '/spaces/details/:$spaceIdParam/edit';
  static const spaceInvitePattern =
      '/spaces/details/:$spaceIdParam/invite';
  static const spaceMembershipPattern =
      '/spaces/details/:$spaceIdParam/membership';

  static String spaceDetails(String spaceId) => '/spaces/details/$spaceId';

  static String spaceEdit(String spaceId) =>
      '/spaces/details/$spaceId/edit';

  static String spaceInvite(String spaceId) =>
      '/spaces/details/$spaceId/invite';

  static String spaceMembership(String spaceId) =>
      '/spaces/details/$spaceId/membership';

  // History detail surfaces (B6).
  static const historyRecordPattern = '/history/record/:$historyIdParam';
  static const historyPrice = '/history/price';
  static const historyPriceItemPattern = '/history/price/:$itemIdParam';

  static String historyRecord(String historyId) =>
      '/history/record/$historyId';

  static String historyPriceItem(String itemId) => '/history/price/$itemId';

  // Inventory sub-surfaces (B4) — pushed over the shell, no dock.
  static const inventoryAdd = '/inventory/add';
  static const inventoryCategories = '/inventory/categories';
  static const inventoryItemPattern = '/inventory/item/:$itemIdParam';
  static const inventoryItemEditPattern =
      '/inventory/item/:$itemIdParam/edit';

  static String inventoryItem(String itemId) => '/inventory/item/$itemId';

  static String inventoryItemEdit(String itemId) =>
      '/inventory/item/$itemId/edit';

  // Notifications prefs (B7) — pushed over the shell.
  static const notifications = '/notifications';

  // Settings family (B8) — gear surface with nested profile/language.
  static const settings = '/settings';
  static const settingsProfile = '/settings/profile';
  static const settingsProfileEdit = '/settings/profile/edit';
  static const settingsLanguage = '/settings/language';
}
