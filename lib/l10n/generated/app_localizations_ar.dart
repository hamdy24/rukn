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
  String offlineSavedQueued(String name) {
    return 'بدون اتصال — تم حفظ $name وستتم المزامنة عند عودة الاتصال';
  }

  @override
  String get addItemTitle => 'إضافة عنصر';

  @override
  String get itemNameLabel => 'اسم العنصر';

  @override
  String get add => 'إضافة';

  @override
  String get save => 'حفظ';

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
}
