/// The single source of truth for every route path and route name in the
/// app.
///
/// Magic-string rule (PR #1 / PR #2 review): navigation never spells a
/// path or a name literal. `context.go` / `context.push`, the router's
/// `path:` and `name:` declarations, redirect guards and test navigation
/// all read from here. Pattern constants (with `:param` placeholders)
/// declare routes, the `*()` methods build concrete paths with a passed
/// parameter, and the `*Name` constants back the router's route names.
abstract final class AppRoutes {
  AppRoutes._();

  // Path parameter names — each identifier appears once here, in both the
  // route pattern and the `state.pathParameters[...]` lookup.
  static const spaceIdParam = 'spaceId';
  static const historyIdParam = 'historyId';
  static const itemIdParam = 'itemId';

  // Route names — the router's `name:` fields read from here so a renamed
  // route can't drift between its path and its name.
  static const welcomeName = 'welcome';
  static const homeName = 'home';
  static const inventoryName = 'inventory';
  static const shoppingName = 'shopping';
  static const historyName = 'history';
  static const authName = 'auth';
  static const spacesName = 'spaces';
  static const spacesCreateName = 'spaces-create';
  static const spacesJoinName = 'spaces-join';
  static const spaceDetailsName = 'space-details';
  static const spaceEditName = 'space-edit';
  static const spaceInviteName = 'space-invite';
  static const spaceMembershipName = 'space-membership';
  static const activityName = 'activity';
  static const historyRecordName = 'history-record';
  static const historyPriceName = 'history-price';
  static const historyPriceItemName = 'history-price-item';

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
  static const spaceEditPattern = '/spaces/details/:$spaceIdParam/edit';
  static const spaceInvitePattern = '/spaces/details/:$spaceIdParam/invite';
  static const spaceMembershipPattern =
      '/spaces/details/:$spaceIdParam/membership';

  static String spaceDetails(String spaceId) => '/spaces/details/$spaceId';

  static String spaceEdit(String spaceId) => '/spaces/details/$spaceId/edit';

  static String spaceInvite(String spaceId) =>
      '/spaces/details/$spaceId/invite';

  static String spaceMembership(String spaceId) =>
      '/spaces/details/$spaceId/membership';

  // History detail surfaces (B6).
  static const historyRecordPattern = '/history/record/:$historyIdParam';
  static const historyPrice = '/history/price';
  static const historyPriceItemPattern = '/history/price/:$itemIdParam';

  static String historyRecord(String historyId) => '/history/record/$historyId';

  static String historyPriceItem(String itemId) => '/history/price/$itemId';
}
