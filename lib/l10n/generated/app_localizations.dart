import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Rukn'**
  String get appTitle;

  /// No description provided for @homePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'App shell is ready — feature screens arrive in the next milestones.'**
  String get homePlaceholder;

  /// No description provided for @languageToggle.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageToggle;

  /// No description provided for @walkSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get walkSkip;

  /// No description provided for @walkNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get walkNext;

  /// No description provided for @walkOpenHome.
  ///
  /// In en, this message translates to:
  /// **'Open my home'**
  String get walkOpenHome;

  /// No description provided for @walk1Title.
  ///
  /// In en, this message translates to:
  /// **'Your home’s corner'**
  String get walk1Title;

  /// No description provided for @walk1Body.
  ///
  /// In en, this message translates to:
  /// **'Rukn keeps what you have, what you need, and what it cost — one ledger both of you trust.'**
  String get walk1Body;

  /// No description provided for @walk2Title.
  ///
  /// In en, this message translates to:
  /// **'The list writes itself'**
  String get walk2Title;

  /// No description provided for @walk2Body.
  ///
  /// In en, this message translates to:
  /// **'Anything out of stock or running low lands on the shopping list by itself. No negotiating over chat.'**
  String get walk2Body;

  /// No description provided for @walk3Title.
  ///
  /// In en, this message translates to:
  /// **'The ledger never forgets'**
  String get walk3Title;

  /// No description provided for @walk3Body.
  ///
  /// In en, this message translates to:
  /// **'Every checkout records the real price you paid — totals build from what you actually paid.'**
  String get walk3Body;

  /// No description provided for @walk4Title.
  ///
  /// In en, this message translates to:
  /// **'Share the corner'**
  String get walk4Title;

  /// No description provided for @walk4Body.
  ///
  /// In en, this message translates to:
  /// **'Send your invite code. Your partner joins and both of you shop from the same list. Free, forever.'**
  String get walk4Body;

  /// No description provided for @demoInventory.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get demoInventory;

  /// No description provided for @demoShoppingDerived.
  ///
  /// In en, this message translates to:
  /// **'Shopping — derived'**
  String get demoShoppingDerived;

  /// No description provided for @demoBread.
  ///
  /// In en, this message translates to:
  /// **'Bread'**
  String get demoBread;

  /// No description provided for @demoMilk.
  ///
  /// In en, this message translates to:
  /// **'Milk'**
  String get demoMilk;

  /// No description provided for @demoDetergent.
  ///
  /// In en, this message translates to:
  /// **'Detergent'**
  String get demoDetergent;

  /// No description provided for @demoChartCaption.
  ///
  /// In en, this message translates to:
  /// **'Milk — last 5 checkouts'**
  String get demoChartCaption;

  /// No description provided for @demoThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get demoThisMonth;

  /// No description provided for @demoInviteCode.
  ///
  /// In en, this message translates to:
  /// **'INVITE CODE'**
  String get demoInviteCode;

  /// No description provided for @demoPartnerJoins.
  ///
  /// In en, this message translates to:
  /// **'Your partner joins with this code'**
  String get demoPartnerJoins;

  /// No description provided for @stampIn.
  ///
  /// In en, this message translates to:
  /// **'IN'**
  String get stampIn;

  /// No description provided for @stampLow.
  ///
  /// In en, this message translates to:
  /// **'LOW'**
  String get stampLow;

  /// No description provided for @stampOut.
  ///
  /// In en, this message translates to:
  /// **'OUT'**
  String get stampOut;

  /// No description provided for @stampAllIn.
  ///
  /// In en, this message translates to:
  /// **'ALL IN'**
  String get stampAllIn;

  /// No description provided for @priorityUrgent.
  ///
  /// In en, this message translates to:
  /// **'URGENT'**
  String get priorityUrgent;

  /// No description provided for @priorityEssential.
  ///
  /// In en, this message translates to:
  /// **'ESSENTIAL'**
  String get priorityEssential;

  /// No description provided for @priorityOptional.
  ///
  /// In en, this message translates to:
  /// **'OPTIONAL'**
  String get priorityOptional;

  /// No description provided for @neededNow.
  ///
  /// In en, this message translates to:
  /// **'Needed now'**
  String get neededNow;

  /// No description provided for @hintNeeded.
  ///
  /// In en, this message translates to:
  /// **'Mark something OUT or LOW in Inventory and it appears here — and on Shopping — automatically.'**
  String get hintNeeded;

  /// No description provided for @hintDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get hintDismiss;

  /// No description provided for @fullyStocked.
  ///
  /// In en, this message translates to:
  /// **'Fully stocked — nothing needed right now.'**
  String get fullyStocked;

  /// Truncation row when more than 5 items are needed
  ///
  /// In en, this message translates to:
  /// **'See all {count} in Shopping'**
  String seeAllInShopping(int count);

  /// No description provided for @addAnItem.
  ///
  /// In en, this message translates to:
  /// **'Add an item'**
  String get addAnItem;

  /// No description provided for @basketTotal.
  ///
  /// In en, this message translates to:
  /// **'Basket total'**
  String get basketTotal;

  /// No description provided for @estimatedBasketTotal.
  ///
  /// In en, this message translates to:
  /// **'Estimated basket total'**
  String get estimatedBasketTotal;

  /// No description provided for @emptyCornerTitle.
  ///
  /// In en, this message translates to:
  /// **'Your corner is empty'**
  String get emptyCornerTitle;

  /// No description provided for @emptyCornerBody.
  ///
  /// In en, this message translates to:
  /// **'Create your home’s space or join your partner’s with an invite code — the list and the ledger start from there.'**
  String get emptyCornerBody;

  /// No description provided for @createOrJoinSpace.
  ///
  /// In en, this message translates to:
  /// **'Create or join a space'**
  String get createOrJoinSpace;

  /// No description provided for @aroundTheHome.
  ///
  /// In en, this message translates to:
  /// **'Around the home'**
  String get aroundTheHome;

  /// No description provided for @spacesTitle.
  ///
  /// In en, this message translates to:
  /// **'Spaces'**
  String get spacesTitle;

  /// No description provided for @spacesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Switch, create, or join a shared space'**
  String get spacesSubtitle;

  /// No description provided for @activityTitle.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get activityTitle;

  /// No description provided for @activitySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Everyone’s changes and alerts'**
  String get activitySubtitle;

  /// No description provided for @replayTitle.
  ///
  /// In en, this message translates to:
  /// **'Replay intro'**
  String get replayTitle;

  /// No description provided for @replaySubtitle.
  ///
  /// In en, this message translates to:
  /// **'See how Rukn works again'**
  String get replaySubtitle;

  /// No description provided for @moreOptions.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get moreOptions;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navInventory.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get navInventory;

  /// No description provided for @navShopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get navShopping;

  /// No description provided for @navHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get navHistory;

  /// Shopping row: last paid price
  ///
  /// In en, this message translates to:
  /// **'last {price}'**
  String shoppingLastPrice(String price);

  /// No description provided for @synced.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get synced;

  /// Sync pill when offline writes are waiting to replay
  ///
  /// In en, this message translates to:
  /// **'{count} Queued'**
  String syncQueued(int count);

  /// No description provided for @derivedFromLowOut.
  ///
  /// In en, this message translates to:
  /// **'Derived from Low & Out of Stock'**
  String get derivedFromLowOut;

  /// Market-run card line: needed items feeding the shopping list
  ///
  /// In en, this message translates to:
  /// **'{count,plural, =1{{count} item ready for Shopping} other{{count} items ready for Shopping}}'**
  String itemsReadyForShopping(int count);

  /// No description provided for @openList.
  ///
  /// In en, this message translates to:
  /// **'Open List'**
  String get openList;

  /// No description provided for @recentlyUpdated.
  ///
  /// In en, this message translates to:
  /// **'Recently Updated'**
  String get recentlyUpdated;

  /// Recently-updated section trailing link
  ///
  /// In en, this message translates to:
  /// **'View all ({count})'**
  String viewAllCount(int count);

  /// No description provided for @householdUpdates.
  ///
  /// In en, this message translates to:
  /// **'Household Updates'**
  String get householdUpdates;

  /// No description provided for @statInStock.
  ///
  /// In en, this message translates to:
  /// **'In Stock'**
  String get statInStock;

  /// No description provided for @statLowStock.
  ///
  /// In en, this message translates to:
  /// **'Low Stock'**
  String get statLowStock;

  /// No description provided for @statOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of Stock'**
  String get statOutOfStock;

  /// No description provided for @badgeInStock.
  ///
  /// In en, this message translates to:
  /// **'IN STOCK'**
  String get badgeInStock;

  /// No description provided for @badgeLowStock.
  ///
  /// In en, this message translates to:
  /// **'LOW STOCK'**
  String get badgeLowStock;

  /// No description provided for @badgeOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'OUT OF STOCK'**
  String get badgeOutOfStock;

  /// Space header subtitle: member count
  ///
  /// In en, this message translates to:
  /// **'{count,plural, =1{{count} member} other{{count} members}}'**
  String membersCount(int count);

  /// No description provided for @timeAgoJustNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get timeAgoJustNow;

  /// Household Updates relative time
  ///
  /// In en, this message translates to:
  /// **'{count,plural, =1{{count} minute ago} other{{count} minutes ago}}'**
  String timeAgoMinutes(int count);

  /// Household Updates relative time
  ///
  /// In en, this message translates to:
  /// **'{count,plural, =1{{count} hour ago} other{{count} hours ago}}'**
  String timeAgoHours(int count);

  /// Household Updates relative time
  ///
  /// In en, this message translates to:
  /// **'{count,plural, =1{Yesterday} other{{count} days ago}}'**
  String timeAgoDays(int count);

  /// Recently-updated card subtitle: remaining quantity
  ///
  /// In en, this message translates to:
  /// **'{qty} left'**
  String remainingLeft(String qty);

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'Purchase History & Spending'**
  String get historyTitle;

  /// No description provided for @appendOnly.
  ///
  /// In en, this message translates to:
  /// **'Append-only'**
  String get appendOnly;

  /// No description provided for @trends.
  ///
  /// In en, this message translates to:
  /// **'Trends'**
  String get trends;

  /// No description provided for @totalSpending.
  ///
  /// In en, this message translates to:
  /// **'Total spending'**
  String get totalSpending;

  /// No description provided for @periodAllTime.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get periodAllTime;

  /// No description provided for @periodThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get periodThisMonth;

  /// No description provided for @periodLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last month'**
  String get periodLastMonth;

  /// Spending card subtitle: purchase count · source
  ///
  /// In en, this message translates to:
  /// **'{count,plural, =1{{count} purchase · From Checkout} other{{count} purchases · From Checkout}}'**
  String purchasesFromCheckout(int count);

  /// No description provided for @immutableBadge.
  ///
  /// In en, this message translates to:
  /// **'Immutable'**
  String get immutableBadge;

  /// No description provided for @spendingEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No spending in this view'**
  String get spendingEmptyTitle;

  /// No description provided for @spendingEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Category totals and spending summaries appear once matching purchases exist.'**
  String get spendingEmptyBody;

  /// No description provided for @filterCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get filterCustom;

  /// No description provided for @filterFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get filterFrom;

  /// No description provided for @filterTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get filterTo;

  /// No description provided for @applyRange.
  ///
  /// In en, this message translates to:
  /// **'Apply Range'**
  String get applyRange;

  /// No description provided for @dateRangeError.
  ///
  /// In en, this message translates to:
  /// **'Start date must be on or before end date, and both dates are required.'**
  String get dateRangeError;

  /// No description provided for @allCategories.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get allCategories;

  /// No description provided for @recordedPurchases.
  ///
  /// In en, this message translates to:
  /// **'Recorded Purchases'**
  String get recordedPurchases;

  /// Record list header: visible record count
  ///
  /// In en, this message translates to:
  /// **'{count,plural, =1{{count} record} other{{count} records}}'**
  String recordsCount(int count);

  /// History row meta with unit
  ///
  /// In en, this message translates to:
  /// **'Qty {qty} {unit}'**
  String qtyUnit(String qty, String unit);

  /// History row meta without unit
  ///
  /// In en, this message translates to:
  /// **'Qty {qty}'**
  String qtyBare(String qty);

  /// No description provided for @noResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'No purchases match filters'**
  String get noResultsTitle;

  /// No description provided for @noResultsBody.
  ///
  /// In en, this message translates to:
  /// **'Try clearing your date range or category filter to view all recorded purchases.'**
  String get noResultsBody;

  /// No description provided for @resetFilters.
  ///
  /// In en, this message translates to:
  /// **'Reset Filters'**
  String get resetFilters;

  /// No description provided for @emptyHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'No purchases recorded yet'**
  String get emptyHistoryTitle;

  /// No description provided for @emptyHistoryBody.
  ///
  /// In en, this message translates to:
  /// **'Purchases are added here automatically when you complete items in Shopping Checkout.'**
  String get emptyHistoryBody;

  /// No description provided for @goToShoppingList.
  ///
  /// In en, this message translates to:
  /// **'Go to Shopping List'**
  String get goToShoppingList;

  /// No description provided for @purchaseDetails.
  ///
  /// In en, this message translates to:
  /// **'Purchase Details'**
  String get purchaseDetails;

  /// No description provided for @checkoutPill.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get checkoutPill;

  /// No description provided for @actualRecordedPrice.
  ///
  /// In en, this message translates to:
  /// **'Actual recorded price'**
  String get actualRecordedPrice;

  /// No description provided for @unitPrice.
  ///
  /// In en, this message translates to:
  /// **'Unit price'**
  String get unitPrice;

  /// No description provided for @purchaseDate.
  ///
  /// In en, this message translates to:
  /// **'Purchase date'**
  String get purchaseDate;

  /// No description provided for @quantityBought.
  ///
  /// In en, this message translates to:
  /// **'Quantity bought'**
  String get quantityBought;

  /// No description provided for @currencyAtCheckout.
  ///
  /// In en, this message translates to:
  /// **'Currency at checkout'**
  String get currencyAtCheckout;

  /// No description provided for @recordedBy.
  ///
  /// In en, this message translates to:
  /// **'Recorded by'**
  String get recordedBy;

  /// No description provided for @recordImmutableNotice.
  ///
  /// In en, this message translates to:
  /// **'This purchase record is append-only and cannot be edited or deleted, keeping household spending and price history accurate.'**
  String get recordImmutableNotice;

  /// No description provided for @viewPriceHistory.
  ///
  /// In en, this message translates to:
  /// **'View Item Price History'**
  String get viewPriceHistory;

  /// Record details footer link to the item
  ///
  /// In en, this message translates to:
  /// **'Open {name} in Inventory'**
  String openInInventory(String name);

  /// No description provided for @recordNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Record not found'**
  String get recordNotFoundTitle;

  /// No description provided for @recordNotFoundBody.
  ///
  /// In en, this message translates to:
  /// **'This purchase record is no longer available.'**
  String get recordNotFoundBody;

  /// No description provided for @goBackHistory.
  ///
  /// In en, this message translates to:
  /// **'Back to Purchase History'**
  String get goBackHistory;

  /// No description provided for @priceHistory.
  ///
  /// In en, this message translates to:
  /// **'Price History'**
  String get priceHistory;

  /// Price banner label with the newest purchase date
  ///
  /// In en, this message translates to:
  /// **'Latest unit price · {date}'**
  String latestUnitPrice(String date);

  /// No description provided for @lowest.
  ///
  /// In en, this message translates to:
  /// **'Lowest'**
  String get lowest;

  /// No description provided for @highest.
  ///
  /// In en, this message translates to:
  /// **'Highest'**
  String get highest;

  /// No description provided for @recordsLabel.
  ///
  /// In en, this message translates to:
  /// **'Records'**
  String get recordsLabel;

  /// Chart card title with unit
  ///
  /// In en, this message translates to:
  /// **'Price Trend ({currency} / {unit})'**
  String priceTrend(String currency, String unit);

  /// Chart card title when the item has no unit
  ///
  /// In en, this message translates to:
  /// **'Price Trend ({currency})'**
  String priceTrendBare(String currency);

  /// Chart footnote: no currency conversion
  ///
  /// In en, this message translates to:
  /// **'All points shown in original purchase currency ({currency}) without currency conversion.'**
  String chartCurrencyNote(String currency);

  /// No description provided for @recordedPrices.
  ///
  /// In en, this message translates to:
  /// **'Recorded Prices'**
  String get recordedPrices;

  /// Price history row meta
  ///
  /// In en, this message translates to:
  /// **'Qty: {qty} · Total {total}'**
  String qtyTotal(String qty, String total);

  /// No description provided for @singlePurchase.
  ///
  /// In en, this message translates to:
  /// **'Single recorded purchase'**
  String get singlePurchase;

  /// Single-purchase state line
  ///
  /// In en, this message translates to:
  /// **'Recorded on {date} (Qty {qty} · Total {total}).'**
  String recordedOn(String date, String qty, String total);

  /// No description provided for @trendNote.
  ///
  /// In en, this message translates to:
  /// **'A price trend line appears automatically once 2 or more purchases are recorded in the same currency.'**
  String get trendNote;

  /// No description provided for @noPriceHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'No price history yet'**
  String get noPriceHistoryTitle;

  /// No description provided for @noPriceHistoryBody.
  ///
  /// In en, this message translates to:
  /// **'Actual prices are recorded automatically when you check out this item from the Shopping List.'**
  String get noPriceHistoryBody;

  /// No description provided for @openShoppingList.
  ///
  /// In en, this message translates to:
  /// **'Open Shopping List'**
  String get openShoppingList;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
