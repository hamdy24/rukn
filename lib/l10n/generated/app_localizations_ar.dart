// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'ركن';

  @override
  String get homePlaceholder =>
      'هيكل التطبيق جاهز — ستأتي الشاشات في المراحل القادمة.';

  @override
  String get languageToggle => 'English';

  @override
  String get walkSkip => 'تخطي';

  @override
  String get walkNext => 'التالي';

  @override
  String get walkGetStarted => 'ابدأ الآن';

  @override
  String walkStep(int n) {
    return 'الخطوة $n من 4';
  }

  @override
  String get walk1Title => 'مرحباً بك في ركن';

  @override
  String get walk1Body =>
      'سجل مشترك وهادئ لما في المنزل، وما يحتاج للشراء، وما تم دفعه—مصمم للأزواج والعائلات والسكن المشترك.';

  @override
  String get walk2Title => 'القائمة تكتب نفسها';

  @override
  String get walk2Body =>
      'عند تحديد أي صنف كـ منخفض أو نفد، يظهر تلقائياً في قائمة التسوق—حتى بدون اتصال بالإنترنت.';

  @override
  String get walk3Title => 'سجل أسعار لا ينسى';

  @override
  String get walk3Body =>
      'سجل الأسعار الفعلية عند الدفع لبناء سجل مشتريات دائم ومتابعة تغير الأسعار بمرور الوقت.';

  @override
  String get walk4Title => 'شارك منزلك مع عائلتك';

  @override
  String get walk4Body =>
      'أنشئ مساحة لمنزلك، وادعُ أفراد الأسرة أو شركاء السكن، ونسّق التسوق بصلاحيات متساوية للجميع.';

  @override
  String get walkMockSharedHome => 'بيت مشترك';

  @override
  String get walkMockMembers => '٣ أفراد';

  @override
  String get walkMockPantry => 'المخزن';

  @override
  String get walkMockMarket => 'التسوق';

  @override
  String get walkMockLedger => 'السجل';

  @override
  String get walkMockMilk => 'حليب كامل الدسم · ٢ لتر';

  @override
  String get walkMockDairyPantry => 'ألبان · المخزن';

  @override
  String get walkMockOutOfStock => 'نفد';

  @override
  String get walkMockOliveOil => 'زيت زيتون · ١ لتر';

  @override
  String get walkMockLowLeft => 'المخزن · ٠٫٢ لتر متبقي';

  @override
  String get walkMockLowStock => 'منخفض';

  @override
  String get walkMockListReady => 'قائمة التسوق · ٢ أصناف جاهزة';

  @override
  String get walkMockAuto => 'تلقائي';

  @override
  String get walkMockPaid => 'عند الدفع';

  @override
  String get walkMockSpaceName => 'منزل المنصور';

  @override
  String get walkMockSpaceLine => 'مساحة منزلية · EGP';

  @override
  String get walkMockEqual => 'صلاحيات متساوية';

  @override
  String get walkMockInvite => '+ دعوة عضو';

  @override
  String get authBack => 'رجوع';

  @override
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String get hidePassword => 'إخفاء كلمة المرور';

  @override
  String get authOr => 'أو';

  @override
  String get authComingSoon => 'قريباً';

  @override
  String get authGoogleSignIn => 'المتابعة عبر Google';

  @override
  String get authGoogleSignUp => 'المتابعة عبر Google';

  @override
  String get authErrTitle => 'حدث خطأ ما';

  @override
  String get authErrBody => 'حاول مرة أخرى بعد قليل.';

  @override
  String get authSignInHead => 'مرحباً بعودتك';

  @override
  String get authSignInSub => 'سجّل الدخول لفتح مساحة منزلك المشتركة.';

  @override
  String get authSignInAction => 'تسجيل الدخول';

  @override
  String get authSignInBusy => 'جاري الدخول…';

  @override
  String get authEmailLabel => 'البريد الإلكتروني';

  @override
  String get authEmailHint => 'omar@almansour.home';

  @override
  String get authPwLabel => 'كلمة المرور';

  @override
  String get authPwHint => '••••••••';

  @override
  String get authForgotLink => 'نسيت كلمة المرور؟';

  @override
  String get authErrEmailInvalid => 'أدخل بريداً إلكترونياً صحيحاً.';

  @override
  String get authErrEmailRequired => 'البريد الإلكتروني مطلوب.';

  @override
  String get authErrPwRequired => 'كلمة المرور مطلوبة.';

  @override
  String get authWrongCreds => 'البريد أو كلمة المرور غير صحيحة';

  @override
  String get authWrongCredsBody => 'تأكد من بياناتك أو أعد تعيين كلمة المرور.';

  @override
  String get authFailTitle => 'تعذّر تسجيل الدخول الآن';

  @override
  String get authFailBody =>
      'انقطعت محاولة تسجيل الدخول. حاول مرة أخرى بعد قليل.';

  @override
  String get authOfflineTitle => 'لا يوجد اتصال بالإنترنت';

  @override
  String get authOfflineSignIn =>
      'يتطلب تسجيل الدخول اتصالاً مرة واحدة، وبعدها يعمل ركن دون إنترنت.';

  @override
  String get authNewHere => 'مستخدم جديد؟';

  @override
  String get authCreateAccountLink => 'إنشاء حساب';

  @override
  String get authSignUpTitle => 'إنشاء حساب';

  @override
  String get authSignUpHead => 'انضم إلى منزلك';

  @override
  String get authSignUpSub =>
      'أنشئ حسابك لبدء مساحة منزلية مشتركة أو الانضمام إليها.';

  @override
  String get authFullNameLabel => 'الاسم الكامل';

  @override
  String get authFullNameHint => 'ليلى المنصور';

  @override
  String get authRegEmailHint => 'layla@almansour.home';

  @override
  String get authRegPwHint => '٨ أحرف على الأقل';

  @override
  String get authPw2Label => 'تأكيد كلمة المرور';

  @override
  String get authPw2Hint => 'أعد إدخال كلمة المرور';

  @override
  String get authSignUpAction => 'إنشاء الحساب';

  @override
  String get authSignUpBusy => 'جاري إنشاء الحساب…';

  @override
  String get authErrEmailShort => 'أدخل بريداً إلكترونياً صحيحاً.';

  @override
  String get authErrWeakPw => 'استخدم ٨ أحرف على الأقل مع أرقام وحروف.';

  @override
  String get authErrMismatch => 'كلمتا المرور غير متطابقتين.';

  @override
  String get authCreatedTitle => 'تم إنشاء الحساب!';

  @override
  String get authCreatedBody =>
      'الخطوة التالية: أكّد بريدك الإلكتروني لفتح مساحة منزلك.';

  @override
  String get authOpenConfirmation => 'فتح تأكيد البريد';

  @override
  String get authOfflineSignUpTitle => 'الشبكة غير متاحة';

  @override
  String get authOfflineSignUp => 'اتصل بالإنترنت لإنشاء حسابك.';

  @override
  String get authHasAccount => 'لديك حساب بالفعل؟';

  @override
  String get authSignInLink => 'تسجيل الدخول';

  @override
  String get authForgotTitle => 'استعادة كلمة المرور';

  @override
  String get authForgotHead => 'أعد تعيين كلمة المرور';

  @override
  String get authForgotSub =>
      'أدخل البريد الإلكتروني المرتبط بحسابك وسنرسل رابط إعادة التعيين.';

  @override
  String get authSendReset => 'إرسال رابط الاستعادة';

  @override
  String get authSending => 'جارٍ الإرسال…';

  @override
  String get authResetSentTitle => 'تم إرسال رابط إعادة التعيين';

  @override
  String get authResetSentPrefix => 'أرسلنا رابط استعادة كلمة المرور إلى';

  @override
  String get authResendReset => 'إعادة إرسال البريد';

  @override
  String get authBackToSignIn => 'العودة لتسجيل الدخول';

  @override
  String get authResetResent => 'تمت إعادة إرسال البريد. تحقق من صندوق الوارد.';

  @override
  String get authOfflineForgot =>
      'لا يوجد اتصال بالإنترنت. اتصل بالإنترنت لإرسال البريد.';

  @override
  String get authConfirmTitle => 'تأكيد البريد الإلكتروني';

  @override
  String get authConfirmHead => 'تحقق من بريدك الإلكتروني';

  @override
  String get authConfirmPrefix => 'أرسلنا رابط التفعيل إلى';

  @override
  String get authConfirmSuffix => ' لتفعيل حسابك.';

  @override
  String get authResendConfirm => 'إعادة إرسال البريد';

  @override
  String get authConfirmResent =>
      'تمت إعادة إرسال البريد. تحقق من صندوق الوارد أو الرسائل غير المرغوب فيها.';

  @override
  String get authConfirmResendErr =>
      'تعذّرت إعادة الإرسال الآن. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get stampIn => 'متوفر';

  @override
  String get stampLow => 'قليل';

  @override
  String get stampOut => 'نفد';

  @override
  String get stampAllIn => 'كله متوفر';

  @override
  String get priorityUrgent => 'عاجل';

  @override
  String get priorityEssential => 'أساسي';

  @override
  String get priorityOptional => 'اختياري';

  @override
  String get neededNow => 'مطلوب الآن';

  @override
  String get hintNeeded =>
      'علّم صنفًا بحالة نفد أو قليل في المخزون ليظهر هنا — وفي التسوق — تلقائيًا.';

  @override
  String get hintDismiss => 'إخفاء';

  @override
  String get fullyStocked => 'المخزون مكتمل — لا شيء مطلوب حاليًا.';

  @override
  String seeAllInShopping(int count) {
    return 'عرض الكل ($count) في التسوق';
  }

  @override
  String get addAnItem => 'إضافة صنف';

  @override
  String get basketTotal => 'إجمالي السلة';

  @override
  String get estimatedBasketTotal => 'الإجمالي التقديري للسلة';

  @override
  String get emptyCornerTitle => 'ركنك فارغ';

  @override
  String get emptyCornerBody =>
      'أنشئ مساحة منزلك أو انضم إلى مساحة شريكك برمز دعوة — تبدأ القائمة والدفتر من هناك.';

  @override
  String get createOrJoinSpace => 'أنشئ مساحة أو انضم إلى واحدة';

  @override
  String get aroundTheHome => 'في المنزل';

  @override
  String get spacesTitle => 'المساحات';

  @override
  String get spacesSubtitle => 'الإعدادات · المنازل المشتركة';

  @override
  String get activityTitle => 'النشاط';

  @override
  String get activitySubtitle => 'تغييرات وتنبيهات الجميع';

  @override
  String get replayTitle => 'إعادة المقدمة';

  @override
  String get replaySubtitle => 'شاهد كيف يعمل ركن من جديد';

  @override
  String get moreOptions => 'خيارات أخرى';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navInventory => 'المخزون';

  @override
  String get navShopping => 'التسوق';

  @override
  String get navHistory => 'السجل';

  @override
  String shoppingLastPrice(String price) {
    return 'آخر $price';
  }

  @override
  String get synced => 'متزامن';

  @override
  String syncQueued(int count) {
    return '$count في الانتظار';
  }

  @override
  String get derivedFromLowOut => 'مشتق من الأصناف المنخفضة والنافدة';

  @override
  String itemsReadyForShopping(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صنف جاهز للتسوق',
      many: '$count صنفًا جاهزًا للتسوق',
      few: '$count أصناف جاهزة للتسوق',
      two: '$count صنفان جاهزان للتسوق',
      one: '$count صنف جاهز للتسوق',
      zero: '$count أصناف جاهزة للتسوق',
    );
    return '$_temp0';
  }

  @override
  String get openList => 'عرض القائمة';

  @override
  String get recentlyUpdated => 'المحدثة مؤخراً';

  @override
  String viewAllCount(int count) {
    return 'عرض الكل ($count)';
  }

  @override
  String get householdUpdates => 'تحديثات المنزل';

  @override
  String get statInStock => 'متوفر';

  @override
  String get statLowStock => 'منخفض';

  @override
  String get statOutOfStock => 'نفد';

  @override
  String get badgeInStock => 'متوفر';

  @override
  String get badgeLowStock => 'منخفض';

  @override
  String get badgeOutOfStock => 'نفد';

  @override
  String membersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فرد',
      many: '$count فردًا',
      few: '$count أفراد',
      two: 'عضوان',
      one: 'عضو واحد',
      zero: '$count أفراد',
    );
    return '$_temp0';
  }

  @override
  String get timeAgoJustNow => 'الآن';

  @override
  String timeAgoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'منذ $count دقيقة',
      many: 'منذ $count دقيقة',
      few: 'منذ $count دقائق',
      two: 'منذ دقيقتين',
      one: 'منذ دقيقة',
      zero: 'منذ $count دقيقة',
    );
    return '$_temp0';
  }

  @override
  String timeAgoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'منذ $count ساعة',
      many: 'منذ $count ساعة',
      few: 'منذ $count ساعات',
      two: 'منذ ساعتين',
      one: 'منذ ساعة',
      zero: 'منذ $count ساعة',
    );
    return '$_temp0';
  }

  @override
  String timeAgoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'منذ $count يومًا',
      many: 'منذ $count يوم',
      few: 'منذ $count أيام',
      two: 'منذ يومين',
      one: 'أمس',
      zero: 'منذ $count يوم',
    );
    return '$_temp0';
  }

  @override
  String remainingLeft(String qty) {
    return 'متبقي $qty';
  }

  @override
  String get historyTitle => 'سجل المشتريات';

  @override
  String get appendOnly => 'سجل غير قابل للتعديل';

  @override
  String get trends => 'المؤشرات';

  @override
  String get totalSpending => 'إجمالي الإنفاق';

  @override
  String get periodAllTime => 'كل الأوقات';

  @override
  String get periodThisMonth => 'هذا الشهر';

  @override
  String get periodLastMonth => 'الشهر الماضي';

  @override
  String purchasesFromCheckout(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عملية شراء · مسجلة عند الدفع',
      many: '$count عملية شراء · مسجلة عند الدفع',
      few: '$count عمليات شراء · مسجلة عند الدفع',
      two: 'عمليتا شراء · مسجلة عند الدفع',
      one: 'عملية شراء واحدة · مسجلة عند الدفع',
      zero: '$count عمليات شراء · مسجلة عند الدفع',
    );
    return '$_temp0';
  }

  @override
  String get immutableBadge => 'ثابت';

  @override
  String get spendingEmptyTitle => 'لا يوجد إنفاق في هذا العرض';

  @override
  String get spendingEmptyBody =>
      'تظهر مجاميع التصنيفات وملخصات الإنفاق بمجرد وجود مشتريات مطابقة.';

  @override
  String get filterCustom => 'مخصص';

  @override
  String get filterFrom => 'من';

  @override
  String get filterTo => 'إلى';

  @override
  String get applyRange => 'تطبيق النطاق';

  @override
  String get dateRangeError =>
      'يجب أن يكون تاريخ البداية قبل تاريخ النهاية أو مساويًا له، وكلا التاريخين مطلوب.';

  @override
  String get allCategories => 'كل التصنيفات';

  @override
  String get recordedPurchases => 'المشتريات المسجلة';

  @override
  String recordsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سجل',
      many: '$count سجلًا',
      few: '$count سجلات',
      two: '$count سجلان',
      one: '$count سجل',
      zero: '$count سجلات',
    );
    return '$_temp0';
  }

  @override
  String qtyUnit(String qty, String unit) {
    return 'الكمية $qty $unit';
  }

  @override
  String qtyBare(String qty) {
    return 'الكمية $qty';
  }

  @override
  String get noResultsTitle => 'لا توجد مشتريات مطابقة للمرشحات';

  @override
  String get noResultsBody =>
      'جرّب مسح نطاق التاريخ أو مرشح التصنيف لعرض جميع المشتريات المسجلة.';

  @override
  String get resetFilters => 'إعادة تعيين المرشحات';

  @override
  String get emptyHistoryTitle => 'لا توجد مشتريات مسجلة بعد';

  @override
  String get emptyHistoryBody =>
      'تُسجَّل المشتريات تلقائياً عند إتمام الشراء من قائمة التسوق.';

  @override
  String get goToShoppingList => 'الذهاب لقائمة التسوق';

  @override
  String get purchaseDetails => 'تفاصيل الشراء';

  @override
  String get checkoutPill => 'الدفع';

  @override
  String get actualRecordedPrice => 'السعر الفعلي المسجَّل';

  @override
  String get unitPrice => 'سعر الوحدة';

  @override
  String get purchaseDate => 'تاريخ الشراء';

  @override
  String get quantityBought => 'الكمية المشتراة';

  @override
  String get currencyAtCheckout => 'العملة عند الشراء';

  @override
  String get recordedBy => 'سُجّل بواسطة';

  @override
  String get recordImmutableNotice =>
      'سجل الشراء هذا غير قابل للتعديل أو الحذف، مما يحافظ على دقة إنفاق المنزل وتاريخ الأسعار.';

  @override
  String get viewPriceHistory => 'عرض تاريخ أسعار العنصر';

  @override
  String openInInventory(String name) {
    return 'فتح $name في المخزون';
  }

  @override
  String get recordNotFoundTitle => 'السجل غير موجود';

  @override
  String get recordNotFoundBody => 'سجل الشراء هذا لم يعد متاحًا.';

  @override
  String get goBackHistory => 'العودة إلى سجل المشتريات';

  @override
  String get priceHistory => 'تاريخ الأسعار';

  @override
  String latestUnitPrice(String date) {
    return 'آخر سعر للوحدة · $date';
  }

  @override
  String get lowest => 'الأدنى';

  @override
  String get highest => 'الأعلى';

  @override
  String get recordsLabel => 'السجلات';

  @override
  String priceTrend(String currency, String unit) {
    return 'مؤشر تغير السعر ($currency / $unit)';
  }

  @override
  String priceTrendBare(String currency) {
    return 'مؤشر تغير السعر ($currency)';
  }

  @override
  String chartCurrencyNote(String currency) {
    return 'تُعرض جميع الأسعار بعملتها الأصلية المسجلة وقت الشراء ($currency) دون تحويل.';
  }

  @override
  String get recordedPrices => 'سجل الأسعار';

  @override
  String qtyTotal(String qty, String total) {
    return 'الكمية: $qty · الإجمالي $total';
  }

  @override
  String get singlePurchase => 'عملية شراء واحدة مسجلة';

  @override
  String recordedOn(String date, String qty, String total) {
    return 'سُجّلت في $date (الكمية $qty · الإجمالي $total).';
  }

  @override
  String get trendNote =>
      'يظهر خط تغير السعر تلقائيًا بمجرد تسجيل عمليتي شراء أو أكثر بالعملة نفسها.';

  @override
  String get noPriceHistoryTitle => 'لا يوجد تاريخ أسعار بعد';

  @override
  String get noPriceHistoryBody =>
      'تُسجَّل الأسعار الفعلية تلقائيًا عند إتمام شراء هذا العنصر من قائمة التسوق.';

  @override
  String get openShoppingList => 'فتح قائمة التسوق';

  @override
  String signedInAs(String email) {
    return 'مسجّل الدخول باسم $email';
  }

  @override
  String get spacesEmptyTitle => 'لا توجد مساحات بعد';

  @override
  String get spacesEmptyBody =>
      'أنشئ مساحة جديدة لمنزلك أو أدخل رمز الانضمام المكوّن من 6 أحرف.';

  @override
  String get spacesErrorTitle => 'تعذّر تحميل المساحات';

  @override
  String get spacesErrorBody => 'تحقق من اتصالك بالإنترنت وحاول مرة أخرى.';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get activeBadge => 'نشطة';

  @override
  String get currencyPrefix => 'العملة:';

  @override
  String get codeLabel => 'الرمز:';

  @override
  String get inviteAction => 'دعوة';

  @override
  String get switchAction => 'تبديل';

  @override
  String get switchSpaceTitle => 'تبديل المساحة';

  @override
  String get switchSpaceSubtitle => 'اضغط على منزل لجعله نشطاً';

  @override
  String get manageAll => 'إدارة الكل';

  @override
  String get joinWithCode => 'انضمام برمز';

  @override
  String get createSpace => 'إنشاء مساحة';

  @override
  String get joinSpace => 'انضمام للمساحة';

  @override
  String get joinSpaceTitle => 'الانضمام برمز الدعوة';

  @override
  String get startHousehold => 'إنشاء مساحة منزلية';

  @override
  String get startHouseholdBody =>
      'اختر اسماً لمنزلك وحدد عملة المشتريات الجديدة.';

  @override
  String get spaceNameLabel => 'اسم المساحة';

  @override
  String get spaceNameError => 'أدخل اسماً للمساحة (حرفان على الأقل).';

  @override
  String get spaceNameEmpty => 'لا يمكن أن يكون اسم المساحة فارغاً.';

  @override
  String get currencyLabel => 'العملة';

  @override
  String get currencyEgpName => 'جنيه مصري';

  @override
  String get currencySarName => 'ريال سعودي';

  @override
  String get currencyUsdName => 'دولار أمريكي';

  @override
  String get editSpace => 'تعديل المساحة';

  @override
  String get editAction => 'تعديل';

  @override
  String get saveChanges => 'حفظ التغييرات';

  @override
  String get currencyChangeNote =>
      'تغيير العملة يُطبَّق على المشتريات الجديدة فقط.';

  @override
  String get editSpaceSaved => 'تم تحديث بيانات المساحة.';

  @override
  String currencyChangeDialogTitle(String currency) {
    return 'هل تريد تغيير عملة المساحة إلى $currency؟';
  }

  @override
  String get currencyDlgBefore => 'ستظل المشتريات السابقة مسجّلة بعملة ';

  @override
  String get currencyDlgMiddle =>
      ' ولن تُحوَّل أو تُعاد كتابتها. وسيُستعمل الدفع الجديد بعملة ';

  @override
  String get currencyDlgAfter => '.';

  @override
  String get currencyChangeConfirm => 'تأكيد التغيير';

  @override
  String spaceReady(String name) {
    return '$name جاهزة';
  }

  @override
  String get spaceReadyBody =>
      'أصبحت مساحتك النشطة. دعُ أفراد المنزل في أي وقت باستخدام رمزها المكوّن من 6 أحرف.';

  @override
  String get openSpaceHome => 'فتح الرئيسية';

  @override
  String get inviteMembers => 'دعوة الأعضاء';

  @override
  String get enterJoinCode => 'أدخل رمز الانضمام';

  @override
  String get enterJoinCodeBody =>
      'اطلب من أحد أفراد المنزل رمز المساحة المكوّن من 6 أحرف.';

  @override
  String get codeFieldLabel => 'رمز من 6 أحرف';

  @override
  String get joinCodeHint => 'MK8R4P';

  @override
  String get joinInvalid => 'الرمز غير صحيح أو منتهي الصلاحية.';

  @override
  String get joinOffline =>
      'لا يوجد اتصال بالإنترنت. يتطلب الانضمام إلى مساحة اتصالاً نشطاً.';

  @override
  String joinedSpace(String name) {
    return 'انضممت إلى $name';
  }

  @override
  String get joinedSpaceGeneric => 'تم الانضمام إلى المساحة';

  @override
  String get joinedSpaceBody =>
      'أصبحت الآن تشترك في نفس المخزون وقائمة التسوق وسجل المشتريات — بصلاحيات متساوية.';

  @override
  String get spaceDetails => 'إدارة المساحة';

  @override
  String get activeSpace => 'المساحة النشطة';

  @override
  String householdMembers(int count) {
    return 'أفراد المنزل ($count)';
  }

  @override
  String get membersEqual => 'جميع أفراد المنزل لديهم صلاحيات متساوية';

  @override
  String get memberEqualAccess => 'عضو';

  @override
  String memberYou(String name) {
    return '$name (أنت)';
  }

  @override
  String get leaveOrDelete => 'مغادرة أو حذف المساحة';

  @override
  String get membershipTitle => 'العضوية والحذف';

  @override
  String leaveSpaceCard(String name) {
    return 'مغادرة $name';
  }

  @override
  String get leaveSpaceCardBody =>
      'يزيلك أنت فقط. يحتفظ بقية الأعضاء بكل الأصناف والسجل.';

  @override
  String get leaveSpaceAction => 'مغادرة المساحة';

  @override
  String get deleteSpaceCard => 'حذف المساحة نهائياً';

  @override
  String get deleteSpaceCardBody =>
      'يزيل المخزون وقائمة التسوق وسجل المشتريات لجميع الأعضاء.';

  @override
  String get deleteSpaceAction => 'حذف المساحة';

  @override
  String get leaveSpaceDisabledCaption =>
      'يقوم المالك بحذف المساحة بدلًا من مغادرتها.';

  @override
  String get deleteSpaceDisabledCaption => 'حذف هذه المساحة متاح للمالك فقط.';

  @override
  String leaveConfirmTitle(String name) {
    return 'مغادرة $name؟';
  }

  @override
  String get leaveConfirmBody =>
      'لن تعود لرؤية مخزون وسجل هذه المساحة. يمكنك الانضمام مجدداً لاحقاً برمز دعوة.';

  @override
  String deleteConfirmTitle(String name) {
    return 'حذف $name؟';
  }

  @override
  String get deleteConfirmBody =>
      'سيتم حذف المخزون وقائمة التسوق وسجل الأسعار لجميع الأعضاء. لمغادرة المساحة فقط دون حذفها، اختر «مغادرة المساحة».';

  @override
  String get deleteForever => 'حذف نهائي';

  @override
  String get cancel => 'إلغاء';

  @override
  String get invitationCode => 'رمز الدعوة (6 أحرف)';

  @override
  String get inviteBodyBefore =>
      'شارك هذا الرمز المكوّن من 6 أحرف مع أي شخص في منزلك. يمكنه إدخاله عبر ';

  @override
  String get inviteBodyAfter => ' في ركن.';

  @override
  String get copyCode => 'نسخ الرمز';

  @override
  String get codeCopied => 'تم نسخ رمز الدعوة';

  @override
  String get shareInvitation => 'مشاركة الدعوة';

  @override
  String shareInviteText(String name, String code) {
    return 'انضم إلى مساحتي في Rukn: $name! استخدم رمز الدعوة $code من «انضمام للمساحة» داخل Rukn.';
  }

  @override
  String get spaceNotFoundTitle => 'المساحة غير موجودة';

  @override
  String get spaceNotFoundBody => 'ربما حُذفت هذه المساحة أو غادرتها.';

  @override
  String removeMemberTitle(String name) {
    return 'إزالة $name؟';
  }

  @override
  String get removeMemberBody =>
      'سيفقد الوصول إلى مخزون وقائمة التسوق وسجل هذه المساحة. يمكنك دعوته مجدداً لاحقاً.';

  @override
  String get removeMemberAction => 'إزالة';

  @override
  String get noInviteCodeTitle => 'لا يوجد رمز دعوة';

  @override
  String get noInviteCodeBody =>
      'لا يتوفر رمز دعوة لهذه المساحة للمشاركة الآن.';

  @override
  String authResetSent(String email) {
    return 'تم إرسال رابط إعادة تعيين كلمة المرور إلى $email';
  }

  @override
  String get offlineQueued => 'بدون اتصال — ستتم المزامنة عند عودة الاتصال';

  @override
  String get checkoutInvalidInput => 'أدخل سعرًا وكمية صالحين';

  @override
  String itemPurchased(String name) {
    return 'تم شراء $name';
  }

  @override
  String get invTitle => 'المخزون';

  @override
  String invSubtitle(String space, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صنف',
      many: '$count صنفاً',
      few: '$count أصناف',
      two: '$count صنفان',
      one: '$count صنف',
    );
    return '$space · $_temp0';
  }

  @override
  String get invAdd => 'إضافة';

  @override
  String get invCategories => 'التصنيفات';

  @override
  String get invSearchHint => 'ابحث عن صنف...';

  @override
  String get invSortStatus => 'الحالة';

  @override
  String invAllChip(int count) {
    return 'الكل ($count)';
  }

  @override
  String invQueuedSync(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تغييراً في انتظار المزامنة',
      many: '$count تغييراً في انتظار المزامنة',
      few: '$count تغييرات في انتظار المزامنة',
      two: 'تغييران في انتظار المزامنة',
      one: '$count تغيير في انتظار المزامنة',
    );
    return '$_temp0';
  }

  @override
  String get offlineOk => 'يعمل دون اتصال';

  @override
  String get statusInStock => 'متوفر';

  @override
  String get statusLowStock => 'منخفض';

  @override
  String get statusOutOfStock => 'نفد';

  @override
  String get onShoppingList => 'مضاف للتسوق';

  @override
  String get notOnShopping => 'غير مضاف للتسوق';

  @override
  String invQtyPart(String qty, String unit) {
    return '$qty $unit';
  }

  @override
  String invQtyPartBare(String qty) {
    return '$qty';
  }

  @override
  String get invEmptyTitle => 'مخزونك فارغ';

  @override
  String get invEmptyBody =>
      'أضف أصناف المنزل لتبدأ تتبع المخزون وبناء قائمة التسوق تلقائياً.';

  @override
  String get invNoSearchTitle => 'لا توجد أصناف مطابقة';

  @override
  String get invNoSearchBody => 'جرّب اسم صنف آخر أو امسح بحثك.';

  @override
  String invNoCatTitle(String name) {
    return 'لا توجد أصناف في $name';
  }

  @override
  String offlineSavedQueued(String name) {
    return 'بدون اتصال — تم حفظ $name وستتم المزامنة عند عودة الاتصال';
  }

  @override
  String invNoCatBody(String name) {
    return 'الأصناف المخصصة لـ$name ستظهر هنا.';
  }

  @override
  String get addItemTitle => 'إضافة عنصر';

  @override
  String get add => 'إضافة';

  @override
  String get nameLabel => 'الاسم';

  @override
  String get newCategoryTitle => 'فئة جديدة';

  @override
  String get renameCategoryTitle => 'إعادة تسمية الفئة';

  @override
  String loadFailed(String error) {
    return 'تعذّر التحميل: $error';
  }

  @override
  String loadFailedHistory(String error) {
    return 'تعذّر تحميل سجل المشتريات: $error';
  }

  @override
  String loadFailedPriceHistory(String error) {
    return 'تعذّر تحميل تاريخ الأسعار: $error';
  }

  @override
  String get itemNameFallback => 'العنصر';

  @override
  String get spaceNameHint => 'شقة المعادي';

  @override
  String get addFirstItem => 'أضف أول صنف';

  @override
  String get hintInvToggle =>
      'اضغط زر الحالة للتبديل بين نفد وقليل ومتوفر — أي صنف غير متوفر يظهر في قائمة التسوق. اضغط الصف لعرض تفاصيل الصنف.';

  @override
  String get uncategorized => 'بلا تصنيف';

  @override
  String get addTitle => 'إضافة أو تعديل صنف';

  @override
  String get editTitle => 'إضافة أو تعديل صنف';

  @override
  String get itemDetailsTitle => 'تفاصيل الصنف والتصنيفات';

  @override
  String get itemNameLabel => 'اسم الصنف';

  @override
  String get itemNameHint => 'مثال: زبادي يوناني';

  @override
  String get itemNameRequired => 'اسم الصنف مطلوب.';

  @override
  String get itemNameEmpty => 'لا يمكن أن يكون اسم الصنف فارغاً.';

  @override
  String get categoryFieldLabel => 'التصنيف';

  @override
  String get manageAction => 'إدارة';

  @override
  String get quantityLabel => 'الكمية';

  @override
  String get unitLabel => 'الوحدة';

  @override
  String get thresholdLabel => 'عتبة انخفاض المخزون';

  @override
  String thresholdHelper(String qty, String unit) {
    return 'عند $qty $unit أو أقل، ينتقل الصنف إلى مخزون منخفض وقائمة التسوق.';
  }

  @override
  String get priorityFieldLabel => 'الأولوية';

  @override
  String get priorityUrgentLabel => 'عاجل';

  @override
  String get priorityEssentialLabel => 'أساسي';

  @override
  String get priorityOptionalLabel => 'اختياري';

  @override
  String get saveItem => 'حفظ الصنف';

  @override
  String itemSavedTo(String name, String category) {
    return 'تم حفظ $name في $category.';
  }

  @override
  String itemSaved(String name) {
    return 'تم حفظ $name.';
  }

  @override
  String get savedOffline => 'تم الحفظ محلياً. ستتم المزامنة عند عودة الاتصال.';

  @override
  String get saveItemFailed => 'تعذّر حفظ الصنف الآن. حاول مجدداً.';

  @override
  String get saveChangesFailed => 'تعذّر حفظ التغييرات. حاول مجدداً.';

  @override
  String get changesSaved => 'تم حفظ التغييرات.';

  @override
  String get currentQtyLabel => 'الكمية الحالية';

  @override
  String get decreaseQty => 'إنقاص الكمية';

  @override
  String get increaseQty => 'زيادة الكمية';

  @override
  String get shoppingNoticeA =>
      'يُضاف تلقائياً إلى قائمة التسوق عندما تكون الحالة ';

  @override
  String get shoppingNoticeB => ' أو ';

  @override
  String get lastPurchaseLabel => 'آخر شراء';

  @override
  String get deleteItemAction => 'حذف الصنف';

  @override
  String deleteItemBody(String space) {
    return 'يزيل هذا الصنف من مخزون $space. سجلات الشراء السابقة تبقى في السجل.';
  }

  @override
  String get deleteAction => 'حذف';

  @override
  String get itemNotFoundTitle => 'الصنف غير موجود';

  @override
  String get itemNotFoundBody =>
      'ربما تم حذف هذا الصنف أو لم يعد تابعاً لهذه المساحة.';

  @override
  String get goBackInventory => 'رجوع إلى المخزون';

  @override
  String get newAction => 'جديد';

  @override
  String get categoriesTitle => 'إدارة التصنيفات';

  @override
  String catItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صنف',
      many: '$count صنفاً',
      few: '$count أصناف',
      two: '$count صنفان',
      one: '$count صنف',
    );
    return '$_temp0';
  }

  @override
  String editCategoryTooltip(String name) {
    return 'تعديل $name';
  }

  @override
  String deleteCategoryTooltip(String name) {
    return 'حذف $name';
  }

  @override
  String get addEditCategory => 'إضافة أو تعديل تصنيف';

  @override
  String get categoryNameLabel => 'اسم التصنيف';

  @override
  String get iconColorLabel => 'الأيقونة واللون';

  @override
  String get categoryNameRequired => 'اسم التصنيف مطلوب.';

  @override
  String catDeleteUsedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count صنفاً يستخدم هذا التصنيف حالياً. انقل أو عدّل تلك الأصناف أولاً، أو أكّد إن أردت إزالة تصنيفه.',
      few:
          '$count أصناف تستخدم هذا التصنيف حالياً. انقل أو عدّل تلك الأصناف أولاً، أو أكّد إن أردت إزالة تصنيفه.',
      one:
          '$count صنف يستخدم هذا التصنيف حالياً. انقل أو عدّل ذلك الصنف أولاً، أو أكّد إن أردت إزالة تصنيفه.',
    );
    return '$_temp0';
  }

  @override
  String get catDeleteEmptyBody =>
      'لا توجد أصناف تستخدم هذا التصنيف. حذفه سيزيله من مساحتك.';

  @override
  String get deleteCategoryAction => 'حذف التصنيف';

  @override
  String get offlineQueuedSnackbar =>
      'بدون اتصال — ستتم المزامنة عند عودة الاتصال';

  @override
  String get save => 'حفظ';

  @override
  String get shopTitle => 'قائمة التسوق';

  @override
  String shopSubtitle(String space) {
    return '$space · مشتقة تلقائياً';
  }

  @override
  String get derivedBadge => 'تلقائي';

  @override
  String shopUrgentCount(int count) {
    return 'عاجل ($count)';
  }

  @override
  String get tapAnyItem => 'اضغط لأتمام الشراء';

  @override
  String shopAllChip(int count) {
    return 'الكل ($count)';
  }

  @override
  String shopUrgentChip(int count) {
    return 'عاجل ($count)';
  }

  @override
  String shopOutChip(int count) {
    return 'نفد ($count)';
  }

  @override
  String shopLowChip(int count) {
    return 'منخفض ($count)';
  }

  @override
  String shopCardMeta(String remaining, String why) {
    return 'المتبقي: $remaining · السبب: $why';
  }

  @override
  String shopQueuedSync(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مشترى في انتظار المزامنة',
      many: '$count مشترى في انتظار المزامنة',
      few: '$count مشتريات في انتظار المزامنة',
      two: 'مشتريان في انتظار المزامنة',
      one: 'مشترى واحد في انتظار المزامنة',
    );
    return '$_temp0';
  }

  @override
  String get shopEmptyTitle => 'المخزون مكتمل بالكامل';

  @override
  String get shopEmptyBody =>
      'تظهر الأصناف هنا تلقائياً عند تحول حالتها في المخزون إلى منخفض أو نفد.';

  @override
  String get reviewInventory => 'مراجعة المخزون';

  @override
  String get checkoutItemLabel => 'تسجيل شراء';

  @override
  String checkoutMeta(String category, String current) {
    return '$category · الحالي: $current';
  }

  @override
  String get actualPurchasePrice => 'سعر الشراء الفعلي';

  @override
  String get priceInvalid => 'أدخل سعر شراء صحيحاً أكبر من 0.';

  @override
  String qtyBoughtWithUnit(String unit) {
    return 'الكمية المشتراة ($unit)';
  }

  @override
  String updatedQtyWithUnit(String unit) {
    return 'الرصيد المحدث ($unit)';
  }

  @override
  String get qtyInvalid => 'أدخل كمية أكبر من 0.';

  @override
  String get resultingStatus => 'الحالة الناتجة للمخزون';

  @override
  String get leavesShoppingList => 'يُزال من التسوق';

  @override
  String get confirmPurchase => 'تأكيد الشراء';

  @override
  String get checkoutOfflineBanner =>
      'الشبكة غير متاحة. سيُحفظ الشراء محلياً ويُزامن تلقائياً.';

  @override
  String get checkoutFailBanner =>
      'تعذّر تسجيل الشراء. يرجى المحاولة مرة أخرى.';

  @override
  String purchasedSnackbar(String name) {
    return 'تم شراء $name';
  }

  @override
  String get arrangeByCategory => 'تجميع حسب التصنيف';

  @override
  String get arrangeByPriority => 'ترتيب حسب الأولوية';

  @override
  String loadFailedItem(String error) {
    return 'تعذّر تحميل الصنف: $error';
  }

  @override
  String loadFailedCategories(String error) {
    return 'تعذّر تحميل التصنيفات: $error';
  }

  @override
  String loadFailedActivity(String error) {
    return 'تعذّر تحميل النشاط: $error';
  }

  @override
  String get langNameEnglish => 'English';

  @override
  String get langNameArabic => 'العربية';

  @override
  String get aboutBrand => 'Rukn (ركن)';

  @override
  String loadFailedSpaces(String error) {
    return 'تعذّر تحميل المساحات: $error';
  }

  @override
  String loadFailedItems(String error) {
    return 'تعذّر تحميل الأصناف: $error';
  }

  @override
  String get catEmptyTitle => 'لا توجد تصنيفات بعد.';

  @override
  String get noSpaceTitle => 'لا توجد مساحة بعد';

  @override
  String get invNoSpaceBody =>
      'يوجد المخزون داخل مساحة. أنشئ ركن منزلك أو انضم إلى ركن شريكك أولاً.';

  @override
  String get openSpacesAction => 'فتح المساحات';

  @override
  String get activityLatest50 => 'أحدث ٥٠ حدثاً';

  @override
  String get activityToday => 'اليوم';

  @override
  String get activityYesterday => 'أمس';

  @override
  String get activityNoTitle => 'لا يوجد نشاط بعد';

  @override
  String get activityNoBody =>
      'عندما يضيف أعضاء المنزل أصنافاً أو يعدلونها أو يشترونها في هذه المساحة، يظهر سجل زمني هنا.';

  @override
  String get openInventory => 'فتح المخزون';

  @override
  String get activityNoSpaceTitle => 'لم يتم اختيار مساحة';

  @override
  String get activityNoSpaceBody =>
      'النشاط مرتبط بمساحة منزلية نشطة. اختر مساحة أو أنشئها لعرض سجلها.';

  @override
  String get chooseSpace => 'اختيار مساحة';

  @override
  String eventAdded(String actor, String item) {
    return 'أضاف $actor صنف $item';
  }

  @override
  String eventEdited(String actor, String item, String status) {
    return 'غيّر $actor صنف $item إلى $status';
  }

  @override
  String eventPurchased(String actor, String item) {
    return 'اشترى $actor صنف $item';
  }

  @override
  String eventMemberJoined(String actor, String space) {
    return 'انضم $actor إلى $space';
  }

  @override
  String get eventRemovedNote => 'تم حذف الصنف من المخزون';

  @override
  String get equalMemberNote => 'عضو متساوٍ في المنزل';

  @override
  String showingUpTo50(String space) {
    return 'عرض حتى ٥٠ حدثاً الأحدث لـ $space.';
  }

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String notificationsSubtitle(String name) {
    return 'تفضيلات $name الشخصية';
  }

  @override
  String get priorityFilter => 'تصفية الأولوية';

  @override
  String get urgentOnlyTitle => 'الإشعارات العاجلة فقط';

  @override
  String get urgentOnlyBody =>
      'يكتم الأحداث غير العاجلة. يشير إلى أولوية الشراء (عاجل) وليس حالة المخزون.';

  @override
  String get mutePerSpace => 'كتم لكل مساحة';

  @override
  String get independent => 'مستقل';

  @override
  String get activeNotifications => 'الإشعارات مفعّلة';

  @override
  String get muted => 'مكتوم';

  @override
  String get muteInfo =>
      'كتم المساحة يوقف تنبيهاتها فقط دون مغادرة المساحة أو التأثير على المساحات الأخرى.';

  @override
  String get pushTitle => 'الإشعارات الفورية';

  @override
  String get planned => 'مخطط مستقبلاً';

  @override
  String get pushBody =>
      'ميزة الإشعارات الفورية قيد التخطيط المستقبلي وليست مطلوبة لاستخدام ركن. ستشمل:';

  @override
  String get pushItemAdded => 'إضافة صنف';

  @override
  String get pushItemEdited => 'تعديل صنف';

  @override
  String get pushItemPurchased => 'شراء صنف';

  @override
  String get pushMemberJoined => 'انضمام عضو';

  @override
  String get prefsSaved => 'تم حفظ التفضيلات في حسابك.';

  @override
  String get prefSaveFailed =>
      'تعذّر حفظ التفضيل. تحقق من الاتصال وحاول مرة أخرى.';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsSubtitle => 'الحساب والتفضيلات الشخصية';

  @override
  String get accountGroup => 'الحساب';

  @override
  String get emailPassword => 'البريد الإلكتروني وكلمة المرور';

  @override
  String get editProfile => 'تعديل الملف الشخصي';

  @override
  String get googleSignIn => 'تسجيل الدخول عبر Google';

  @override
  String get preferencesGroup => 'التفضيلات';

  @override
  String get language => 'اللغة';

  @override
  String get appearance => 'المظهر';

  @override
  String get notificationPrefs => 'تفضيلات الإشعارات';

  @override
  String get activeHouseholdSpace => 'المساحة النشطة';

  @override
  String get manageSpaceBody => 'إدارة اسم المساحة والعملة والأعضاء';

  @override
  String get aboutRukn => 'عن ركن';

  @override
  String get aboutBody => 'مخزون منزلي مشترك وسجل أسعار';

  @override
  String get signOutTitle => 'تسجيل الخروج من ركن؟';

  @override
  String get signOutBody =>
      'سيتم تسجيل خروجك من هذا الجهاز فقط. تبقى بيانات حسابك ومساحاتك وسجل المشتريات محفوظة.';

  @override
  String get signOutBusy => 'جارٍ تسجيل الخروج...';

  @override
  String get languageAppearance => 'اللغة والمظهر';

  @override
  String get personalPrefs => 'تفضيلات التطبيق الشخصية';

  @override
  String get langEnglishBody => 'اتجاه من اليمين إلى اليسار (RTL)';

  @override
  String get langArabicBody => 'التبديل إلى الإنجليزية (LTR)';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get themeSystem => 'النظام';

  @override
  String get themeLightBody => 'كريمي دافئ وأخضر داكن';

  @override
  String get themeDarkBody => 'مظهر داكن محايد';

  @override
  String get themeSystemBody => 'اتبع مظهر الجهاز';

  @override
  String get profileTitle => 'الملف الشخصي';

  @override
  String get profilePhotoPlanned => 'صورة الملف الشخصي: مخططة مستقبلاً';

  @override
  String get accountDetails => 'بيانات الحساب';

  @override
  String get displayName => 'الاسم المعروض';

  @override
  String get signInMethod => 'طريقة تسجيل الدخول';

  @override
  String get householdSpaces => 'المساحات المنزلية';

  @override
  String get spaceNamesBody => 'تُدار أسماء المساحات والعملات في المساحات.';

  @override
  String get openSpaces => 'فتح المساحات';

  @override
  String get nameEmpty => 'لا يمكن أن يكون الاسم المعروض فارغاً.';

  @override
  String get emailIdentifier => 'البريد الإلكتروني (معرف الحساب)';

  @override
  String get emailReadonlyBody =>
      'تغيير البريد الإلكتروني غير مدعوم في هذه النسخة.';

  @override
  String get profileSaved => 'تم تحديث الملف الشخصي بنجاح.';

  @override
  String get profileFailed => 'تعذّر حفظ الملف الشخصي. يرجى المحاولة مرة أخرى.';

  @override
  String get someone => 'شخص ما';
}
