// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Al7an';

  @override
  String get churchName => 'Saint George Roman Church';

  @override
  String get churchSubtitle => 'Deacons\' School - Nazlet Hanna';

  @override
  String get headerTagline => 'Service .. Teaching .. Follow-up';

  @override
  String get statusOnline => 'Online now';

  @override
  String get statusBadgeHint => 'Content is available any time';

  @override
  String get signInTitle => 'Sign in';

  @override
  String get signInSubtitle =>
      'Welcome to the deacons\' school. Sign in to continue.';

  @override
  String get emailLabel => 'Email address';

  @override
  String get emailHint => 'name@example.com';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordHint => 'Enter your password';

  @override
  String get signInButton => 'Sign in';

  @override
  String get signingInButton => 'Signing in...';

  @override
  String get invalidEmail => 'Enter a valid email address.';

  @override
  String get passwordRequired => 'Enter your password.';

  @override
  String get invalidCredentials =>
      'The email address or password is incorrect.';

  @override
  String get signInFailed => 'Sign-in failed. Please try again.';

  @override
  String get profileLoadFailed =>
      'Could not load your account. Contact an administrator.';

  @override
  String homeGreeting(String name) {
    return 'Welcome, $name';
  }

  @override
  String get homeSectionTitle => 'Choose a service';

  @override
  String get homeSectionSubtitle => 'Everything you need in one place';

  @override
  String get tileCopticTitle => 'Coptic language lessons';

  @override
  String get tileCopticSubtitle => 'Curriculum and language files';

  @override
  String get tileHymnsTitle => 'Hymn files';

  @override
  String get tileHymnsSubtitle => 'Recordings and recitations';

  @override
  String get tileLiturgyTitle => 'Liturgical explanations';

  @override
  String get tileLiturgySubtitle => 'Liturgy guides and references';

  @override
  String get tileMemorizationTitle => 'Memorization and reviews';

  @override
  String get tileMemorizationSubtitle => 'Track memorization and revision';

  @override
  String get tileLibraryTitle => 'Central library';

  @override
  String get tileLibrarySubtitle => 'PDF files for every subject';

  @override
  String get tileAttendanceTitle => 'Attendance';

  @override
  String get tileAttendanceSubtitle => 'Attendance and assessments';

  @override
  String get tileAchievementsTitle => 'My achievement file';

  @override
  String get tileAchievementsSubtitle => 'Achievements and assessments';

  @override
  String get tileRecitationsTitle => 'Recitations';

  @override
  String get tileRecitationsSubtitle => 'Record and listen to your recitations';

  @override
  String get navHome => 'Home';

  @override
  String get navLibrary => 'Knowledge library';

  @override
  String get navAbout => 'About';

  @override
  String get navAccount => 'Account';

  @override
  String get aboutSchoolTitle => 'About the school';

  @override
  String get aboutSchoolBody =>
      'The deacons\' school of Saint George Roman Church in Nazlet Hanna serves the church through teaching and follow-up.';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get placeholderBody =>
      'This screen is being prepared and will be available soon.';

  @override
  String get back => 'Back';

  @override
  String get signOut => 'Sign out';

  @override
  String get adminHomeTitle => 'Admin panel';

  @override
  String get adminHomeSubtitle => 'Manage stages, classes and users';

  @override
  String get adminSignedInAs => 'Signed in as';

  @override
  String get adminBadge => 'Administrator';

  @override
  String get adminCardStages => 'Stages';

  @override
  String get adminCardClasses => 'Classes';

  @override
  String get adminCardUsers => 'Users';

  @override
  String get adminCardAnnouncements => 'Announcements';

  @override
  String get adminCardComingSoon => 'Coming soon';

  @override
  String get adminWebHint => 'You can manage data from the web dashboard.';

  @override
  String get configurationTitle => 'App configuration';

  @override
  String get configurationBody =>
      'Supabase is not configured. Add SUPABASE_URL and SUPABASE_ANON_KEY to .env and restart the app.';

  @override
  String get genericError => 'Something went wrong. Please try again.';
}
