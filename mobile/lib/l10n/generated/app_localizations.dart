import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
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
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In ar, this message translates to:
  /// **'ألحان'**
  String get appName;

  /// No description provided for @churchName.
  ///
  /// In ar, this message translates to:
  /// **'كنيسة مارجرجس الروماني'**
  String get churchName;

  /// No description provided for @churchSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'مدرسة الشمامسة - نزلة حنا'**
  String get churchSubtitle;

  /// No description provided for @headerTagline.
  ///
  /// In ar, this message translates to:
  /// **'خدمة .. تعليم .. متابعة'**
  String get headerTagline;

  /// No description provided for @statusOnline.
  ///
  /// In ar, this message translates to:
  /// **'متصل الآن'**
  String get statusOnline;

  /// No description provided for @statusBadgeHint.
  ///
  /// In ar, this message translates to:
  /// **'المحتوى متاح في أي وقت'**
  String get statusBadgeHint;

  /// No description provided for @signInTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get signInTitle;

  /// No description provided for @signInSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'أهلاً بك في مدرسة الشمامسة. سجّل دخولك للمتابعة.'**
  String get signInSubtitle;

  /// No description provided for @emailLabel.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get emailLabel;

  /// No description provided for @emailHint.
  ///
  /// In ar, this message translates to:
  /// **'name@example.com'**
  String get emailHint;

  /// No description provided for @passwordLabel.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور'**
  String get passwordLabel;

  /// No description provided for @passwordHint.
  ///
  /// In ar, this message translates to:
  /// **'أدخل كلمة المرور'**
  String get passwordHint;

  /// No description provided for @signInButton.
  ///
  /// In ar, this message translates to:
  /// **'دخول'**
  String get signInButton;

  /// No description provided for @signingInButton.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ تسجيل الدخول...'**
  String get signingInButton;

  /// No description provided for @invalidEmail.
  ///
  /// In ar, this message translates to:
  /// **'أدخل بريداً إلكترونياً صحيحاً.'**
  String get invalidEmail;

  /// No description provided for @passwordRequired.
  ///
  /// In ar, this message translates to:
  /// **'أدخل كلمة المرور.'**
  String get passwordRequired;

  /// No description provided for @invalidCredentials.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني أو كلمة المرور غير صحيحة.'**
  String get invalidCredentials;

  /// No description provided for @signInFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تسجيل الدخول. حاول مرة أخرى.'**
  String get signInFailed;

  /// No description provided for @profileLoadFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل بيانات الحساب. تواصل مع مسؤول النظام.'**
  String get profileLoadFailed;

  /// No description provided for @homeGreeting.
  ///
  /// In ar, this message translates to:
  /// **'أهلاً، {name}'**
  String homeGreeting(String name);

  /// No description provided for @homeSectionTitle.
  ///
  /// In ar, this message translates to:
  /// **'اختر خدمتك'**
  String get homeSectionTitle;

  /// No description provided for @homeSectionSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'كل ما تحتاجه في مكان واحد'**
  String get homeSectionSubtitle;

  /// No description provided for @tileCopticTitle.
  ///
  /// In ar, this message translates to:
  /// **'دروس اللغة القبطية'**
  String get tileCopticTitle;

  /// No description provided for @tileCopticSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'المنهج وملفات اللغة'**
  String get tileCopticSubtitle;

  /// No description provided for @tileHymnsTitle.
  ///
  /// In ar, this message translates to:
  /// **'ملفات الألحان'**
  String get tileHymnsTitle;

  /// No description provided for @tileHymnsSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'التسجيلات والتسميعات'**
  String get tileHymnsSubtitle;

  /// No description provided for @tileLiturgyTitle.
  ///
  /// In ar, this message translates to:
  /// **'الشروحات والمواد الطقسية'**
  String get tileLiturgyTitle;

  /// No description provided for @tileLiturgySubtitle.
  ///
  /// In ar, this message translates to:
  /// **'شروحات ومراجع الطقس'**
  String get tileLiturgySubtitle;

  /// No description provided for @tileMemorizationTitle.
  ///
  /// In ar, this message translates to:
  /// **'المحفوظات والمراجعات'**
  String get tileMemorizationTitle;

  /// No description provided for @tileMemorizationSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'متابعة المحفوظات والمراجعات'**
  String get tileMemorizationSubtitle;

  /// No description provided for @tileLibraryTitle.
  ///
  /// In ar, this message translates to:
  /// **'مكتبة مركزية'**
  String get tileLibraryTitle;

  /// No description provided for @tileLibrarySubtitle.
  ///
  /// In ar, this message translates to:
  /// **'ملفات PDF لكل المواد'**
  String get tileLibrarySubtitle;

  /// No description provided for @tileAttendanceTitle.
  ///
  /// In ar, this message translates to:
  /// **'الحضور والغياب'**
  String get tileAttendanceTitle;

  /// No description provided for @tileAttendanceSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'متابعة الحضور والتقييمات'**
  String get tileAttendanceSubtitle;

  /// No description provided for @tileAchievementsTitle.
  ///
  /// In ar, this message translates to:
  /// **'ملف إنجازي'**
  String get tileAchievementsTitle;

  /// No description provided for @tileAchievementsSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'إنجازاتي وتقييماتي'**
  String get tileAchievementsSubtitle;

  /// No description provided for @tileRecitationsTitle.
  ///
  /// In ar, this message translates to:
  /// **'التسميعات'**
  String get tileRecitationsTitle;

  /// No description provided for @tileRecitationsSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل واستماع لتسميعاتك'**
  String get tileRecitationsSubtitle;

  /// No description provided for @navHome.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get navHome;

  /// No description provided for @navLibrary.
  ///
  /// In ar, this message translates to:
  /// **'مكتبة المعرفة'**
  String get navLibrary;

  /// No description provided for @navAbout.
  ///
  /// In ar, this message translates to:
  /// **'عن المدرسة'**
  String get navAbout;

  /// No description provided for @navAccount.
  ///
  /// In ar, this message translates to:
  /// **'حسابي'**
  String get navAccount;

  /// No description provided for @aboutSchoolTitle.
  ///
  /// In ar, this message translates to:
  /// **'عن المدرسة'**
  String get aboutSchoolTitle;

  /// No description provided for @aboutSchoolBody.
  ///
  /// In ar, this message translates to:
  /// **'مدرسة الشمامسة بكنيسة مارجرجس الروماني، نزلة حنا. تهدف إلى خدمة أبناء الكنيسة بالتعليم والمتابعة.'**
  String get aboutSchoolBody;

  /// No description provided for @comingSoon.
  ///
  /// In ar, this message translates to:
  /// **'قريباً'**
  String get comingSoon;

  /// No description provided for @placeholderBody.
  ///
  /// In ar, this message translates to:
  /// **'هذه الشاشة قيد التجهيز وستكون متاحة قريباً.'**
  String get placeholderBody;

  /// No description provided for @back.
  ///
  /// In ar, this message translates to:
  /// **'رجوع'**
  String get back;

  /// No description provided for @signOut.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get signOut;

  /// No description provided for @adminHomeTitle.
  ///
  /// In ar, this message translates to:
  /// **'لوحة الإدارة'**
  String get adminHomeTitle;

  /// No description provided for @adminHomeSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'إدارة المراحل والفصول والمستخدمين'**
  String get adminHomeSubtitle;

  /// No description provided for @adminSignedInAs.
  ///
  /// In ar, this message translates to:
  /// **'مسجل الدخول باسم'**
  String get adminSignedInAs;

  /// No description provided for @adminBadge.
  ///
  /// In ar, this message translates to:
  /// **'مدير النظام'**
  String get adminBadge;

  /// No description provided for @adminCardStages.
  ///
  /// In ar, this message translates to:
  /// **'المراحل'**
  String get adminCardStages;

  /// No description provided for @adminCardClasses.
  ///
  /// In ar, this message translates to:
  /// **'الفصول'**
  String get adminCardClasses;

  /// No description provided for @adminCardUsers.
  ///
  /// In ar, this message translates to:
  /// **'المستخدمون'**
  String get adminCardUsers;

  /// No description provided for @adminCardAnnouncements.
  ///
  /// In ar, this message translates to:
  /// **'الإعلانات'**
  String get adminCardAnnouncements;

  /// No description provided for @adminCardComingSoon.
  ///
  /// In ar, this message translates to:
  /// **'قريباً'**
  String get adminCardComingSoon;

  /// No description provided for @adminWebHint.
  ///
  /// In ar, this message translates to:
  /// **'يمكنك إدارة البيانات من لوحة التحكم على الويب.'**
  String get adminWebHint;

  /// No description provided for @configurationTitle.
  ///
  /// In ar, this message translates to:
  /// **'إعداد التطبيق'**
  String get configurationTitle;

  /// No description provided for @configurationBody.
  ///
  /// In ar, this message translates to:
  /// **'لم يتم ضبط اتصال Supabase. أضف SUPABASE_URL و SUPABASE_ANON_KEY إلى ملف .env ثم أعد تشغيل التطبيق.'**
  String get configurationBody;

  /// No description provided for @genericError.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ غير متوقع. حاول مرة أخرى.'**
  String get genericError;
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
