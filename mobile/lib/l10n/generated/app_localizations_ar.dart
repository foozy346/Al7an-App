// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'ألحان';

  @override
  String get churchName => 'كنيسة مارجرجس الروماني';

  @override
  String get churchSubtitle => 'مدرسة الشمامسة - نزلة حنا';

  @override
  String get headerTagline => 'خدمة .. تعليم .. متابعة';

  @override
  String get statusOnline => 'متصل الآن';

  @override
  String get statusBadgeHint => 'المحتوى متاح في أي وقت';

  @override
  String get signInTitle => 'تسجيل الدخول';

  @override
  String get signInSubtitle =>
      'أهلاً بك في مدرسة الشمامسة. سجّل دخولك للمتابعة.';

  @override
  String get emailLabel => 'البريد الإلكتروني';

  @override
  String get emailHint => 'name@example.com';

  @override
  String get passwordLabel => 'كلمة المرور';

  @override
  String get passwordHint => 'أدخل كلمة المرور';

  @override
  String get signInButton => 'دخول';

  @override
  String get signingInButton => 'جارٍ تسجيل الدخول...';

  @override
  String get invalidEmail => 'أدخل بريداً إلكترونياً صحيحاً.';

  @override
  String get passwordRequired => 'أدخل كلمة المرور.';

  @override
  String get invalidCredentials =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get signInFailed => 'تعذر تسجيل الدخول. حاول مرة أخرى.';

  @override
  String get profileLoadFailed =>
      'تعذر تحميل بيانات الحساب. تواصل مع مسؤول النظام.';

  @override
  String homeGreeting(String name) {
    return 'أهلاً، $name';
  }

  @override
  String get homeSectionTitle => 'اختر خدمتك';

  @override
  String get homeSectionSubtitle => 'كل ما تحتاجه في مكان واحد';

  @override
  String get tileCopticTitle => 'دروس اللغة القبطية';

  @override
  String get tileCopticSubtitle => 'المنهج وملفات اللغة';

  @override
  String get tileHymnsTitle => 'ملفات الألحان';

  @override
  String get tileHymnsSubtitle => 'التسجيلات والتسميعات';

  @override
  String get tileLiturgyTitle => 'الشروحات والمواد الطقسية';

  @override
  String get tileLiturgySubtitle => 'شروحات ومراجع الطقس';

  @override
  String get tileMemorizationTitle => 'المحفوظات والمراجعات';

  @override
  String get tileMemorizationSubtitle => 'متابعة المحفوظات والمراجعات';

  @override
  String get tileLibraryTitle => 'مكتبة مركزية';

  @override
  String get tileLibrarySubtitle => 'ملفات PDF لكل المواد';

  @override
  String get tileAttendanceTitle => 'الحضور والغياب';

  @override
  String get tileAttendanceSubtitle => 'متابعة الحضور والتقييمات';

  @override
  String get tileAchievementsTitle => 'ملف إنجازي';

  @override
  String get tileAchievementsSubtitle => 'إنجازاتي وتقييماتي';

  @override
  String get tileRecitationsTitle => 'التسميعات';

  @override
  String get tileRecitationsSubtitle => 'تسجيل واستماع لتسميعاتك';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navLibrary => 'مكتبة المعرفة';

  @override
  String get navAbout => 'عن المدرسة';

  @override
  String get navAccount => 'حسابي';

  @override
  String get aboutSchoolTitle => 'عن المدرسة';

  @override
  String get aboutSchoolBody =>
      'مدرسة الشمامسة بكنيسة مارجرجس الروماني، نزلة حنا. تهدف إلى خدمة أبناء الكنيسة بالتعليم والمتابعة.';

  @override
  String get comingSoon => 'قريباً';

  @override
  String get placeholderBody => 'هذه الشاشة قيد التجهيز وستكون متاحة قريباً.';

  @override
  String get back => 'رجوع';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get adminHomeTitle => 'لوحة الإدارة';

  @override
  String get adminHomeSubtitle => 'إدارة المراحل والفصول والمستخدمين';

  @override
  String get adminSignedInAs => 'مسجل الدخول باسم';

  @override
  String get adminBadge => 'مدير النظام';

  @override
  String get adminCardStages => 'المراحل';

  @override
  String get adminCardClasses => 'الفصول';

  @override
  String get adminCardUsers => 'المستخدمون';

  @override
  String get adminCardAnnouncements => 'الإعلانات';

  @override
  String get adminCardComingSoon => 'قريباً';

  @override
  String get adminWebHint => 'يمكنك إدارة البيانات من لوحة التحكم على الويب.';

  @override
  String get configurationTitle => 'إعداد التطبيق';

  @override
  String get configurationBody =>
      'لم يتم ضبط اتصال Supabase. أضف SUPABASE_URL و SUPABASE_ANON_KEY إلى ملف .env ثم أعد تشغيل التطبيق.';

  @override
  String get genericError => 'حدث خطأ غير متوقع. حاول مرة أخرى.';

  @override
  String get libraryTitle => 'مكتبة الألحان';

  @override
  String get librarySubtitle => 'استمع واقرأ نصوص الألحان';

  @override
  String get searchHymnsHint => 'ابحث عن لحن بالعنوان';

  @override
  String get filterStage => 'المرحلة';

  @override
  String get filterOccasion => 'المناسبة';

  @override
  String get filterAll => 'الكل';

  @override
  String get clearFilters => 'مسح التصفية';

  @override
  String get libraryEmptyTitle => 'لا توجد ألحان بعد';

  @override
  String get libraryEmptyBody => 'ستظهر هنا الألحان المنشورة من لوحة التحكم.';

  @override
  String get libraryNoResultsTitle => 'لا توجد نتائج';

  @override
  String get libraryNoResultsBody => 'جرّب تعديل البحث أو التصفية.';

  @override
  String get libraryLoadError =>
      'تعذر تحميل مكتبة الألحان. تحقق من الاتصال وحاول مرة أخرى.';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get statusOffline => 'غير متصل';

  @override
  String lastSynced(String time) {
    return 'آخر تحديث $time';
  }

  @override
  String hymnCount(int count) {
    return '$count لحن';
  }

  @override
  String get unknownStage => 'مرحلة غير محددة';

  @override
  String get noOccasion => 'بدون مناسبة';

  @override
  String get hasAudio => 'يتوفر تسجيل';

  @override
  String get noAudio => 'بدون تسجيل';

  @override
  String get downloadAction => 'تنزيل';

  @override
  String get downloadingAction => 'جارٍ التنزيل...';

  @override
  String get downloadedAction => 'تم التنزيل';

  @override
  String get downloadFailedAction => 'فشل التنزيل';

  @override
  String get cancelDownload => 'إلغاء';

  @override
  String get retryDownload => 'إعادة التنزيل';

  @override
  String get deleteDownload => 'حذف التنزيل';

  @override
  String get downloadAll => 'تنزيل الكل';

  @override
  String get downloadStage => 'تنزيل ألحان المرحلة';

  @override
  String get downloadOccasion => 'تنزيل ألحان المناسبة';

  @override
  String get downloadNoHymns => 'لا توجد ألحان قابلة للتنزيل في هذا الاختيار.';

  @override
  String get storageLoadError => 'تعذر تحميل قائمة التنزيلات.';

  @override
  String get storageTitle => 'التنزيلات';

  @override
  String get storageSubtitle => 'إدارة الملفات المحفوظة على الجهاز';

  @override
  String get storageEmptyTitle => 'لا توجد تنزيلات';

  @override
  String get storageEmptyBody => 'نزّل الألحان من المكتبة للاستماع دون إنترنت.';

  @override
  String get storageUsed => 'المساحة المستخدمة';

  @override
  String get deleteAllDownloads => 'حذف كل التنزيلات';

  @override
  String get deleteAllConfirm => 'هل تريد حذف كل التنزيلات؟';

  @override
  String get deleteOneConfirm => 'هل تريد حذف تنزيل هذا اللحن؟';

  @override
  String get delete => 'حذف';

  @override
  String get cancel => 'إلغاء';

  @override
  String get readerTitle => 'قراءة اللحن';

  @override
  String get hymnNotFound =>
      'تعذر العثور على هذا اللحن. قد يكون غير منشور أو محذوفاً.';

  @override
  String get textCoptic => 'قبطي';

  @override
  String get textTransliteration => 'نطق';

  @override
  String get textArabic => 'عربي';

  @override
  String get fontSizeLabel => 'حجم الخط';

  @override
  String get increaseFont => 'تكبير الخط';

  @override
  String get decreaseFont => 'تصغير الخط';

  @override
  String get resetFont => 'الحجم الافتراضي';

  @override
  String get textEmpty => 'لا يوجد نص لهذا العمود بعد.';

  @override
  String get readerSettings => 'إعدادات القراءة';

  @override
  String get readerSelectColumns => 'اختر عموداً واحداً على الأقل لعرض النص.';

  @override
  String get showText => 'إظهار النص';

  @override
  String get hideText => 'إخفاء النص';

  @override
  String get audioRecording => 'التسجيل الصوتي';

  @override
  String get play => 'تشغيل';

  @override
  String get pause => 'إيقاف مؤقت';

  @override
  String get stop => 'إيقاف';

  @override
  String get playbackSpeed => 'سرعة التشغيل';

  @override
  String get loopMode => 'التكرار';

  @override
  String get loopOff => 'بدون تكرار';

  @override
  String get loopWhole => 'تكرار اللحن';

  @override
  String get loopSegment => 'تكرار مقطع';

  @override
  String get segmentStart => 'بداية المقطع';

  @override
  String get segmentEnd => 'نهاية المقطع';

  @override
  String get applySegment => 'تطبيق المقطع';

  @override
  String get clearSegment => 'إزالة المقطع';

  @override
  String get invalidSegment =>
      'نهاية المقطع يجب أن تكون بعد بدايته وداخل مدة التسجيل.';

  @override
  String get segmentSaved => 'تم تكرار المقطع المحدد.';

  @override
  String get audioNoRecording => 'لا يوجد تسجيل صوتي لهذا اللحن.';

  @override
  String get audioOffline =>
      'هذا اللحن غير متاح دون اتصال. نزّله أولاً للاستماع.';

  @override
  String get audioFailed => 'تعذر تشغيل التسجيل. حاول مرة أخرى.';

  @override
  String get nowPlaying => 'يعمل الآن';

  @override
  String get playerTitle => 'مشغل الألحان';

  @override
  String get seekPosition => 'موضع التشغيل';

  @override
  String get downloadedBadge => 'متاح دون إنترنت';

  @override
  String totalCount(int count) {
    return '$count عنصر';
  }

  @override
  String get downloadCompleted => 'تم تنزيل اللحن.';

  @override
  String get downloadCanceled => 'تم إلغاء التنزيل.';

  @override
  String get downloadDeleted => 'تم حذف التنزيل.';

  @override
  String get downloadFailed => 'تعذر تنزيل اللحن.';

  @override
  String downloadAllStarted(int count) {
    return 'بدأ تنزيل $count لحن.';
  }

  @override
  String downloadProgress(int percent) {
    return '$percent%';
  }
}
