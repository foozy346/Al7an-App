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

  @override
  String get libraryTitle => 'Hymn library';

  @override
  String get librarySubtitle => 'Listen and read hymn texts';

  @override
  String get searchHymnsHint => 'Search hymns by title';

  @override
  String get filterStage => 'Stage';

  @override
  String get filterOccasion => 'Occasion';

  @override
  String get filterAll => 'All';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get libraryEmptyTitle => 'No hymns yet';

  @override
  String get libraryEmptyBody =>
      'Published hymns from the admin panel will appear here.';

  @override
  String get libraryNoResultsTitle => 'No results';

  @override
  String get libraryNoResultsBody => 'Try changing the search or filters.';

  @override
  String get libraryLoadError =>
      'Could not load the hymn library. Check your connection and try again.';

  @override
  String get retry => 'Try again';

  @override
  String get statusOffline => 'Offline';

  @override
  String lastSynced(String time) {
    return 'Updated $time';
  }

  @override
  String hymnCount(int count) {
    return '$count hymns';
  }

  @override
  String get unknownStage => 'Unspecified stage';

  @override
  String get noOccasion => 'No occasion';

  @override
  String get hasAudio => 'Recording available';

  @override
  String get noAudio => 'No recording';

  @override
  String get downloadAction => 'Download';

  @override
  String get downloadingAction => 'Downloading...';

  @override
  String get downloadedAction => 'Downloaded';

  @override
  String get downloadFailedAction => 'Download failed';

  @override
  String get cancelDownload => 'Cancel';

  @override
  String get retryDownload => 'Retry download';

  @override
  String get deleteDownload => 'Delete download';

  @override
  String get downloadAll => 'Download all';

  @override
  String get downloadStage => 'Download this stage';

  @override
  String get downloadOccasion => 'Download this occasion';

  @override
  String get downloadNoHymns => 'No downloadable hymns in this selection.';

  @override
  String get storageLoadError => 'Could not load the download list.';

  @override
  String get storageTitle => 'Downloads';

  @override
  String get storageSubtitle => 'Manage files saved on this device';

  @override
  String get storageEmptyTitle => 'No downloads yet';

  @override
  String get storageEmptyBody =>
      'Download hymns from the library to listen offline.';

  @override
  String get storageUsed => 'Storage used';

  @override
  String get deleteAllDownloads => 'Delete all downloads';

  @override
  String get deleteAllConfirm => 'Delete all downloads?';

  @override
  String get deleteOneConfirm => 'Delete this download?';

  @override
  String get delete => 'Delete';

  @override
  String get cancel => 'Cancel';

  @override
  String get readerTitle => 'Hymn text';

  @override
  String get hymnNotFound =>
      'This hymn could not be found. It may be unpublished or deleted.';

  @override
  String get textCoptic => 'Coptic';

  @override
  String get textTransliteration => 'Transliteration';

  @override
  String get textArabic => 'Arabic';

  @override
  String get fontSizeLabel => 'Font size';

  @override
  String get increaseFont => 'Increase font size';

  @override
  String get decreaseFont => 'Decrease font size';

  @override
  String get resetFont => 'Default size';

  @override
  String get textEmpty => 'There is no text in this column yet.';

  @override
  String get readerSettings => 'Reading settings';

  @override
  String get readerSelectColumns =>
      'Choose at least one column to show the text.';

  @override
  String get showText => 'Show text';

  @override
  String get hideText => 'Hide text';

  @override
  String get audioRecording => 'Recording';

  @override
  String get play => 'Play';

  @override
  String get pause => 'Pause';

  @override
  String get stop => 'Stop';

  @override
  String get playbackSpeed => 'Playback speed';

  @override
  String get loopMode => 'Repeat';

  @override
  String get loopOff => 'No repeat';

  @override
  String get loopWhole => 'Repeat hymn';

  @override
  String get loopSegment => 'Repeat segment';

  @override
  String get segmentStart => 'Segment start';

  @override
  String get segmentEnd => 'Segment end';

  @override
  String get applySegment => 'Apply segment';

  @override
  String get clearSegment => 'Clear segment';

  @override
  String get invalidSegment =>
      'The segment end must follow the start and stay within the recording.';

  @override
  String get segmentSaved => 'Segment repeat is on.';

  @override
  String get audioNoRecording => 'This hymn has no recording.';

  @override
  String get audioOffline =>
      'This hymn is unavailable offline. Download it first.';

  @override
  String get audioFailed => 'Could not play the recording. Try again.';

  @override
  String get nowPlaying => 'Now playing';

  @override
  String get playerTitle => 'Hymn player';

  @override
  String get seekPosition => 'Playback position';

  @override
  String get downloadedBadge => 'Available offline';

  @override
  String totalCount(int count) {
    return '$count items';
  }

  @override
  String get downloadCompleted => 'Hymn downloaded.';

  @override
  String get downloadCanceled => 'Download cancelled.';

  @override
  String get downloadDeleted => 'Download deleted.';

  @override
  String get downloadFailed => 'Could not download the hymn.';

  @override
  String downloadAllStarted(int count) {
    return 'Downloading $count hymns.';
  }

  @override
  String downloadProgress(int percent) {
    return '$percent%';
  }
}
