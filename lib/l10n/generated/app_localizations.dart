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

  /// No description provided for @walkGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get walkGetStarted;

  /// Walkthrough dot-indicator accessibility label
  ///
  /// In en, this message translates to:
  /// **'Step {n} of 4'**
  String walkStep(int n);

  /// No description provided for @walk1Title.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Rukn'**
  String get walk1Title;

  /// No description provided for @walk1Body.
  ///
  /// In en, this message translates to:
  /// **'One calm, shared record for what is at home, what needs buying, and what you paid—built for couples, families, and flatmates.'**
  String get walk1Body;

  /// No description provided for @walk2Title.
  ///
  /// In en, this message translates to:
  /// **'The list writes itself'**
  String get walk2Title;

  /// No description provided for @walk2Body.
  ///
  /// In en, this message translates to:
  /// **'Mark an item as Low Stock or Out of Stock and it appears on your Shopping List automatically—even without internet.'**
  String get walk2Body;

  /// No description provided for @walk3Title.
  ///
  /// In en, this message translates to:
  /// **'A ledger that never forgets'**
  String get walk3Title;

  /// No description provided for @walk3Body.
  ///
  /// In en, this message translates to:
  /// **'Record actual prices at checkout to build a permanent purchase history and spot price changes over time.'**
  String get walk3Body;

  /// No description provided for @walk4Title.
  ///
  /// In en, this message translates to:
  /// **'Share your household'**
  String get walk4Title;

  /// No description provided for @walk4Body.
  ///
  /// In en, this message translates to:
  /// **'Create a Space for your home, invite family or flatmates, and coordinate shopping with equal capabilities for everyone.'**
  String get walk4Body;

  /// No description provided for @walkMockSharedHome.
  ///
  /// In en, this message translates to:
  /// **'Shared Home'**
  String get walkMockSharedHome;

  /// No description provided for @walkMockMembers.
  ///
  /// In en, this message translates to:
  /// **'3 members'**
  String get walkMockMembers;

  /// No description provided for @walkMockPantry.
  ///
  /// In en, this message translates to:
  /// **'Pantry'**
  String get walkMockPantry;

  /// No description provided for @walkMockMarket.
  ///
  /// In en, this message translates to:
  /// **'Market'**
  String get walkMockMarket;

  /// No description provided for @walkMockLedger.
  ///
  /// In en, this message translates to:
  /// **'Ledger'**
  String get walkMockLedger;

  /// No description provided for @walkMockMilk.
  ///
  /// In en, this message translates to:
  /// **'Whole Milk · 2L'**
  String get walkMockMilk;

  /// No description provided for @walkMockDairyPantry.
  ///
  /// In en, this message translates to:
  /// **'Dairy · Pantry'**
  String get walkMockDairyPantry;

  /// No description provided for @walkMockOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'OUT OF STOCK'**
  String get walkMockOutOfStock;

  /// No description provided for @walkMockOliveOil.
  ///
  /// In en, this message translates to:
  /// **'Olive Oil · 1L'**
  String get walkMockOliveOil;

  /// No description provided for @walkMockLowLeft.
  ///
  /// In en, this message translates to:
  /// **'Pantry · 0.2 L left'**
  String get walkMockLowLeft;

  /// No description provided for @walkMockLowStock.
  ///
  /// In en, this message translates to:
  /// **'LOW STOCK'**
  String get walkMockLowStock;

  /// No description provided for @walkMockListReady.
  ///
  /// In en, this message translates to:
  /// **'Shopping List · 2 items ready'**
  String get walkMockListReady;

  /// No description provided for @walkMockAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get walkMockAuto;

  /// No description provided for @walkMockPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid at checkout'**
  String get walkMockPaid;

  /// No description provided for @walkMockSpaceName.
  ///
  /// In en, this message translates to:
  /// **'Al-Mansour Home'**
  String get walkMockSpaceName;

  /// No description provided for @walkMockSpaceLine.
  ///
  /// In en, this message translates to:
  /// **'Household Space · EGP'**
  String get walkMockSpaceLine;

  /// No description provided for @walkMockEqual.
  ///
  /// In en, this message translates to:
  /// **'Equal Access'**
  String get walkMockEqual;

  /// No description provided for @walkMockInvite.
  ///
  /// In en, this message translates to:
  /// **'+ Invite member'**
  String get walkMockInvite;

  /// No description provided for @authBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get authBack;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @authOr.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get authOr;

  /// No description provided for @authComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get authComingSoon;

  /// No description provided for @authGoogleSignIn.
  ///
  /// In en, this message translates to:
  /// **'Google Sign-In'**
  String get authGoogleSignIn;

  /// No description provided for @authGoogleSignUp.
  ///
  /// In en, this message translates to:
  /// **'Google Sign-Up'**
  String get authGoogleSignUp;

  /// No description provided for @authErrTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get authErrTitle;

  /// No description provided for @authErrBody.
  ///
  /// In en, this message translates to:
  /// **'Please try again in a moment.'**
  String get authErrBody;

  /// No description provided for @authSignInHead.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get authSignInHead;

  /// No description provided for @authSignInSub.
  ///
  /// In en, this message translates to:
  /// **'Sign in to open your shared household Space.'**
  String get authSignInSub;

  /// No description provided for @authSignInAction.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get authSignInAction;

  /// No description provided for @authSignInBusy.
  ///
  /// In en, this message translates to:
  /// **'Signing in…'**
  String get authSignInBusy;

  /// No description provided for @authEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get authEmailLabel;

  /// No description provided for @authEmailHint.
  ///
  /// In en, this message translates to:
  /// **'omar@almansour.home'**
  String get authEmailHint;

  /// No description provided for @authPwLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPwLabel;

  /// No description provided for @authPwHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get authPwHint;

  /// No description provided for @authForgotLink.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get authForgotLink;

  /// No description provided for @authErrEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address, like omar@almansour.home.'**
  String get authErrEmailInvalid;

  /// No description provided for @authErrEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email address is required.'**
  String get authErrEmailRequired;

  /// No description provided for @authErrPwRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required.'**
  String get authErrPwRequired;

  /// No description provided for @authWrongCreds.
  ///
  /// In en, this message translates to:
  /// **'Email or password didn’t match'**
  String get authWrongCreds;

  /// No description provided for @authWrongCredsBody.
  ///
  /// In en, this message translates to:
  /// **'Double-check your details or reset your password below.'**
  String get authWrongCredsBody;

  /// No description provided for @authFailTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t sign you in right now'**
  String get authFailTitle;

  /// No description provided for @authFailBody.
  ///
  /// In en, this message translates to:
  /// **'Something interrupted the sign-in request. Please try again in a moment.'**
  String get authFailBody;

  /// No description provided for @authOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get authOfflineTitle;

  /// No description provided for @authOfflineSignIn.
  ///
  /// In en, this message translates to:
  /// **'Signing in needs a connection once. After that, Rukn works offline in the supermarket.'**
  String get authOfflineSignIn;

  /// No description provided for @authNewHere.
  ///
  /// In en, this message translates to:
  /// **'New to Rukn?'**
  String get authNewHere;

  /// No description provided for @authCreateAccountLink.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get authCreateAccountLink;

  /// No description provided for @authSignUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get authSignUpTitle;

  /// No description provided for @authSignUpHead.
  ///
  /// In en, this message translates to:
  /// **'Join your household'**
  String get authSignUpHead;

  /// No description provided for @authSignUpSub.
  ///
  /// In en, this message translates to:
  /// **'Create your account to start or join a shared Space.'**
  String get authSignUpSub;

  /// No description provided for @authFullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get authFullNameLabel;

  /// No description provided for @authFullNameHint.
  ///
  /// In en, this message translates to:
  /// **'Layla Al-Mansour'**
  String get authFullNameHint;

  /// No description provided for @authRegEmailHint.
  ///
  /// In en, this message translates to:
  /// **'layla@almansour.home'**
  String get authRegEmailHint;

  /// No description provided for @authRegPwHint.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get authRegPwHint;

  /// No description provided for @authPw2Label.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get authPw2Label;

  /// No description provided for @authPw2Hint.
  ///
  /// In en, this message translates to:
  /// **'Re-enter password'**
  String get authPw2Hint;

  /// No description provided for @authSignUpAction.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get authSignUpAction;

  /// No description provided for @authSignUpBusy.
  ///
  /// In en, this message translates to:
  /// **'Creating account…'**
  String get authSignUpBusy;

  /// No description provided for @authErrEmailShort.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get authErrEmailShort;

  /// No description provided for @authErrWeakPw.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters with a mix of letters and numbers.'**
  String get authErrWeakPw;

  /// No description provided for @authErrMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match. Check both fields.'**
  String get authErrMismatch;

  /// No description provided for @authCreatedTitle.
  ///
  /// In en, this message translates to:
  /// **'Account created!'**
  String get authCreatedTitle;

  /// No description provided for @authCreatedBody.
  ///
  /// In en, this message translates to:
  /// **'Next: confirm your email to open your household Space.'**
  String get authCreatedBody;

  /// No description provided for @authOpenConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Open confirmation'**
  String get authOpenConfirmation;

  /// No description provided for @authOfflineSignUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Network unavailable'**
  String get authOfflineSignUpTitle;

  /// No description provided for @authOfflineSignUp.
  ///
  /// In en, this message translates to:
  /// **'Connect to the internet to create your account.'**
  String get authOfflineSignUp;

  /// No description provided for @authHasAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get authHasAccount;

  /// No description provided for @authSignInLink.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authSignInLink;

  /// No description provided for @authForgotTitle.
  ///
  /// In en, this message translates to:
  /// **'Password Recovery'**
  String get authForgotTitle;

  /// No description provided for @authForgotHead.
  ///
  /// In en, this message translates to:
  /// **'Reset your password'**
  String get authForgotHead;

  /// No description provided for @authForgotSub.
  ///
  /// In en, this message translates to:
  /// **'Enter the email linked to your Rukn account and we’ll send a reset link.'**
  String get authForgotSub;

  /// No description provided for @authSendReset.
  ///
  /// In en, this message translates to:
  /// **'Send Reset Link'**
  String get authSendReset;

  /// No description provided for @authSending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get authSending;

  /// No description provided for @authResetSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset email sent'**
  String get authResetSentTitle;

  /// No description provided for @authResetSentPrefix.
  ///
  /// In en, this message translates to:
  /// **'We sent a password reset link to'**
  String get authResetSentPrefix;

  /// No description provided for @authResendReset.
  ///
  /// In en, this message translates to:
  /// **'Resend reset email'**
  String get authResendReset;

  /// No description provided for @authBackToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Back to Sign In'**
  String get authBackToSignIn;

  /// No description provided for @authResetResent.
  ///
  /// In en, this message translates to:
  /// **'Reset email resent. Please check your inbox.'**
  String get authResetResent;

  /// No description provided for @authOfflineForgot.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Connect to send a reset email.'**
  String get authOfflineForgot;

  /// No description provided for @authConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Email'**
  String get authConfirmTitle;

  /// No description provided for @authConfirmHead.
  ///
  /// In en, this message translates to:
  /// **'Check your inbox'**
  String get authConfirmHead;

  /// No description provided for @authConfirmPrefix.
  ///
  /// In en, this message translates to:
  /// **'We sent a confirmation link to'**
  String get authConfirmPrefix;

  /// No description provided for @authConfirmSuffix.
  ///
  /// In en, this message translates to:
  /// **'. Open the link to activate your account.'**
  String get authConfirmSuffix;

  /// No description provided for @authResendConfirm.
  ///
  /// In en, this message translates to:
  /// **'Resend confirmation email'**
  String get authResendConfirm;

  /// No description provided for @authConfirmResent.
  ///
  /// In en, this message translates to:
  /// **'Confirmation email resent. Check your inbox or spam folder.'**
  String get authConfirmResent;

  /// No description provided for @authConfirmResendErr.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t resend right now. Check your connection and try again.'**
  String get authConfirmResendErr;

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
  /// **'Settings · Shared households'**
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

  /// Spaces overview footer: signed-in identity
  ///
  /// In en, this message translates to:
  /// **'Signed in as {email}'**
  String signedInAs(String email);

  /// No description provided for @spacesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No household Spaces yet'**
  String get spacesEmptyTitle;

  /// No description provided for @spacesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Create a new Space for your home or enter a 6-character code to join an existing one.'**
  String get spacesEmptyBody;

  /// No description provided for @spacesErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load Spaces'**
  String get spacesErrorTitle;

  /// No description provided for @spacesErrorBody.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection and try again.'**
  String get spacesErrorBody;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @activeBadge.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get activeBadge;

  /// No description provided for @currencyPrefix.
  ///
  /// In en, this message translates to:
  /// **'Currency:'**
  String get currencyPrefix;

  /// No description provided for @codeLabel.
  ///
  /// In en, this message translates to:
  /// **'Code:'**
  String get codeLabel;

  /// No description provided for @inviteAction.
  ///
  /// In en, this message translates to:
  /// **'Invite'**
  String get inviteAction;

  /// No description provided for @switchAction.
  ///
  /// In en, this message translates to:
  /// **'Switch'**
  String get switchAction;

  /// No description provided for @switchSpaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch Space'**
  String get switchSpaceTitle;

  /// No description provided for @switchSpaceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap a household to make it active'**
  String get switchSpaceSubtitle;

  /// No description provided for @manageAll.
  ///
  /// In en, this message translates to:
  /// **'Manage all'**
  String get manageAll;

  /// No description provided for @joinWithCode.
  ///
  /// In en, this message translates to:
  /// **'Join with Code'**
  String get joinWithCode;

  /// No description provided for @createSpace.
  ///
  /// In en, this message translates to:
  /// **'Create Space'**
  String get createSpace;

  /// No description provided for @joinSpace.
  ///
  /// In en, this message translates to:
  /// **'Join Space'**
  String get joinSpace;

  /// No description provided for @joinSpaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Join a Space'**
  String get joinSpaceTitle;

  /// No description provided for @startHousehold.
  ///
  /// In en, this message translates to:
  /// **'Start a household Space'**
  String get startHousehold;

  /// No description provided for @startHouseholdBody.
  ///
  /// In en, this message translates to:
  /// **'Give your home a name and choose the currency for new purchases.'**
  String get startHouseholdBody;

  /// No description provided for @spaceNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Space name'**
  String get spaceNameLabel;

  /// No description provided for @spaceNameError.
  ///
  /// In en, this message translates to:
  /// **'Enter a Space name (at least 2 characters).'**
  String get spaceNameError;

  /// No description provided for @spaceNameEmpty.
  ///
  /// In en, this message translates to:
  /// **'Space name cannot be empty.'**
  String get spaceNameEmpty;

  /// No description provided for @currencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currencyLabel;

  /// No description provided for @currencyEgpName.
  ///
  /// In en, this message translates to:
  /// **'Egyptian £'**
  String get currencyEgpName;

  /// No description provided for @currencySarName.
  ///
  /// In en, this message translates to:
  /// **'Saudi ﷼'**
  String get currencySarName;

  /// No description provided for @currencyUsdName.
  ///
  /// In en, this message translates to:
  /// **'US Dollar'**
  String get currencyUsdName;

  /// No description provided for @editSpace.
  ///
  /// In en, this message translates to:
  /// **'Edit Space'**
  String get editSpace;

  /// No description provided for @editAction.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editAction;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @currencyChangeNote.
  ///
  /// In en, this message translates to:
  /// **'Changing currency applies to new purchases only.'**
  String get currencyChangeNote;

  /// No description provided for @editSpaceSaved.
  ///
  /// In en, this message translates to:
  /// **'Space details updated.'**
  String get editSpaceSaved;

  /// Edit Space currency-change confirmation dialog title
  ///
  /// In en, this message translates to:
  /// **'Change Space currency to {currency}?'**
  String currencyChangeDialogTitle(String currency);

  /// No description provided for @currencyDlgBefore.
  ///
  /// In en, this message translates to:
  /// **'Historical purchases will remain recorded in '**
  String get currencyDlgBefore;

  /// No description provided for @currencyDlgMiddle.
  ///
  /// In en, this message translates to:
  /// **' and will not be converted or rewritten. New checkouts will use '**
  String get currencyDlgMiddle;

  /// No description provided for @currencyDlgAfter.
  ///
  /// In en, this message translates to:
  /// **'.'**
  String get currencyDlgAfter;

  /// No description provided for @currencyChangeConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm Change'**
  String get currencyChangeConfirm;

  /// Create Space success view headline
  ///
  /// In en, this message translates to:
  /// **'{name} is ready'**
  String spaceReady(String name);

  /// No description provided for @spaceReadyBody.
  ///
  /// In en, this message translates to:
  /// **'It is now your active Space. Invite household members anytime using its 6-character code.'**
  String get spaceReadyBody;

  /// No description provided for @openSpaceHome.
  ///
  /// In en, this message translates to:
  /// **'Open Space Home'**
  String get openSpaceHome;

  /// No description provided for @inviteMembers.
  ///
  /// In en, this message translates to:
  /// **'Invite Members'**
  String get inviteMembers;

  /// No description provided for @enterJoinCode.
  ///
  /// In en, this message translates to:
  /// **'Enter join code'**
  String get enterJoinCode;

  /// No description provided for @enterJoinCodeBody.
  ///
  /// In en, this message translates to:
  /// **'Ask a household member for their 6-character Space code.'**
  String get enterJoinCodeBody;

  /// No description provided for @codeFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'6-character code'**
  String get codeFieldLabel;

  /// No description provided for @joinCodeHint.
  ///
  /// In en, this message translates to:
  /// **'MK8R4P'**
  String get joinCodeHint;

  /// No description provided for @joinInvalid.
  ///
  /// In en, this message translates to:
  /// **'That code wasn’t recognized. Check all 6 characters.'**
  String get joinInvalid;

  /// No description provided for @joinOffline.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Joining a Space requires an active connection.'**
  String get joinOffline;

  /// Join Space success view headline with the joined Space name
  ///
  /// In en, this message translates to:
  /// **'Joined {name}'**
  String joinedSpace(String name);

  /// No description provided for @joinedSpaceGeneric.
  ///
  /// In en, this message translates to:
  /// **'Joined Space'**
  String get joinedSpaceGeneric;

  /// No description provided for @joinedSpaceBody.
  ///
  /// In en, this message translates to:
  /// **'You now share the same inventory, shopping list, and purchase ledger—with equal permissions.'**
  String get joinedSpaceBody;

  /// No description provided for @spaceDetails.
  ///
  /// In en, this message translates to:
  /// **'Space Details'**
  String get spaceDetails;

  /// No description provided for @activeSpace.
  ///
  /// In en, this message translates to:
  /// **'Active Space'**
  String get activeSpace;

  /// Space Details members card title
  ///
  /// In en, this message translates to:
  /// **'Household Members ({count})'**
  String householdMembers(int count);

  /// No description provided for @membersEqual.
  ///
  /// In en, this message translates to:
  /// **'Everyone can view, update, and record purchases'**
  String get membersEqual;

  /// No description provided for @memberEqualAccess.
  ///
  /// In en, this message translates to:
  /// **'Member · Equal access'**
  String get memberEqualAccess;

  /// Space Details member row: marks the signed-in member
  ///
  /// In en, this message translates to:
  /// **'{name} (You)'**
  String memberYou(String name);

  /// No description provided for @leaveOrDelete.
  ///
  /// In en, this message translates to:
  /// **'Leave or delete Space'**
  String get leaveOrDelete;

  /// No description provided for @membershipTitle.
  ///
  /// In en, this message translates to:
  /// **'Membership & Removal'**
  String get membershipTitle;

  /// Membership screen leave card title
  ///
  /// In en, this message translates to:
  /// **'Leave {name}'**
  String leaveSpaceCard(String name);

  /// No description provided for @leaveSpaceCardBody.
  ///
  /// In en, this message translates to:
  /// **'Only removes you. Other members keep all items and history.'**
  String get leaveSpaceCardBody;

  /// No description provided for @leaveSpaceAction.
  ///
  /// In en, this message translates to:
  /// **'Leave Space'**
  String get leaveSpaceAction;

  /// No description provided for @deleteSpaceCard.
  ///
  /// In en, this message translates to:
  /// **'Delete Space Permanently'**
  String get deleteSpaceCard;

  /// No description provided for @deleteSpaceCardBody.
  ///
  /// In en, this message translates to:
  /// **'Removes inventory, shopping list, and purchase history for everyone.'**
  String get deleteSpaceCardBody;

  /// No description provided for @deleteSpaceAction.
  ///
  /// In en, this message translates to:
  /// **'Delete Space'**
  String get deleteSpaceAction;

  /// No description provided for @leaveSpaceDisabledCaption.
  ///
  /// In en, this message translates to:
  /// **'Owners delete the Space instead of leaving it.'**
  String get leaveSpaceDisabledCaption;

  /// No description provided for @deleteSpaceDisabledCaption.
  ///
  /// In en, this message translates to:
  /// **'Only the owner can delete this Space.'**
  String get deleteSpaceDisabledCaption;

  /// Leave confirmation dialog title
  ///
  /// In en, this message translates to:
  /// **'Leave {name}?'**
  String leaveConfirmTitle(String name);

  /// No description provided for @leaveConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'You will no longer see this Space’s inventory or ledger. You can rejoin later with an invitation code.'**
  String get leaveConfirmBody;

  /// Delete confirmation dialog title
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteConfirmTitle(String name);

  /// No description provided for @deleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes all items, price history, and member access. This cannot be undone.'**
  String get deleteConfirmBody;

  /// No description provided for @deleteForever.
  ///
  /// In en, this message translates to:
  /// **'Delete Forever'**
  String get deleteForever;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @invitationCode.
  ///
  /// In en, this message translates to:
  /// **'Invitation Code'**
  String get invitationCode;

  /// No description provided for @inviteBodyBefore.
  ///
  /// In en, this message translates to:
  /// **'Share this 6-character code with anyone in your home. They can enter it under '**
  String get inviteBodyBefore;

  /// No description provided for @inviteBodyAfter.
  ///
  /// In en, this message translates to:
  /// **' in Rukn.'**
  String get inviteBodyAfter;

  /// No description provided for @copyCode.
  ///
  /// In en, this message translates to:
  /// **'Copy Code'**
  String get copyCode;

  /// No description provided for @codeCopied.
  ///
  /// In en, this message translates to:
  /// **'Invitation code copied'**
  String get codeCopied;

  /// No description provided for @shareInvitation.
  ///
  /// In en, this message translates to:
  /// **'Share Invitation'**
  String get shareInvitation;

  /// Text handed to share_plus from Invite Members
  ///
  /// In en, this message translates to:
  /// **'Join my Rukn Space {name}! Use the invitation code {code} under Join Space in Rukn.'**
  String shareInviteText(String name, String code);

  /// No description provided for @spaceNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Space not found'**
  String get spaceNotFoundTitle;

  /// No description provided for @spaceNotFoundBody.
  ///
  /// In en, this message translates to:
  /// **'This Space may have been deleted, or you may have left it.'**
  String get spaceNotFoundBody;

  /// Owner remove-member confirmation dialog title
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String removeMemberTitle(String name);

  /// No description provided for @removeMemberBody.
  ///
  /// In en, this message translates to:
  /// **'They lose access to this Space’s inventory, shopping list, and ledger. You can invite them again later.'**
  String get removeMemberBody;

  /// No description provided for @removeMemberAction.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeMemberAction;

  /// No description provided for @noInviteCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'No invite code'**
  String get noInviteCodeTitle;

  /// No description provided for @noInviteCodeBody.
  ///
  /// In en, this message translates to:
  /// **'This Space has no invite code to share right now.'**
  String get noInviteCodeBody;

  /// Password reset success toast
  ///
  /// In en, this message translates to:
  /// **'Reset link sent to {email}'**
  String authResetSent(String email);

  /// No description provided for @offlineQueued.
  ///
  /// In en, this message translates to:
  /// **'Offline — will sync when back online'**
  String get offlineQueued;

  /// No description provided for @checkoutInvalidInput.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid price and quantity'**
  String get checkoutInvalidInput;

  /// Checkout success toast
  ///
  /// In en, this message translates to:
  /// **'{name} purchased'**
  String itemPurchased(String name);

  /// No description provided for @invTitle.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get invTitle;

  /// Inventory header subtitle: space name + total item count
  ///
  /// In en, this message translates to:
  /// **'{space} · {count,plural, =1{1 item} other{{count} items}}'**
  String invSubtitle(String space, int count);

  /// No description provided for @invAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get invAdd;

  /// No description provided for @invCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get invCategories;

  /// No description provided for @invSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search items...'**
  String get invSearchHint;

  /// No description provided for @invSortStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get invSortStatus;

  /// First category filter chip on Inventory
  ///
  /// In en, this message translates to:
  /// **'All ({count})'**
  String invAllChip(int count);

  /// Pending-sync banner on Inventory (offline queue depth)
  ///
  /// In en, this message translates to:
  /// **'{count,plural, =1{1 change queued for sync} other{{count} changes queued for sync}}'**
  String invQueuedSync(int count);

  /// No description provided for @offlineOk.
  ///
  /// In en, this message translates to:
  /// **'Offline OK'**
  String get offlineOk;

  /// No description provided for @statusInStock.
  ///
  /// In en, this message translates to:
  /// **'In Stock'**
  String get statusInStock;

  /// No description provided for @statusLowStock.
  ///
  /// In en, this message translates to:
  /// **'Low Stock'**
  String get statusLowStock;

  /// No description provided for @statusOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of Stock'**
  String get statusOutOfStock;

  /// No description provided for @onShoppingList.
  ///
  /// In en, this message translates to:
  /// **'On Shopping List'**
  String get onShoppingList;

  /// No description provided for @notOnShopping.
  ///
  /// In en, this message translates to:
  /// **'Not on Shopping'**
  String get notOnShopping;

  /// Item row subtitle segment when a unit is set
  ///
  /// In en, this message translates to:
  /// **'Qty: {qty} {unit}'**
  String invQtyPart(String qty, String unit);

  /// Item row subtitle segment without a unit
  ///
  /// In en, this message translates to:
  /// **'Qty: {qty}'**
  String invQtyPartBare(String qty);

  /// No description provided for @invEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your inventory is empty'**
  String get invEmptyTitle;

  /// No description provided for @invEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add household items to start tracking stock and building your shopping list automatically.'**
  String get invEmptyBody;

  /// No description provided for @invNoSearchTitle.
  ///
  /// In en, this message translates to:
  /// **'No matching items'**
  String get invNoSearchTitle;

  /// No description provided for @invNoSearchBody.
  ///
  /// In en, this message translates to:
  /// **'Try another item name or clear your search filter.'**
  String get invNoSearchBody;

  /// Empty state when the selected category has no items
  ///
  /// In en, this message translates to:
  /// **'No items in {name}'**
  String invNoCatTitle(String name);

  /// Checkout was queued for replay while offline
  ///
  /// In en, this message translates to:
  /// **'Offline — {name} saved, will sync when back online'**
  String offlineSavedQueued(String name);

  /// No description provided for @invNoCatBody.
  ///
  /// In en, this message translates to:
  /// **'Items assigned to {name} will appear here.'**
  String invNoCatBody(String name);

  /// No description provided for @addItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get addItemTitle;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @newCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get newCategoryTitle;

  /// No description provided for @renameCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename category'**
  String get renameCategoryTitle;

  /// Generic load failure with the technical error appended
  ///
  /// In en, this message translates to:
  /// **'Could not load: {error}'**
  String loadFailed(String error);

  /// Purchase history load failure
  ///
  /// In en, this message translates to:
  /// **'Could not load history: {error}'**
  String loadFailedHistory(String error);

  /// Price history load failure
  ///
  /// In en, this message translates to:
  /// **'Could not load price history: {error}'**
  String loadFailedPriceHistory(String error);

  /// No description provided for @itemNameFallback.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get itemNameFallback;

  /// No description provided for @spaceNameHint.
  ///
  /// In en, this message translates to:
  /// **'Maadi Apartment'**
  String get spaceNameHint;

  /// No description provided for @addFirstItem.
  ///
  /// In en, this message translates to:
  /// **'Add First Item'**
  String get addFirstItem;

  /// No description provided for @hintInvToggle.
  ///
  /// In en, this message translates to:
  /// **'Tap the status pill to cycle Out → Low → In — anything not In lands on the Shopping List. Tap a row to open item details.'**
  String get hintInvToggle;

  /// No description provided for @uncategorized.
  ///
  /// In en, this message translates to:
  /// **'Uncategorized'**
  String get uncategorized;

  /// No description provided for @addTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Inventory Item'**
  String get addTitle;

  /// No description provided for @editTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Item'**
  String get editTitle;

  /// No description provided for @itemDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Item Details'**
  String get itemDetailsTitle;

  /// No description provided for @itemNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Item name'**
  String get itemNameLabel;

  /// No description provided for @itemNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Greek Yogurt'**
  String get itemNameHint;

  /// No description provided for @itemNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Item name is required.'**
  String get itemNameRequired;

  /// No description provided for @itemNameEmpty.
  ///
  /// In en, this message translates to:
  /// **'Item name cannot be empty.'**
  String get itemNameEmpty;

  /// No description provided for @categoryFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get categoryFieldLabel;

  /// No description provided for @manageAction.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get manageAction;

  /// No description provided for @quantityLabel.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantityLabel;

  /// No description provided for @unitLabel.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unitLabel;

  /// No description provided for @thresholdLabel.
  ///
  /// In en, this message translates to:
  /// **'Low-stock threshold'**
  String get thresholdLabel;

  /// Helper under the threshold field (echoes the entered qty/unit)
  ///
  /// In en, this message translates to:
  /// **'At or below {qty} {unit}, item moves to Low Stock & Shopping List.'**
  String thresholdHelper(String qty, String unit);

  /// No description provided for @priorityFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get priorityFieldLabel;

  /// No description provided for @priorityUrgentLabel.
  ///
  /// In en, this message translates to:
  /// **'Urgent'**
  String get priorityUrgentLabel;

  /// No description provided for @priorityEssentialLabel.
  ///
  /// In en, this message translates to:
  /// **'Essential'**
  String get priorityEssentialLabel;

  /// No description provided for @priorityOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get priorityOptionalLabel;

  /// No description provided for @saveItem.
  ///
  /// In en, this message translates to:
  /// **'Save Item'**
  String get saveItem;

  /// Add-item success banner when a category was picked
  ///
  /// In en, this message translates to:
  /// **'{name} saved to {category}.'**
  String itemSavedTo(String name, String category);

  /// Add-item success banner without a category
  ///
  /// In en, this message translates to:
  /// **'{name} saved.'**
  String itemSaved(String name);

  /// No description provided for @savedOffline.
  ///
  /// In en, this message translates to:
  /// **'Saved locally. Will sync when back online.'**
  String get savedOffline;

  /// No description provided for @saveItemFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save item right now. Try again.'**
  String get saveItemFailed;

  /// No description provided for @saveChangesFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save changes. Try again.'**
  String get saveChangesFailed;

  /// No description provided for @changesSaved.
  ///
  /// In en, this message translates to:
  /// **'Changes saved.'**
  String get changesSaved;

  /// No description provided for @currentQtyLabel.
  ///
  /// In en, this message translates to:
  /// **'Current quantity'**
  String get currentQtyLabel;

  /// No description provided for @decreaseQty.
  ///
  /// In en, this message translates to:
  /// **'Decrease quantity'**
  String get decreaseQty;

  /// No description provided for @increaseQty.
  ///
  /// In en, this message translates to:
  /// **'Increase quantity'**
  String get increaseQty;

  /// No description provided for @shoppingNoticeA.
  ///
  /// In en, this message translates to:
  /// **'Included on the Shopping List automatically while status is '**
  String get shoppingNoticeA;

  /// No description provided for @shoppingNoticeB.
  ///
  /// In en, this message translates to:
  /// **' or '**
  String get shoppingNoticeB;

  /// No description provided for @lastPurchaseLabel.
  ///
  /// In en, this message translates to:
  /// **'Last purchase · Price history'**
  String get lastPurchaseLabel;

  /// No description provided for @deleteItemAction.
  ///
  /// In en, this message translates to:
  /// **'Delete Item'**
  String get deleteItemAction;

  /// In-page delete confirmation body on Item Details
  ///
  /// In en, this message translates to:
  /// **'Removes this item from {space}’s inventory. Past purchase records remain in History.'**
  String deleteItemBody(String space);

  /// No description provided for @deleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteAction;

  /// No description provided for @itemNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Item not found'**
  String get itemNotFoundTitle;

  /// No description provided for @itemNotFoundBody.
  ///
  /// In en, this message translates to:
  /// **'This item may have been deleted, or it no longer belongs to this Space.'**
  String get itemNotFoundBody;

  /// No description provided for @goBackInventory.
  ///
  /// In en, this message translates to:
  /// **'Back to Inventory'**
  String get goBackInventory;

  /// No description provided for @newAction.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newAction;

  /// No description provided for @categoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesTitle;

  /// Category card item count
  ///
  /// In en, this message translates to:
  /// **'{count,plural, =1{1 item} other{{count} items}}'**
  String catItemsCount(int count);

  /// No description provided for @editCategoryTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String editCategoryTooltip(String name);

  /// No description provided for @deleteCategoryTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}'**
  String deleteCategoryTooltip(String name);

  /// No description provided for @addEditCategory.
  ///
  /// In en, this message translates to:
  /// **'Add or Edit Category'**
  String get addEditCategory;

  /// No description provided for @categoryNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Category name'**
  String get categoryNameLabel;

  /// No description provided for @iconColorLabel.
  ///
  /// In en, this message translates to:
  /// **'Icon & color'**
  String get iconColorLabel;

  /// No description provided for @categoryNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Category name is required.'**
  String get categoryNameRequired;

  /// Delete confirmation body when items still use the category
  ///
  /// In en, this message translates to:
  /// **'{count,plural, =1{1 item currently uses this category. Move or edit that item first, or confirm if you want to remove the category label.} other{{count} items currently use this category. Move or edit those items first, or confirm if you want to remove the category label.}}'**
  String catDeleteUsedBody(int count);

  /// No description provided for @catDeleteEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'No items use this category. Deleting it will remove it from your Space.'**
  String get catDeleteEmptyBody;

  /// No description provided for @deleteCategoryAction.
  ///
  /// In en, this message translates to:
  /// **'Delete Category'**
  String get deleteCategoryAction;

  /// No description provided for @offlineQueuedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Offline — will sync when back online'**
  String get offlineQueuedSnackbar;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @shopTitle.
  ///
  /// In en, this message translates to:
  /// **'Shopping List'**
  String get shopTitle;

  /// B5 list header subtitle under the title
  ///
  /// In en, this message translates to:
  /// **'{space} · Auto-derived'**
  String shopSubtitle(String space);

  /// No description provided for @derivedBadge.
  ///
  /// In en, this message translates to:
  /// **'Derived'**
  String get derivedBadge;

  /// Summary-card sub-line urgent count
  ///
  /// In en, this message translates to:
  /// **'{count,plural, =1{1 Urgent} other{{count} Urgent}}'**
  String shopUrgentCount(int count);

  /// No description provided for @tapAnyItem.
  ///
  /// In en, this message translates to:
  /// **'Tap any item to checkout'**
  String get tapAnyItem;

  /// B5 shopping filter chip
  ///
  /// In en, this message translates to:
  /// **'All ({count})'**
  String shopAllChip(int count);

  /// B5 shopping filter chip
  ///
  /// In en, this message translates to:
  /// **'Urgent ({count})'**
  String shopUrgentChip(int count);

  /// B5 shopping filter chip
  ///
  /// In en, this message translates to:
  /// **'Out of Stock ({count})'**
  String shopOutChip(int count);

  /// B5 shopping filter chip
  ///
  /// In en, this message translates to:
  /// **'Low Stock ({count})'**
  String shopLowChip(int count);

  /// B5 item-card meta line; design's numeric threshold omitted (no column)
  ///
  /// In en, this message translates to:
  /// **'Remaining: {remaining} · Why: {why}'**
  String shopCardMeta(String remaining, String why);

  /// B5 pending-sync banner (queue count)
  ///
  /// In en, this message translates to:
  /// **'{count,plural, =1{1 purchase queued for sync} other{{count} purchases queued for sync}}'**
  String shopQueuedSync(int count);

  /// No description provided for @shopEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Everything is stocked'**
  String get shopEmptyTitle;

  /// No description provided for @shopEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Items appear here automatically when their inventory status becomes LOW STOCK or OUT OF STOCK.'**
  String get shopEmptyBody;

  /// No description provided for @reviewInventory.
  ///
  /// In en, this message translates to:
  /// **'Review Inventory'**
  String get reviewInventory;

  /// No description provided for @checkoutItemLabel.
  ///
  /// In en, this message translates to:
  /// **'Checkout Item'**
  String get checkoutItemLabel;

  /// Checkout sheet item meta; design's threshold omitted (no column)
  ///
  /// In en, this message translates to:
  /// **'{category} · Current: {current}'**
  String checkoutMeta(String category, String current);

  /// No description provided for @actualPurchasePrice.
  ///
  /// In en, this message translates to:
  /// **'Actual Purchase Price'**
  String get actualPurchasePrice;

  /// No description provided for @priceInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid purchase price greater than 0.'**
  String get priceInvalid;

  /// Checkout sheet quantity-bought label
  ///
  /// In en, this message translates to:
  /// **'Qty Bought ({unit})'**
  String qtyBoughtWithUnit(String unit);

  /// Checkout sheet updated remaining-quantity label
  ///
  /// In en, this message translates to:
  /// **'Updated Qty ({unit})'**
  String updatedQtyWithUnit(String unit);

  /// No description provided for @qtyInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter qty > 0.'**
  String get qtyInvalid;

  /// No description provided for @resultingStatus.
  ///
  /// In en, this message translates to:
  /// **'Resulting Inventory Status'**
  String get resultingStatus;

  /// No description provided for @leavesShoppingList.
  ///
  /// In en, this message translates to:
  /// **'Leaves Shopping List'**
  String get leavesShoppingList;

  /// No description provided for @confirmPurchase.
  ///
  /// In en, this message translates to:
  /// **'Confirm Purchase'**
  String get confirmPurchase;

  /// No description provided for @checkoutOfflineBanner.
  ///
  /// In en, this message translates to:
  /// **'Network unavailable. Purchase will save locally and sync automatically.'**
  String get checkoutOfflineBanner;

  /// No description provided for @checkoutFailBanner.
  ///
  /// In en, this message translates to:
  /// **'Could not record purchase. Please try again.'**
  String get checkoutFailBanner;

  /// Post-checkout confirmation (no B5 purchase-summary screen in approved scope)
  ///
  /// In en, this message translates to:
  /// **'{name} purchased'**
  String purchasedSnackbar(String name);

  /// No description provided for @arrangeByCategory.
  ///
  /// In en, this message translates to:
  /// **'Group by category'**
  String get arrangeByCategory;

  /// No description provided for @arrangeByPriority.
  ///
  /// In en, this message translates to:
  /// **'Sort by priority'**
  String get arrangeByPriority;

  /// Item details load failure
  ///
  /// In en, this message translates to:
  /// **'Could not load item: {error}'**
  String loadFailedItem(String error);

  /// Categories screen load failure
  ///
  /// In en, this message translates to:
  /// **'Could not load categories: {error}'**
  String loadFailedCategories(String error);

  /// Activity feed load failure
  ///
  /// In en, this message translates to:
  /// **'Could not load activity: {error}'**
  String loadFailedActivity(String error);

  /// No description provided for @langNameEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get langNameEnglish;

  /// No description provided for @langNameArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get langNameArabic;

  /// No description provided for @aboutBrand.
  ///
  /// In en, this message translates to:
  /// **'Rukn (ركن)'**
  String get aboutBrand;

  /// Home space list load failure
  ///
  /// In en, this message translates to:
  /// **'Could not load spaces: {error}'**
  String loadFailedSpaces(String error);

  /// Home inventory items load failure
  ///
  /// In en, this message translates to:
  /// **'Could not load items: {error}'**
  String loadFailedItems(String error);

  /// No description provided for @catEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No categories yet.'**
  String get catEmptyTitle;

  /// No description provided for @noSpaceTitle.
  ///
  /// In en, this message translates to:
  /// **'No space yet'**
  String get noSpaceTitle;

  /// No description provided for @invNoSpaceBody.
  ///
  /// In en, this message translates to:
  /// **'Inventory lives inside a space. Create your home’s corner or join your partner’s first.'**
  String get invNoSpaceBody;

  /// No description provided for @openSpacesAction.
  ///
  /// In en, this message translates to:
  /// **'Open spaces'**
  String get openSpacesAction;

  /// No description provided for @activityLatest50.
  ///
  /// In en, this message translates to:
  /// **'Latest 50 events'**
  String get activityLatest50;

  /// No description provided for @activityToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get activityToday;

  /// No description provided for @activityYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get activityYesterday;

  /// No description provided for @activityNoTitle.
  ///
  /// In en, this message translates to:
  /// **'No activity yet'**
  String get activityNoTitle;

  /// No description provided for @activityNoBody.
  ///
  /// In en, this message translates to:
  /// **'When household members add, edit, or purchase items in this Space, a chronological record appears here.'**
  String get activityNoBody;

  /// No description provided for @openInventory.
  ///
  /// In en, this message translates to:
  /// **'Open Inventory'**
  String get openInventory;

  /// No description provided for @activityNoSpaceTitle.
  ///
  /// In en, this message translates to:
  /// **'No Space selected'**
  String get activityNoSpaceTitle;

  /// No description provided for @activityNoSpaceBody.
  ///
  /// In en, this message translates to:
  /// **'Activity is scoped to an active household Space. Choose or create a Space to view its record.'**
  String get activityNoSpaceBody;

  /// No description provided for @chooseSpace.
  ///
  /// In en, this message translates to:
  /// **'Choose Space'**
  String get chooseSpace;

  /// No description provided for @eventAdded.
  ///
  /// In en, this message translates to:
  /// **'{actor} added {item}'**
  String eventAdded(String actor, String item);

  /// No description provided for @eventEdited.
  ///
  /// In en, this message translates to:
  /// **'{actor} changed {item} to {status}'**
  String eventEdited(String actor, String item, String status);

  /// No description provided for @eventPurchased.
  ///
  /// In en, this message translates to:
  /// **'{actor} purchased {item}'**
  String eventPurchased(String actor, String item);

  /// No description provided for @eventMemberJoined.
  ///
  /// In en, this message translates to:
  /// **'{actor} joined {space}'**
  String eventMemberJoined(String actor, String space);

  /// No description provided for @eventRemovedNote.
  ///
  /// In en, this message translates to:
  /// **'Item removed from inventory'**
  String get eventRemovedNote;

  /// No description provided for @equalMemberNote.
  ///
  /// In en, this message translates to:
  /// **'Equal household member'**
  String get equalMemberNote;

  /// No description provided for @showingUpTo50.
  ///
  /// In en, this message translates to:
  /// **'Showing up to 50 most recent events for {space}.'**
  String showingUpTo50(String space);

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Personal preferences for {name}'**
  String notificationsSubtitle(String name);

  /// No description provided for @priorityFilter.
  ///
  /// In en, this message translates to:
  /// **'Priority Filter'**
  String get priorityFilter;

  /// No description provided for @urgentOnlyTitle.
  ///
  /// In en, this message translates to:
  /// **'URGENT-only notifications'**
  String get urgentOnlyTitle;

  /// No description provided for @urgentOnlyBody.
  ///
  /// In en, this message translates to:
  /// **'Suppresses non-urgent events. Refers to item purchase priority (URGENT), not stock status.'**
  String get urgentOnlyBody;

  /// No description provided for @mutePerSpace.
  ///
  /// In en, this message translates to:
  /// **'Mute per Space'**
  String get mutePerSpace;

  /// No description provided for @independent.
  ///
  /// In en, this message translates to:
  /// **'Independent'**
  String get independent;

  /// No description provided for @activeNotifications.
  ///
  /// In en, this message translates to:
  /// **'Active notifications'**
  String get activeNotifications;

  /// No description provided for @muted.
  ///
  /// In en, this message translates to:
  /// **'Muted'**
  String get muted;

  /// No description provided for @muteInfo.
  ///
  /// In en, this message translates to:
  /// **'Muting silences alerts for that Space only. You remain an equal household member and still see all activity in the feed.'**
  String get muteInfo;

  /// No description provided for @pushTitle.
  ///
  /// In en, this message translates to:
  /// **'Push Notifications'**
  String get pushTitle;

  /// No description provided for @planned.
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get planned;

  /// No description provided for @pushBody.
  ///
  /// In en, this message translates to:
  /// **'Push delivery is a planned future capability and is not required to use Rukn. When available, it will cover these four events:'**
  String get pushBody;

  /// No description provided for @pushItemAdded.
  ///
  /// In en, this message translates to:
  /// **'Item added'**
  String get pushItemAdded;

  /// No description provided for @pushItemEdited.
  ///
  /// In en, this message translates to:
  /// **'Item edited'**
  String get pushItemEdited;

  /// No description provided for @pushItemPurchased.
  ///
  /// In en, this message translates to:
  /// **'Item purchased'**
  String get pushItemPurchased;

  /// No description provided for @pushMemberJoined.
  ///
  /// In en, this message translates to:
  /// **'Member joined'**
  String get pushMemberJoined;

  /// No description provided for @prefsSaved.
  ///
  /// In en, this message translates to:
  /// **'Preferences saved to your account.'**
  String get prefsSaved;

  /// No description provided for @prefSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save preference. Check connection and try again.'**
  String get prefSaveFailed;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Account & personal preferences'**
  String get settingsSubtitle;

  /// No description provided for @accountGroup.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountGroup;

  /// No description provided for @emailPassword.
  ///
  /// In en, this message translates to:
  /// **'Email & Password'**
  String get emailPassword;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @googleSignIn.
  ///
  /// In en, this message translates to:
  /// **'Google Sign-In'**
  String get googleSignIn;

  /// No description provided for @preferencesGroup.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get preferencesGroup;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @notificationPrefs.
  ///
  /// In en, this message translates to:
  /// **'Notification Preferences'**
  String get notificationPrefs;

  /// No description provided for @activeHouseholdSpace.
  ///
  /// In en, this message translates to:
  /// **'Active Household Space'**
  String get activeHouseholdSpace;

  /// No description provided for @manageSpaceBody.
  ///
  /// In en, this message translates to:
  /// **'Manage Space name, currency & members'**
  String get manageSpaceBody;

  /// No description provided for @aboutRukn.
  ///
  /// In en, this message translates to:
  /// **'About Rukn'**
  String get aboutRukn;

  /// No description provided for @aboutBody.
  ///
  /// In en, this message translates to:
  /// **'Shared household inventory & price ledger'**
  String get aboutBody;

  /// No description provided for @signOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out of Rukn?'**
  String get signOutTitle;

  /// No description provided for @signOutBody.
  ///
  /// In en, this message translates to:
  /// **'You will be signed out on this device. Your account, household Spaces, and purchase history remain safely preserved.'**
  String get signOutBody;

  /// No description provided for @signOutBusy.
  ///
  /// In en, this message translates to:
  /// **'Signing out...'**
  String get signOutBusy;

  /// No description provided for @languageAppearance.
  ///
  /// In en, this message translates to:
  /// **'Language & Theme'**
  String get languageAppearance;

  /// No description provided for @personalPrefs.
  ///
  /// In en, this message translates to:
  /// **'Personal app preferences'**
  String get personalPrefs;

  /// No description provided for @langEnglishBody.
  ///
  /// In en, this message translates to:
  /// **'Left-to-right (LTR) layout'**
  String get langEnglishBody;

  /// No description provided for @langArabicBody.
  ///
  /// In en, this message translates to:
  /// **'Switches interface to Arabic RTL'**
  String get langArabicBody;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLightBody.
  ///
  /// In en, this message translates to:
  /// **'Warm cream & deep sage'**
  String get themeLightBody;

  /// No description provided for @themeDarkBody.
  ///
  /// In en, this message translates to:
  /// **'Deep neutral dark theme'**
  String get themeDarkBody;

  /// No description provided for @themeSystemBody.
  ///
  /// In en, this message translates to:
  /// **'Follow device appearance'**
  String get themeSystemBody;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @profilePhotoPlanned.
  ///
  /// In en, this message translates to:
  /// **'Profile photo upload: Planned'**
  String get profilePhotoPlanned;

  /// No description provided for @accountDetails.
  ///
  /// In en, this message translates to:
  /// **'Account Details'**
  String get accountDetails;

  /// No description provided for @displayName.
  ///
  /// In en, this message translates to:
  /// **'Display Name'**
  String get displayName;

  /// No description provided for @signInMethod.
  ///
  /// In en, this message translates to:
  /// **'Sign-in Method'**
  String get signInMethod;

  /// No description provided for @householdSpaces.
  ///
  /// In en, this message translates to:
  /// **'Household Spaces'**
  String get householdSpaces;

  /// No description provided for @spaceNamesBody.
  ///
  /// In en, this message translates to:
  /// **'Space names & currencies are managed in Spaces.'**
  String get spaceNamesBody;

  /// No description provided for @openSpaces.
  ///
  /// In en, this message translates to:
  /// **'Open Spaces'**
  String get openSpaces;

  /// No description provided for @nameEmpty.
  ///
  /// In en, this message translates to:
  /// **'Display name cannot be empty.'**
  String get nameEmpty;

  /// No description provided for @emailIdentifier.
  ///
  /// In en, this message translates to:
  /// **'Email (Account Identifier)'**
  String get emailIdentifier;

  /// No description provided for @emailReadonlyBody.
  ///
  /// In en, this message translates to:
  /// **'Email changes are not supported in this version.'**
  String get emailReadonlyBody;

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully.'**
  String get profileSaved;

  /// No description provided for @profileFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save profile. Please try again.'**
  String get profileFailed;

  /// No description provided for @someone.
  ///
  /// In en, this message translates to:
  /// **'Someone'**
  String get someone;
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
