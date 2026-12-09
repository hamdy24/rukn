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
  String get walkOpenHome => 'افتح منزلي';

  @override
  String get walk1Title => 'ركن منزلك';

  @override
  String get walk1Body =>
      'يحفظ ركن ما لديك وما تحتاجه وكم سعر كل شيء — دفتر واحد تثقان به معًا.';

  @override
  String get walk2Title => 'القائمة تكتب نفسها';

  @override
  String get walk2Body =>
      'كل ما نفد أو يوشك على النفاد ينتقل إلى قائمة التسوق تلقائيًا. بلا مفاوضات في المحادثات.';

  @override
  String get walk3Title => 'الدفتر لا ينسى';

  @override
  String get walk3Body =>
      'كل عملية شراء تسجّل السعر الحقيقي الذي دفعته — تُبنى المجاميع على ما دفعته فعلًا.';

  @override
  String get walk4Title => 'شارك الركن';

  @override
  String get walk4Body =>
      'أرسل رمز الدعوة. ينضم شريكك وتتسوقان معًا من القائمة ذاتها. مجاني إلى الأبد.';

  @override
  String get demoInventory => 'المخزون';

  @override
  String get demoShoppingDerived => 'التسوق — تلقائي';

  @override
  String get demoBread => 'خبز';

  @override
  String get demoMilk => 'حليب';

  @override
  String get demoDetergent => 'مسحوق غسيل';

  @override
  String get demoChartCaption => 'حليب — آخر 5 عمليات شراء';

  @override
  String get demoThisMonth => 'هذا الشهر';

  @override
  String get demoInviteCode => 'رمز الدعوة';

  @override
  String get demoPartnerJoins => 'ينضم شريكك بهذا الرمز';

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
  String get spacesSubtitle => 'بدّل أو أنشئ أو انضم إلى مساحة مشتركة';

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
}
