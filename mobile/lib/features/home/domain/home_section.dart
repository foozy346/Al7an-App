import 'package:al7an_app/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

typedef SectionLabel = String Function(AppLocalizations l10n);

class HomeSection {
  const HomeSection({
    required this.id,
    required this.icon,
    required this.accent,
    required this.title,
    required this.subtitle,
  });

  final String id;
  final IconData icon;
  final Color accent;
  final SectionLabel title;
  final SectionLabel subtitle;

  String titleFor(AppLocalizations l10n) => title(l10n);
  String subtitleFor(AppLocalizations l10n) => subtitle(l10n);

  static const List<HomeSection> menu = [
    HomeSection(
      id: 'coptic',
      icon: Icons.translate_rounded,
      accent: Color(0xFF1D4E89),
      title: _copticTitle,
      subtitle: _copticSubtitle,
    ),
    HomeSection(
      id: 'hymns',
      icon: Icons.library_music_rounded,
      accent: Color(0xFF8A5A2B),
      title: _hymnsTitle,
      subtitle: _hymnsSubtitle,
    ),
    HomeSection(
      id: 'liturgy',
      icon: Icons.auto_stories_rounded,
      accent: Color(0xFF6A4C93),
      title: _liturgyTitle,
      subtitle: _liturgySubtitle,
    ),
    HomeSection(
      id: 'memorization',
      icon: Icons.psychology_alt_rounded,
      accent: Color(0xFF2A7F7A),
      title: _memorizationTitle,
      subtitle: _memorizationSubtitle,
    ),
    HomeSection(
      id: 'library',
      icon: Icons.local_library_rounded,
      accent: Color(0xFFB65A3C),
      title: _libraryTitle,
      subtitle: _librarySubtitle,
    ),
    HomeSection(
      id: 'attendance',
      icon: Icons.event_available_rounded,
      accent: Color(0xFF3A7D44),
      title: _attendanceTitle,
      subtitle: _attendanceSubtitle,
    ),
    HomeSection(
      id: 'achievements',
      icon: Icons.workspace_premium_rounded,
      accent: Color(0xFFC9A24A),
      title: _achievementsTitle,
      subtitle: _achievementsSubtitle,
    ),
    HomeSection(
      id: 'recitations',
      icon: Icons.mic_rounded,
      accent: Color(0xFF5B6C8F),
      title: _recitationsTitle,
      subtitle: _recitationsSubtitle,
    ),
  ];

  static HomeSection? byId(String id) {
    for (final section in menu) {
      if (section.id == id) {
        return section;
      }
    }
    return null;
  }

  static const about = HomeSection(
    id: 'about',
    icon: Icons.info_outline_rounded,
    accent: Color(0xFF1D4E89),
    title: _aboutTitle,
    subtitle: _aboutSubtitle,
  );

  static const profile = HomeSection(
    id: 'profile',
    icon: Icons.person_rounded,
    accent: Color(0xFF8A5A2B),
    title: _profileTitle,
    subtitle: _profileSubtitle,
  );

  static String _copticTitle(AppLocalizations l10n) => l10n.tileCopticTitle;
  static String _copticSubtitle(AppLocalizations l10n) =>
      l10n.tileCopticSubtitle;
  static String _hymnsTitle(AppLocalizations l10n) => l10n.tileHymnsTitle;
  static String _hymnsSubtitle(AppLocalizations l10n) => l10n.tileHymnsSubtitle;
  static String _liturgyTitle(AppLocalizations l10n) => l10n.tileLiturgyTitle;
  static String _liturgySubtitle(AppLocalizations l10n) =>
      l10n.tileLiturgySubtitle;
  static String _memorizationTitle(AppLocalizations l10n) =>
      l10n.tileMemorizationTitle;
  static String _memorizationSubtitle(AppLocalizations l10n) =>
      l10n.tileMemorizationSubtitle;
  static String _libraryTitle(AppLocalizations l10n) => l10n.tileLibraryTitle;
  static String _librarySubtitle(AppLocalizations l10n) =>
      l10n.tileLibrarySubtitle;
  static String _attendanceTitle(AppLocalizations l10n) =>
      l10n.tileAttendanceTitle;
  static String _attendanceSubtitle(AppLocalizations l10n) =>
      l10n.tileAttendanceSubtitle;
  static String _achievementsTitle(AppLocalizations l10n) =>
      l10n.tileAchievementsTitle;
  static String _achievementsSubtitle(AppLocalizations l10n) =>
      l10n.tileAchievementsSubtitle;
  static String _recitationsTitle(AppLocalizations l10n) =>
      l10n.tileRecitationsTitle;
  static String _recitationsSubtitle(AppLocalizations l10n) =>
      l10n.tileRecitationsSubtitle;
  static String _aboutTitle(AppLocalizations l10n) => l10n.aboutSchoolTitle;
  static String _aboutSubtitle(AppLocalizations l10n) => l10n.navAbout;
  static String _profileTitle(AppLocalizations l10n) => l10n.navAccount;
  static String _profileSubtitle(AppLocalizations l10n) => l10n.adminSignedInAs;
}
