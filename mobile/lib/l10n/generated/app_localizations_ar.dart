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
}
