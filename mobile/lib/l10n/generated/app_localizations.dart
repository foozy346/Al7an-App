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

  /// No description provided for @libraryTitle.
  ///
  /// In ar, this message translates to:
  /// **'مكتبة الألحان'**
  String get libraryTitle;

  /// No description provided for @librarySubtitle.
  ///
  /// In ar, this message translates to:
  /// **'استمع واقرأ نصوص الألحان'**
  String get librarySubtitle;

  /// No description provided for @searchHymnsHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن لحن بالعنوان'**
  String get searchHymnsHint;

  /// No description provided for @filterStage.
  ///
  /// In ar, this message translates to:
  /// **'المرحلة'**
  String get filterStage;

  /// No description provided for @filterOccasion.
  ///
  /// In ar, this message translates to:
  /// **'المناسبة'**
  String get filterOccasion;

  /// No description provided for @filterAll.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get filterAll;

  /// No description provided for @clearFilters.
  ///
  /// In ar, this message translates to:
  /// **'مسح التصفية'**
  String get clearFilters;

  /// No description provided for @libraryEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد ألحان بعد'**
  String get libraryEmptyTitle;

  /// No description provided for @libraryEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'ستظهر هنا الألحان المنشورة من لوحة التحكم.'**
  String get libraryEmptyBody;

  /// No description provided for @libraryNoResultsTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد نتائج'**
  String get libraryNoResultsTitle;

  /// No description provided for @libraryNoResultsBody.
  ///
  /// In ar, this message translates to:
  /// **'جرّب تعديل البحث أو التصفية.'**
  String get libraryNoResultsBody;

  /// No description provided for @libraryLoadError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل مكتبة الألحان. تحقق من الاتصال وحاول مرة أخرى.'**
  String get libraryLoadError;

  /// No description provided for @retry.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get retry;

  /// No description provided for @statusOffline.
  ///
  /// In ar, this message translates to:
  /// **'غير متصل'**
  String get statusOffline;

  /// No description provided for @lastSynced.
  ///
  /// In ar, this message translates to:
  /// **'آخر تحديث {time}'**
  String lastSynced(String time);

  /// No description provided for @hymnCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} لحن'**
  String hymnCount(int count);

  /// No description provided for @unknownStage.
  ///
  /// In ar, this message translates to:
  /// **'مرحلة غير محددة'**
  String get unknownStage;

  /// No description provided for @noOccasion.
  ///
  /// In ar, this message translates to:
  /// **'بدون مناسبة'**
  String get noOccasion;

  /// No description provided for @hasAudio.
  ///
  /// In ar, this message translates to:
  /// **'يتوفر تسجيل'**
  String get hasAudio;

  /// No description provided for @noAudio.
  ///
  /// In ar, this message translates to:
  /// **'بدون تسجيل'**
  String get noAudio;

  /// No description provided for @downloadAction.
  ///
  /// In ar, this message translates to:
  /// **'تنزيل'**
  String get downloadAction;

  /// No description provided for @downloadingAction.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التنزيل...'**
  String get downloadingAction;

  /// No description provided for @downloadedAction.
  ///
  /// In ar, this message translates to:
  /// **'تم التنزيل'**
  String get downloadedAction;

  /// No description provided for @downloadFailedAction.
  ///
  /// In ar, this message translates to:
  /// **'فشل التنزيل'**
  String get downloadFailedAction;

  /// No description provided for @cancelDownload.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get cancelDownload;

  /// No description provided for @retryDownload.
  ///
  /// In ar, this message translates to:
  /// **'إعادة التنزيل'**
  String get retryDownload;

  /// No description provided for @deleteDownload.
  ///
  /// In ar, this message translates to:
  /// **'حذف التنزيل'**
  String get deleteDownload;

  /// No description provided for @downloadAll.
  ///
  /// In ar, this message translates to:
  /// **'تنزيل الكل'**
  String get downloadAll;

  /// No description provided for @downloadStage.
  ///
  /// In ar, this message translates to:
  /// **'تنزيل ألحان المرحلة'**
  String get downloadStage;

  /// No description provided for @downloadOccasion.
  ///
  /// In ar, this message translates to:
  /// **'تنزيل ألحان المناسبة'**
  String get downloadOccasion;

  /// No description provided for @downloadNoHymns.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد ألحان قابلة للتنزيل في هذا الاختيار.'**
  String get downloadNoHymns;

  /// No description provided for @storageLoadError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل قائمة التنزيلات.'**
  String get storageLoadError;

  /// No description provided for @storageTitle.
  ///
  /// In ar, this message translates to:
  /// **'التنزيلات'**
  String get storageTitle;

  /// No description provided for @storageSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'إدارة الملفات المحفوظة على الجهاز'**
  String get storageSubtitle;

  /// No description provided for @storageEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد تنزيلات'**
  String get storageEmptyTitle;

  /// No description provided for @storageEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'نزّل الألحان من المكتبة للاستماع دون إنترنت.'**
  String get storageEmptyBody;

  /// No description provided for @storageUsed.
  ///
  /// In ar, this message translates to:
  /// **'المساحة المستخدمة'**
  String get storageUsed;

  /// No description provided for @deleteAllDownloads.
  ///
  /// In ar, this message translates to:
  /// **'حذف كل التنزيلات'**
  String get deleteAllDownloads;

  /// No description provided for @deleteAllConfirm.
  ///
  /// In ar, this message translates to:
  /// **'هل تريد حذف كل التنزيلات؟'**
  String get deleteAllConfirm;

  /// No description provided for @deleteOneConfirm.
  ///
  /// In ar, this message translates to:
  /// **'هل تريد حذف تنزيل هذا اللحن؟'**
  String get deleteOneConfirm;

  /// No description provided for @delete.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get delete;

  /// No description provided for @cancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get cancel;

  /// No description provided for @readerTitle.
  ///
  /// In ar, this message translates to:
  /// **'قراءة اللحن'**
  String get readerTitle;

  /// No description provided for @hymnNotFound.
  ///
  /// In ar, this message translates to:
  /// **'تعذر العثور على هذا اللحن. قد يكون غير منشور أو محذوفاً.'**
  String get hymnNotFound;

  /// No description provided for @textCoptic.
  ///
  /// In ar, this message translates to:
  /// **'قبطي'**
  String get textCoptic;

  /// No description provided for @textTransliteration.
  ///
  /// In ar, this message translates to:
  /// **'نطق'**
  String get textTransliteration;

  /// No description provided for @textArabic.
  ///
  /// In ar, this message translates to:
  /// **'عربي'**
  String get textArabic;

  /// No description provided for @fontSizeLabel.
  ///
  /// In ar, this message translates to:
  /// **'حجم الخط'**
  String get fontSizeLabel;

  /// No description provided for @increaseFont.
  ///
  /// In ar, this message translates to:
  /// **'تكبير الخط'**
  String get increaseFont;

  /// No description provided for @decreaseFont.
  ///
  /// In ar, this message translates to:
  /// **'تصغير الخط'**
  String get decreaseFont;

  /// No description provided for @resetFont.
  ///
  /// In ar, this message translates to:
  /// **'الحجم الافتراضي'**
  String get resetFont;

  /// No description provided for @textEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد نص لهذا العمود بعد.'**
  String get textEmpty;

  /// No description provided for @readerSettings.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات القراءة'**
  String get readerSettings;

  /// No description provided for @readerSelectColumns.
  ///
  /// In ar, this message translates to:
  /// **'اختر عموداً واحداً على الأقل لعرض النص.'**
  String get readerSelectColumns;

  /// No description provided for @showText.
  ///
  /// In ar, this message translates to:
  /// **'إظهار النص'**
  String get showText;

  /// No description provided for @hideText.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء النص'**
  String get hideText;

  /// No description provided for @audioRecording.
  ///
  /// In ar, this message translates to:
  /// **'التسجيل الصوتي'**
  String get audioRecording;

  /// No description provided for @play.
  ///
  /// In ar, this message translates to:
  /// **'تشغيل'**
  String get play;

  /// No description provided for @pause.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف مؤقت'**
  String get pause;

  /// No description provided for @stop.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف'**
  String get stop;

  /// No description provided for @playbackSpeed.
  ///
  /// In ar, this message translates to:
  /// **'سرعة التشغيل'**
  String get playbackSpeed;

  /// No description provided for @loopMode.
  ///
  /// In ar, this message translates to:
  /// **'التكرار'**
  String get loopMode;

  /// No description provided for @loopOff.
  ///
  /// In ar, this message translates to:
  /// **'بدون تكرار'**
  String get loopOff;

  /// No description provided for @loopWhole.
  ///
  /// In ar, this message translates to:
  /// **'تكرار اللحن'**
  String get loopWhole;

  /// No description provided for @loopSegment.
  ///
  /// In ar, this message translates to:
  /// **'تكرار مقطع'**
  String get loopSegment;

  /// No description provided for @segmentStart.
  ///
  /// In ar, this message translates to:
  /// **'بداية المقطع'**
  String get segmentStart;

  /// No description provided for @segmentEnd.
  ///
  /// In ar, this message translates to:
  /// **'نهاية المقطع'**
  String get segmentEnd;

  /// No description provided for @applySegment.
  ///
  /// In ar, this message translates to:
  /// **'تطبيق المقطع'**
  String get applySegment;

  /// No description provided for @clearSegment.
  ///
  /// In ar, this message translates to:
  /// **'إزالة المقطع'**
  String get clearSegment;

  /// No description provided for @invalidSegment.
  ///
  /// In ar, this message translates to:
  /// **'نهاية المقطع يجب أن تكون بعد بدايته وداخل مدة التسجيل.'**
  String get invalidSegment;

  /// No description provided for @segmentSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم تكرار المقطع المحدد.'**
  String get segmentSaved;

  /// No description provided for @audioNoRecording.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد تسجيل صوتي لهذا اللحن.'**
  String get audioNoRecording;

  /// No description provided for @audioOffline.
  ///
  /// In ar, this message translates to:
  /// **'هذا اللحن غير متاح دون اتصال. نزّله أولاً للاستماع.'**
  String get audioOffline;

  /// No description provided for @audioFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تشغيل التسجيل. حاول مرة أخرى.'**
  String get audioFailed;

  /// No description provided for @nowPlaying.
  ///
  /// In ar, this message translates to:
  /// **'يعمل الآن'**
  String get nowPlaying;

  /// No description provided for @playerTitle.
  ///
  /// In ar, this message translates to:
  /// **'مشغل الألحان'**
  String get playerTitle;

  /// No description provided for @seekPosition.
  ///
  /// In ar, this message translates to:
  /// **'موضع التشغيل'**
  String get seekPosition;

  /// No description provided for @downloadedBadge.
  ///
  /// In ar, this message translates to:
  /// **'متاح دون إنترنت'**
  String get downloadedBadge;

  /// No description provided for @totalCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} عنصر'**
  String totalCount(int count);

  /// No description provided for @downloadCompleted.
  ///
  /// In ar, this message translates to:
  /// **'تم تنزيل اللحن.'**
  String get downloadCompleted;

  /// No description provided for @downloadCanceled.
  ///
  /// In ar, this message translates to:
  /// **'تم إلغاء التنزيل.'**
  String get downloadCanceled;

  /// No description provided for @downloadDeleted.
  ///
  /// In ar, this message translates to:
  /// **'تم حذف التنزيل.'**
  String get downloadDeleted;

  /// No description provided for @downloadFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تنزيل اللحن.'**
  String get downloadFailed;

  /// No description provided for @downloadAllStarted.
  ///
  /// In ar, this message translates to:
  /// **'بدأ تنزيل {count} لحن.'**
  String downloadAllStarted(int count);

  /// No description provided for @downloadProgress.
  ///
  /// In ar, this message translates to:
  /// **'{percent}%'**
  String downloadProgress(int percent);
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
