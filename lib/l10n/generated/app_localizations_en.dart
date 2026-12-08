// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Rukn';

  @override
  String get homePlaceholder =>
      'App shell is ready — feature screens arrive in the next milestones.';

  @override
  String get languageToggle => 'العربية';

  @override
  String get walkSkip => 'Skip';

  @override
  String get walkNext => 'Next';

  @override
  String get walkOpenHome => 'Open my home';

  @override
  String get walk1Title => 'Your home’s corner';

  @override
  String get walk1Body =>
      'Rukn keeps what you have, what you need, and what it cost — one ledger both of you trust.';

  @override
  String get walk2Title => 'The list writes itself';

  @override
  String get walk2Body =>
      'Anything out of stock or running low lands on the shopping list by itself. No negotiating over chat.';

  @override
  String get walk3Title => 'The ledger never forgets';

  @override
  String get walk3Body =>
      'Every checkout records the real price you paid — totals build from what you actually paid.';

  @override
  String get walk4Title => 'Share the corner';

  @override
  String get walk4Body =>
      'Send your invite code. Your partner joins and both of you shop from the same list. Free, forever.';

  @override
  String get demoInventory => 'Inventory';

  @override
  String get demoShoppingDerived => 'Shopping — derived';

  @override
  String get demoBread => 'Bread';

  @override
  String get demoMilk => 'Milk';

  @override
  String get demoDetergent => 'Detergent';

  @override
  String get demoChartCaption => 'Milk — last 5 checkouts';

  @override
  String get demoThisMonth => 'This month';

  @override
  String get demoInviteCode => 'INVITE CODE';

  @override
  String get demoPartnerJoins => 'Your partner joins with this code';

  @override
  String get stampIn => 'IN';

  @override
  String get stampLow => 'LOW';

  @override
  String get stampOut => 'OUT';

  @override
  String get stampAllIn => 'ALL IN';

  @override
  String get priorityUrgent => 'URGENT';

  @override
  String get priorityEssential => 'ESSENTIAL';

  @override
  String get priorityOptional => 'OPTIONAL';

  @override
  String get neededNow => 'Needed now';

  @override
  String get hintNeeded =>
      'Mark something OUT or LOW in Inventory and it appears here — and on Shopping — automatically.';

  @override
  String get hintDismiss => 'Dismiss';

  @override
  String get fullyStocked => 'Fully stocked — nothing needed right now.';

  @override
  String seeAllInShopping(int count) {
    return 'See all $count in Shopping';
  }

  @override
  String get addAnItem => 'Add an item';

  @override
  String get basketTotal => 'Basket total';

  @override
  String get estimatedBasketTotal => 'Estimated basket total';

  @override
  String get emptyCornerTitle => 'Your corner is empty';

  @override
  String get emptyCornerBody =>
      'Create your home’s space or join your partner’s with an invite code — the list and the ledger start from there.';

  @override
  String get createOrJoinSpace => 'Create or join a space';

  @override
  String get aroundTheHome => 'Around the home';

  @override
  String get spacesTitle => 'Spaces';

  @override
  String get spacesSubtitle => 'Switch, create, or join a shared space';

  @override
  String get activityTitle => 'Activity';

  @override
  String get activitySubtitle => 'Everyone’s changes and alerts';

  @override
  String get replayTitle => 'Replay intro';

  @override
  String get replaySubtitle => 'See how Rukn works again';

  @override
  String get moreOptions => 'More options';

  @override
  String get signOut => 'Sign out';

  @override
  String get navHome => 'Home';

  @override
  String get navInventory => 'Inventory';

  @override
  String get navShopping => 'Shopping';

  @override
  String get navHistory => 'History';

  @override
  String shoppingLastPrice(String price) {
    return 'last $price';
  }

  @override
  String get synced => 'Synced';

  @override
  String syncQueued(int count) {
    return '$count Queued';
  }

  @override
  String get derivedFromLowOut => 'Derived from Low & Out of Stock';

  @override
  String itemsReadyForShopping(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items ready for Shopping',
      one: '$count item ready for Shopping',
    );
    return '$_temp0';
  }

  @override
  String get openList => 'Open List';

  @override
  String get recentlyUpdated => 'Recently Updated';

  @override
  String viewAllCount(int count) {
    return 'View all ($count)';
  }

  @override
  String get householdUpdates => 'Household Updates';

  @override
  String get statInStock => 'In Stock';

  @override
  String get statLowStock => 'Low Stock';

  @override
  String get statOutOfStock => 'Out of Stock';

  @override
  String get badgeInStock => 'IN STOCK';

  @override
  String get badgeLowStock => 'LOW STOCK';

  @override
  String get badgeOutOfStock => 'OUT OF STOCK';

  @override
  String membersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '$count member',
    );
    return '$_temp0';
  }

  @override
  String get timeAgoJustNow => 'Just now';

  @override
  String timeAgoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '$count minute ago',
    );
    return '$_temp0';
  }

  @override
  String timeAgoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '$count hour ago',
    );
    return '$_temp0';
  }

  @override
  String timeAgoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: 'Yesterday',
    );
    return '$_temp0';
  }

  @override
  String remainingLeft(String qty) {
    return '$qty left';
  }
}
