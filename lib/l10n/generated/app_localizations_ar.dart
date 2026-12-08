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
}
