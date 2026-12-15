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
  String get walkGetStarted => 'Get Started';

  @override
  String walkStep(int n) {
    return 'Step $n of 4';
  }

  @override
  String get walk1Title => 'Welcome to Rukn';

  @override
  String get walk1Body =>
      'One calm, shared record for what is at home, what needs buying, and what you paid—built for couples, families, and flatmates.';

  @override
  String get walk2Title => 'The list writes itself';

  @override
  String get walk2Body =>
      'Mark an item as Low Stock or Out of Stock and it appears on your Shopping List automatically—even without internet.';

  @override
  String get walk3Title => 'A ledger that never forgets';

  @override
  String get walk3Body =>
      'Record actual prices at checkout to build a permanent purchase history and spot price changes over time.';

  @override
  String get walk4Title => 'Share your household';

  @override
  String get walk4Body =>
      'Create a Space for your home, invite family or flatmates, and coordinate shopping with equal capabilities for everyone.';

  @override
  String get walkMockSharedHome => 'Shared Home';

  @override
  String get walkMockMembers => '3 members';

  @override
  String get walkMockPantry => 'Pantry';

  @override
  String get walkMockMarket => 'Market';

  @override
  String get walkMockLedger => 'Ledger';

  @override
  String get walkMockMilk => 'Whole Milk · 2L';

  @override
  String get walkMockDairyPantry => 'Dairy · Pantry';

  @override
  String get walkMockOutOfStock => 'OUT OF STOCK';

  @override
  String get walkMockOliveOil => 'Olive Oil · 1L';

  @override
  String get walkMockLowLeft => 'Pantry · 0.2 L left';

  @override
  String get walkMockLowStock => 'LOW STOCK';

  @override
  String get walkMockListReady => 'Shopping List · 2 items ready';

  @override
  String get walkMockAuto => 'Auto';

  @override
  String get walkMockPaid => 'Paid at checkout';

  @override
  String get walkMockSpaceName => 'Al-Mansour Home';

  @override
  String get walkMockSpaceLine => 'Household Space · EGP';

  @override
  String get walkMockEqual => 'Equal Access';

  @override
  String get walkMockInvite => '+ Invite member';

  @override
  String get authBack => 'Back';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get authOr => 'or';

  @override
  String get authComingSoon => 'Coming soon';

  @override
  String get authGoogleSignIn => 'Google Sign-In';

  @override
  String get authGoogleSignUp => 'Google Sign-Up';

  @override
  String get authErrTitle => 'Something went wrong';

  @override
  String get authErrBody => 'Please try again in a moment.';

  @override
  String get authSignInHead => 'Welcome back';

  @override
  String get authSignInSub => 'Sign in to open your shared household Space.';

  @override
  String get authSignInAction => 'Sign In';

  @override
  String get authSignInBusy => 'Signing in…';

  @override
  String get authEmailLabel => 'Email address';

  @override
  String get authEmailHint => 'omar@almansour.home';

  @override
  String get authPwLabel => 'Password';

  @override
  String get authPwHint => 'Enter your password';

  @override
  String get authForgotLink => 'Forgot password?';

  @override
  String get authErrEmailInvalid =>
      'Enter a valid email address, like omar@almansour.home.';

  @override
  String get authErrEmailRequired => 'Email address is required.';

  @override
  String get authErrPwRequired => 'Password is required.';

  @override
  String get authWrongCreds => 'Email or password didn’t match';

  @override
  String get authWrongCredsBody =>
      'Double-check your details or reset your password below.';

  @override
  String get authFailTitle => 'Couldn’t sign you in right now';

  @override
  String get authFailBody =>
      'Something interrupted the sign-in request. Please try again in a moment.';

  @override
  String get authOfflineTitle => 'No internet connection';

  @override
  String get authOfflineSignIn =>
      'Signing in needs a connection once. After that, Rukn works offline in the supermarket.';

  @override
  String get authNewHere => 'New to Rukn?';

  @override
  String get authCreateAccountLink => 'Create an account';

  @override
  String get authSignUpTitle => 'Create Account';

  @override
  String get authSignUpHead => 'Join your household';

  @override
  String get authSignUpSub =>
      'Create your account to start or join a shared Space.';

  @override
  String get authFullNameLabel => 'Full name';

  @override
  String get authFullNameHint => 'Layla Al-Mansour';

  @override
  String get authRegEmailHint => 'layla@almansour.home';

  @override
  String get authRegPwHint => 'At least 8 characters';

  @override
  String get authPw2Label => 'Confirm password';

  @override
  String get authPw2Hint => 'Re-enter password';

  @override
  String get authSignUpAction => 'Create Account';

  @override
  String get authSignUpBusy => 'Creating account…';

  @override
  String get authErrEmailShort => 'Enter a valid email address.';

  @override
  String get authErrWeakPw =>
      'Use at least 8 characters with a mix of letters and numbers.';

  @override
  String get authErrMismatch => 'Passwords do not match. Check both fields.';

  @override
  String get authCreatedTitle => 'Account created!';

  @override
  String get authCreatedBody =>
      'Next: confirm your email to open your household Space.';

  @override
  String get authOpenConfirmation => 'Open confirmation';

  @override
  String get authOfflineSignUpTitle => 'Network unavailable';

  @override
  String get authOfflineSignUp =>
      'Connect to the internet to create your account.';

  @override
  String get authHasAccount => 'Already have an account?';

  @override
  String get authSignInLink => 'Sign in';

  @override
  String get authForgotTitle => 'Password Recovery';

  @override
  String get authForgotHead => 'Reset your password';

  @override
  String get authForgotSub =>
      'Enter the email linked to your Rukn account and we’ll send a reset link.';

  @override
  String get authSendReset => 'Send Reset Link';

  @override
  String get authSending => 'Sending…';

  @override
  String get authResetSentTitle => 'Reset email sent';

  @override
  String get authResetSentPrefix => 'We sent a password reset link to';

  @override
  String get authResendReset => 'Resend reset email';

  @override
  String get authBackToSignIn => 'Back to Sign In';

  @override
  String get authResetResent => 'Reset email resent. Please check your inbox.';

  @override
  String get authOfflineForgot =>
      'No internet connection. Connect to send a reset email.';

  @override
  String get authConfirmTitle => 'Confirm Email';

  @override
  String get authConfirmHead => 'Check your inbox';

  @override
  String get authConfirmPrefix => 'We sent a confirmation link to';

  @override
  String get authConfirmSuffix => '. Open the link to activate your account.';

  @override
  String get authResendConfirm => 'Resend confirmation email';

  @override
  String get authConfirmResent =>
      'Confirmation email resent. Check your inbox or spam folder.';

  @override
  String get authConfirmResendErr =>
      'Couldn’t resend right now. Check your connection and try again.';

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
  String get spacesSubtitle => 'Settings · Shared households';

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

  @override
  String get historyTitle => 'Purchase History & Spending';

  @override
  String get appendOnly => 'Append-only';

  @override
  String get trends => 'Trends';

  @override
  String get totalSpending => 'Total spending';

  @override
  String get periodAllTime => 'All time';

  @override
  String get periodThisMonth => 'This month';

  @override
  String get periodLastMonth => 'Last month';

  @override
  String purchasesFromCheckout(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count purchases · From Checkout',
      one: '$count purchase · From Checkout',
    );
    return '$_temp0';
  }

  @override
  String get immutableBadge => 'Immutable';

  @override
  String get spendingEmptyTitle => 'No spending in this view';

  @override
  String get spendingEmptyBody =>
      'Category totals and spending summaries appear once matching purchases exist.';

  @override
  String get filterCustom => 'Custom';

  @override
  String get filterFrom => 'From';

  @override
  String get filterTo => 'To';

  @override
  String get applyRange => 'Apply Range';

  @override
  String get dateRangeError =>
      'Start date must be on or before end date, and both dates are required.';

  @override
  String get allCategories => 'All categories';

  @override
  String get recordedPurchases => 'Recorded Purchases';

  @override
  String recordsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records',
      one: '$count record',
    );
    return '$_temp0';
  }

  @override
  String qtyUnit(String qty, String unit) {
    return 'Qty $qty $unit';
  }

  @override
  String qtyBare(String qty) {
    return 'Qty $qty';
  }

  @override
  String get noResultsTitle => 'No purchases match filters';

  @override
  String get noResultsBody =>
      'Try clearing your date range or category filter to view all recorded purchases.';

  @override
  String get resetFilters => 'Reset Filters';

  @override
  String get emptyHistoryTitle => 'No purchases recorded yet';

  @override
  String get emptyHistoryBody =>
      'Purchases are added here automatically when you complete items in Shopping Checkout.';

  @override
  String get goToShoppingList => 'Go to Shopping List';

  @override
  String get purchaseDetails => 'Purchase Details';

  @override
  String get checkoutPill => 'Checkout';

  @override
  String get actualRecordedPrice => 'Actual recorded price';

  @override
  String get unitPrice => 'Unit price';

  @override
  String get purchaseDate => 'Purchase date';

  @override
  String get quantityBought => 'Quantity bought';

  @override
  String get currencyAtCheckout => 'Currency at checkout';

  @override
  String get recordedBy => 'Recorded by';

  @override
  String get recordImmutableNotice =>
      'This purchase record is append-only and cannot be edited or deleted, keeping household spending and price history accurate.';

  @override
  String get viewPriceHistory => 'View Item Price History';

  @override
  String openInInventory(String name) {
    return 'Open $name in Inventory';
  }

  @override
  String get recordNotFoundTitle => 'Record not found';

  @override
  String get recordNotFoundBody =>
      'This purchase record is no longer available.';

  @override
  String get goBackHistory => 'Back to Purchase History';

  @override
  String get priceHistory => 'Price History';

  @override
  String latestUnitPrice(String date) {
    return 'Latest unit price · $date';
  }

  @override
  String get lowest => 'Lowest';

  @override
  String get highest => 'Highest';

  @override
  String get recordsLabel => 'Records';

  @override
  String priceTrend(String currency, String unit) {
    return 'Price Trend ($currency / $unit)';
  }

  @override
  String priceTrendBare(String currency) {
    return 'Price Trend ($currency)';
  }

  @override
  String chartCurrencyNote(String currency) {
    return 'All points shown in original purchase currency ($currency) without currency conversion.';
  }

  @override
  String get recordedPrices => 'Recorded Prices';

  @override
  String qtyTotal(String qty, String total) {
    return 'Qty: $qty · Total $total';
  }

  @override
  String get singlePurchase => 'Single recorded purchase';

  @override
  String recordedOn(String date, String qty, String total) {
    return 'Recorded on $date (Qty $qty · Total $total).';
  }

  @override
  String get trendNote =>
      'A price trend line appears automatically once 2 or more purchases are recorded in the same currency.';

  @override
  String get noPriceHistoryTitle => 'No price history yet';

  @override
  String get noPriceHistoryBody =>
      'Actual prices are recorded automatically when you check out this item from the Shopping List.';

  @override
  String get openShoppingList => 'Open Shopping List';

  @override
  String signedInAs(String email) {
    return 'Signed in as $email';
  }

  @override
  String get spacesEmptyTitle => 'No household Spaces yet';

  @override
  String get spacesEmptyBody =>
      'Create a new Space for your home or enter a 6-character code to join an existing one.';

  @override
  String get spacesErrorTitle => 'Couldn’t load Spaces';

  @override
  String get spacesErrorBody => 'Check your internet connection and try again.';

  @override
  String get retry => 'Retry';

  @override
  String get activeBadge => 'Active';

  @override
  String get currencyPrefix => 'Currency:';

  @override
  String get codeLabel => 'Code:';

  @override
  String get inviteAction => 'Invite';

  @override
  String get switchAction => 'Switch';

  @override
  String get switchSpaceTitle => 'Switch Space';

  @override
  String get switchSpaceSubtitle => 'Tap a household to make it active';

  @override
  String get manageAll => 'Manage all';

  @override
  String get joinWithCode => 'Join with Code';

  @override
  String get createSpace => 'Create Space';

  @override
  String get joinSpace => 'Join Space';

  @override
  String get joinSpaceTitle => 'Join a Space';

  @override
  String get startHousehold => 'Start a household Space';

  @override
  String get startHouseholdBody =>
      'Give your home a name and choose the currency for new purchases.';

  @override
  String get spaceNameLabel => 'Space name';

  @override
  String get spaceNameError => 'Enter a Space name (at least 2 characters).';

  @override
  String get spaceNameEmpty => 'Space name cannot be empty.';

  @override
  String get currencyLabel => 'Currency';

  @override
  String get currencyEgpName => 'Egyptian £';

  @override
  String get currencySarName => 'Saudi ﷼';

  @override
  String get currencyUsdName => 'US Dollar';

  @override
  String get editSpace => 'Edit Space';

  @override
  String get editAction => 'Edit';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get currencyChangeNote =>
      'Changing currency applies to new purchases only.';

  @override
  String get editSpaceSaved => 'Space details updated.';

  @override
  String currencyChangeDialogTitle(String currency) {
    return 'Change Space currency to $currency?';
  }

  @override
  String get currencyDlgBefore =>
      'Historical purchases will remain recorded in ';

  @override
  String get currencyDlgMiddle =>
      ' and will not be converted or rewritten. New checkouts will use ';

  @override
  String get currencyDlgAfter => '.';

  @override
  String get currencyChangeConfirm => 'Confirm Change';

  @override
  String spaceReady(String name) {
    return '$name is ready';
  }

  @override
  String get spaceReadyBody =>
      'It is now your active Space. Invite household members anytime using its 6-character code.';

  @override
  String get openSpaceHome => 'Open Space Home';

  @override
  String get inviteMembers => 'Invite Members';

  @override
  String get enterJoinCode => 'Enter join code';

  @override
  String get enterJoinCodeBody =>
      'Ask a household member for their 6-character Space code.';

  @override
  String get codeFieldLabel => '6-character code';

  @override
  String get joinCodeHint => 'MK8R4P';

  @override
  String get joinInvalid =>
      'That code wasn’t recognized. Check all 6 characters.';

  @override
  String get joinOffline =>
      'No internet connection. Joining a Space requires an active connection.';

  @override
  String joinedSpace(String name) {
    return 'Joined $name';
  }

  @override
  String get joinedSpaceGeneric => 'Joined Space';

  @override
  String get joinedSpaceBody =>
      'You now share the same inventory, shopping list, and purchase ledger—with equal permissions.';

  @override
  String get spaceDetails => 'Space Details';

  @override
  String get activeSpace => 'Active Space';

  @override
  String householdMembers(int count) {
    return 'Household Members ($count)';
  }

  @override
  String get membersEqual => 'Everyone can view, update, and record purchases';

  @override
  String get memberEqualAccess => 'Member · Equal access';

  @override
  String memberYou(String name) {
    return '$name (You)';
  }

  @override
  String get leaveOrDelete => 'Leave or delete Space';

  @override
  String get membershipTitle => 'Membership & Removal';

  @override
  String leaveSpaceCard(String name) {
    return 'Leave $name';
  }

  @override
  String get leaveSpaceCardBody =>
      'Only removes you. Other members keep all items and history.';

  @override
  String get leaveSpaceAction => 'Leave Space';

  @override
  String get deleteSpaceCard => 'Delete Space Permanently';

  @override
  String get deleteSpaceCardBody =>
      'Removes inventory, shopping list, and purchase history for everyone.';

  @override
  String get deleteSpaceAction => 'Delete Space';

  @override
  String get leaveSpaceDisabledCaption =>
      'Owners delete the Space instead of leaving it.';

  @override
  String get deleteSpaceDisabledCaption =>
      'Only the owner can delete this Space.';

  @override
  String leaveConfirmTitle(String name) {
    return 'Leave $name?';
  }

  @override
  String get leaveConfirmBody =>
      'You will no longer see this Space’s inventory or ledger. You can rejoin later with an invitation code.';

  @override
  String deleteConfirmTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get deleteConfirmBody =>
      'This permanently deletes all items, price history, and member access. This cannot be undone.';

  @override
  String get deleteForever => 'Delete Forever';

  @override
  String get cancel => 'Cancel';

  @override
  String get invitationCode => 'Invitation Code';

  @override
  String get inviteBodyBefore =>
      'Share this 6-character code with anyone in your home. They can enter it under ';

  @override
  String get inviteBodyAfter => ' in Rukn.';

  @override
  String get copyCode => 'Copy Code';

  @override
  String get codeCopied => 'Invitation code copied';

  @override
  String get shareInvitation => 'Share Invitation';

  @override
  String shareInviteText(String name, String code) {
    return 'Join my Rukn Space $name! Use the invitation code $code under Join Space in Rukn.';
  }

  @override
  String get spaceNotFoundTitle => 'Space not found';

  @override
  String get spaceNotFoundBody =>
      'This Space may have been deleted, or you may have left it.';

  @override
  String removeMemberTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get removeMemberBody =>
      'They lose access to this Space’s inventory, shopping list, and ledger. You can invite them again later.';

  @override
  String get removeMemberAction => 'Remove';

  @override
  String get noInviteCodeTitle => 'No invite code';

  @override
  String get noInviteCodeBody =>
      'This Space has no invite code to share right now.';

  @override
  String authResetSent(String email) {
    return 'Reset link sent to $email';
  }

  @override
  String get offlineQueued => 'Offline — will sync when back online';

  @override
  String get checkoutInvalidInput => 'Enter a valid price and quantity';

  @override
  String itemPurchased(String name) {
    return '$name purchased';
  }

  @override
  String get invTitle => 'Inventory';

  @override
  String invSubtitle(String space, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$space · $_temp0';
  }

  @override
  String get invAdd => 'Add';

  @override
  String get invCategories => 'Categories';

  @override
  String get invSearchHint => 'Search items...';

  @override
  String get invSortStatus => 'Status';

  @override
  String invAllChip(int count) {
    return 'All ($count)';
  }

  @override
  String invQueuedSync(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes queued for sync',
      one: '1 change queued for sync',
    );
    return '$_temp0';
  }

  @override
  String get offlineOk => 'Offline OK';

  @override
  String get statusInStock => 'In Stock';

  @override
  String get statusLowStock => 'Low Stock';

  @override
  String get statusOutOfStock => 'Out of Stock';

  @override
  String get onShoppingList => 'On Shopping List';

  @override
  String get notOnShopping => 'Not on Shopping';

  @override
  String invQtyPart(String qty, String unit) {
    return 'Qty: $qty $unit';
  }

  @override
  String invQtyPartBare(String qty) {
    return 'Qty: $qty';
  }

  @override
  String get invEmptyTitle => 'Your inventory is empty';

  @override
  String get invEmptyBody =>
      'Add household items to start tracking stock and building your shopping list automatically.';

  @override
  String get invNoSearchTitle => 'No matching items';

  @override
  String get invNoSearchBody =>
      'Try another item name or clear your search filter.';

  @override
  String invNoCatTitle(String name) {
    return 'No items in $name';
  }

  @override
  String offlineSavedQueued(String name) {
    return 'Offline — $name saved, will sync when back online';
  }

  @override
  String invNoCatBody(String name) {
    return 'Items assigned to $name will appear here.';
  }

  @override
  String get addItemTitle => 'Add item';

  @override
  String get add => 'Add';

  @override
  String get nameLabel => 'Name';

  @override
  String get newCategoryTitle => 'New category';

  @override
  String get renameCategoryTitle => 'Rename category';

  @override
  String loadFailed(String error) {
    return 'Could not load: $error';
  }

  @override
  String loadFailedHistory(String error) {
    return 'Could not load history: $error';
  }

  @override
  String loadFailedPriceHistory(String error) {
    return 'Could not load price history: $error';
  }

  @override
  String get itemNameFallback => 'Item';

  @override
  String get spaceNameHint => 'Maadi Apartment';

  @override
  String get addFirstItem => 'Add First Item';

  @override
  String get hintInvToggle =>
      'Tap the status pill to cycle Out → Low → In — anything not In lands on the Shopping List. Tap a row to open item details.';

  @override
  String get uncategorized => 'Uncategorized';

  @override
  String get addTitle => 'Add Inventory Item';

  @override
  String get editTitle => 'Edit Item';

  @override
  String get itemDetailsTitle => 'Item Details';

  @override
  String get itemNameLabel => 'Item name';

  @override
  String get itemNameHint => 'e.g., Greek Yogurt';

  @override
  String get itemNameRequired => 'Item name is required.';

  @override
  String get itemNameEmpty => 'Item name cannot be empty.';

  @override
  String get categoryFieldLabel => 'Category';

  @override
  String get manageAction => 'Manage';

  @override
  String get quantityLabel => 'Quantity';

  @override
  String get unitLabel => 'Unit';

  @override
  String get thresholdLabel => 'Low-stock threshold';

  @override
  String thresholdHelper(String qty, String unit) {
    return 'At or below $qty $unit, item moves to Low Stock & Shopping List.';
  }

  @override
  String get priorityFieldLabel => 'Priority';

  @override
  String get priorityUrgentLabel => 'Urgent';

  @override
  String get priorityEssentialLabel => 'Essential';

  @override
  String get priorityOptionalLabel => 'Optional';

  @override
  String get saveItem => 'Save Item';

  @override
  String itemSavedTo(String name, String category) {
    return '$name saved to $category.';
  }

  @override
  String itemSaved(String name) {
    return '$name saved.';
  }

  @override
  String get savedOffline => 'Saved locally. Will sync when back online.';

  @override
  String get saveItemFailed => 'Couldn’t save item right now. Try again.';

  @override
  String get saveChangesFailed => 'Couldn’t save changes. Try again.';

  @override
  String get changesSaved => 'Changes saved.';

  @override
  String get currentQtyLabel => 'Current quantity';

  @override
  String get decreaseQty => 'Decrease quantity';

  @override
  String get increaseQty => 'Increase quantity';

  @override
  String get shoppingNoticeA =>
      'Included on the Shopping List automatically while status is ';

  @override
  String get shoppingNoticeB => ' or ';

  @override
  String get lastPurchaseLabel => 'Last purchase · Price history';

  @override
  String get deleteItemAction => 'Delete Item';

  @override
  String deleteItemBody(String space) {
    return 'Removes this item from $space’s inventory. Past purchase records remain in History.';
  }

  @override
  String get deleteAction => 'Delete';

  @override
  String get itemNotFoundTitle => 'Item not found';

  @override
  String get itemNotFoundBody =>
      'This item may have been deleted, or it no longer belongs to this Space.';

  @override
  String get goBackInventory => 'Back to Inventory';

  @override
  String get newAction => 'New';

  @override
  String get categoriesTitle => 'Categories';

  @override
  String catItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String editCategoryTooltip(String name) {
    return 'Edit $name';
  }

  @override
  String deleteCategoryTooltip(String name) {
    return 'Delete $name';
  }

  @override
  String get addEditCategory => 'Add or Edit Category';

  @override
  String get categoryNameLabel => 'Category name';

  @override
  String get iconColorLabel => 'Icon & color';

  @override
  String get categoryNameRequired => 'Category name is required.';

  @override
  String catDeleteUsedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count items currently use this category. Move or edit those items first, or confirm if you want to remove the category label.',
      one:
          '1 item currently uses this category. Move or edit that item first, or confirm if you want to remove the category label.',
    );
    return '$_temp0';
  }

  @override
  String get catDeleteEmptyBody =>
      'No items use this category. Deleting it will remove it from your Space.';

  @override
  String get deleteCategoryAction => 'Delete Category';

  @override
  String get offlineQueuedSnackbar => 'Offline — will sync when back online';

  @override
  String get save => 'Save';

  @override
  String get shopTitle => 'Shopping List';

  @override
  String shopSubtitle(String space) {
    return '$space · Auto-derived';
  }

  @override
  String get derivedBadge => 'Derived';

  @override
  String shopUrgentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Urgent',
      one: '1 Urgent',
    );
    return '$_temp0';
  }

  @override
  String get tapAnyItem => 'Tap any item to checkout';

  @override
  String shopAllChip(int count) {
    return 'All ($count)';
  }

  @override
  String shopUrgentChip(int count) {
    return 'Urgent ($count)';
  }

  @override
  String shopOutChip(int count) {
    return 'Out of Stock ($count)';
  }

  @override
  String shopLowChip(int count) {
    return 'Low Stock ($count)';
  }

  @override
  String shopCardMeta(String remaining, String why) {
    return 'Remaining: $remaining · Why: $why';
  }

  @override
  String shopQueuedSync(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count purchases queued for sync',
      one: '1 purchase queued for sync',
    );
    return '$_temp0';
  }

  @override
  String get shopEmptyTitle => 'Everything is stocked';

  @override
  String get shopEmptyBody =>
      'Items appear here automatically when their inventory status becomes LOW STOCK or OUT OF STOCK.';

  @override
  String get reviewInventory => 'Review Inventory';

  @override
  String get checkoutItemLabel => 'Checkout Item';

  @override
  String checkoutMeta(String category, String current) {
    return '$category · Current: $current';
  }

  @override
  String get actualPurchasePrice => 'Actual Purchase Price';

  @override
  String get priceInvalid => 'Enter a valid purchase price greater than 0.';

  @override
  String qtyBoughtWithUnit(String unit) {
    return 'Qty Bought ($unit)';
  }

  @override
  String updatedQtyWithUnit(String unit) {
    return 'Updated Qty ($unit)';
  }

  @override
  String get qtyInvalid => 'Enter qty > 0.';

  @override
  String get resultingStatus => 'Resulting Inventory Status';

  @override
  String get leavesShoppingList => 'Leaves Shopping List';

  @override
  String get confirmPurchase => 'Confirm Purchase';

  @override
  String get checkoutOfflineBanner =>
      'Network unavailable. Purchase will save locally and sync automatically.';

  @override
  String get checkoutFailBanner =>
      'Could not record purchase. Please try again.';

  @override
  String purchasedSnackbar(String name) {
    return '$name purchased';
  }

  @override
  String get arrangeByCategory => 'Group by category';

  @override
  String get arrangeByPriority => 'Sort by priority';

  @override
  String loadFailedItem(String error) {
    return 'Could not load item: $error';
  }

  @override
  String loadFailedCategories(String error) {
    return 'Could not load categories: $error';
  }

  @override
  String loadFailedActivity(String error) {
    return 'Could not load activity: $error';
  }

  @override
  String get langNameEnglish => 'English';

  @override
  String get langNameArabic => 'العربية';

  @override
  String get aboutBrand => 'Rukn (ركن)';

  @override
  String loadFailedSpaces(String error) {
    return 'Could not load spaces: $error';
  }

  @override
  String loadFailedItems(String error) {
    return 'Could not load items: $error';
  }

  @override
  String get catEmptyTitle => 'No categories yet.';

  @override
  String get noSpaceTitle => 'No space yet';

  @override
  String get invNoSpaceBody =>
      'Inventory lives inside a space. Create your home’s corner or join your partner’s first.';

  @override
  String get openSpacesAction => 'Open spaces';

  @override
  String get activityLatest50 => 'Latest 50 events';

  @override
  String get activityToday => 'Today';

  @override
  String get activityYesterday => 'Yesterday';

  @override
  String get activityNoTitle => 'No activity yet';

  @override
  String get activityNoBody =>
      'When household members add, edit, or purchase items in this Space, a chronological record appears here.';

  @override
  String get openInventory => 'Open Inventory';

  @override
  String get activityNoSpaceTitle => 'No Space selected';

  @override
  String get activityNoSpaceBody =>
      'Activity is scoped to an active household Space. Choose or create a Space to view its record.';

  @override
  String get chooseSpace => 'Choose Space';

  @override
  String eventAdded(String actor, String item) {
    return '$actor added $item';
  }

  @override
  String eventEdited(String actor, String item, String status) {
    return '$actor changed $item to $status';
  }

  @override
  String eventPurchased(String actor, String item) {
    return '$actor purchased $item';
  }

  @override
  String eventMemberJoined(String actor, String space) {
    return '$actor joined $space';
  }

  @override
  String get eventRemovedNote => 'Item removed from inventory';

  @override
  String get equalMemberNote => 'Equal household member';

  @override
  String showingUpTo50(String space) {
    return 'Showing up to 50 most recent events for $space.';
  }

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String notificationsSubtitle(String name) {
    return 'Personal preferences for $name';
  }

  @override
  String get priorityFilter => 'Priority Filter';

  @override
  String get urgentOnlyTitle => 'URGENT-only notifications';

  @override
  String get urgentOnlyBody =>
      'Suppresses non-urgent events. Refers to item purchase priority (URGENT), not stock status.';

  @override
  String get mutePerSpace => 'Mute per Space';

  @override
  String get independent => 'Independent';

  @override
  String get activeNotifications => 'Active notifications';

  @override
  String get muted => 'Muted';

  @override
  String get muteInfo =>
      'Muting silences alerts for that Space only. You remain an equal household member and still see all activity in the feed.';

  @override
  String get pushTitle => 'Push Notifications';

  @override
  String get planned => 'Planned';

  @override
  String get pushBody =>
      'Push delivery is a planned future capability and is not required to use Rukn. When available, it will cover these four events:';

  @override
  String get pushItemAdded => 'Item added';

  @override
  String get pushItemEdited => 'Item edited';

  @override
  String get pushItemPurchased => 'Item purchased';

  @override
  String get pushMemberJoined => 'Member joined';

  @override
  String get prefsSaved => 'Preferences saved to your account.';

  @override
  String get prefSaveFailed =>
      'Could not save preference. Check connection and try again.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSubtitle => 'Account & personal preferences';

  @override
  String get accountGroup => 'Account';

  @override
  String get emailPassword => 'Email & Password';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get googleSignIn => 'Google Sign-In';

  @override
  String get preferencesGroup => 'Preferences';

  @override
  String get language => 'Language';

  @override
  String get appearance => 'Appearance';

  @override
  String get notificationPrefs => 'Notification Preferences';

  @override
  String get activeHouseholdSpace => 'Active Household Space';

  @override
  String get manageSpaceBody => 'Manage Space name, currency & members';

  @override
  String get aboutRukn => 'About Rukn';

  @override
  String get aboutBody => 'Shared household inventory & price ledger';

  @override
  String get signOutTitle => 'Sign out of Rukn?';

  @override
  String get signOutBody =>
      'You will be signed out on this device. Your account, household Spaces, and purchase history remain safely preserved.';

  @override
  String get signOutBusy => 'Signing out...';

  @override
  String get languageAppearance => 'Language & Theme';

  @override
  String get personalPrefs => 'Personal app preferences';

  @override
  String get langEnglishBody => 'Left-to-right (LTR) layout';

  @override
  String get langArabicBody => 'Switches interface to Arabic RTL';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLightBody => 'Warm cream & deep sage';

  @override
  String get themeDarkBody => 'Deep neutral dark theme';

  @override
  String get themeSystemBody => 'Follow device appearance';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profilePhotoPlanned => 'Profile photo upload: Planned';

  @override
  String get accountDetails => 'Account Details';

  @override
  String get displayName => 'Display Name';

  @override
  String get signInMethod => 'Sign-in Method';

  @override
  String get householdSpaces => 'Household Spaces';

  @override
  String get spaceNamesBody =>
      'Space names & currencies are managed in Spaces.';

  @override
  String get openSpaces => 'Open Spaces';

  @override
  String get nameEmpty => 'Display name cannot be empty.';

  @override
  String get emailIdentifier => 'Email (Account Identifier)';

  @override
  String get emailReadonlyBody =>
      'Email changes are not supported in this version.';

  @override
  String get profileSaved => 'Profile updated successfully.';

  @override
  String get profileFailed => 'Could not save profile. Please try again.';

  @override
  String get someone => 'Someone';
}
