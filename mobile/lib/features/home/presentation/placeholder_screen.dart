import 'package:al7an_app/core/theme/app_theme.dart';
import 'package:al7an_app/features/auth/domain/app_user.dart';
import 'package:al7an_app/features/home/domain/home_section.dart';
import 'package:al7an_app/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({
    super.key,
    required this.sectionId,
    required this.user,
    required this.onSignOut,
  });

  final String sectionId;
  final AppUser user;
  final Future<void> Function() onSignOut;

  HomeSection? get _section {
    final fromMenu = HomeSection.byId(sectionId);
    if (fromMenu != null) {
      return fromMenu;
    }
    if (sectionId == 'about') {
      return HomeSection.about;
    }
    if (sectionId == 'profile') {
      return HomeSection.profile;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final section = _section;
    final title = section?.titleFor(l10n) ?? l10n.comingSoon;
    final isAbout = sectionId == 'about';
    final isProfile = sectionId == 'profile';

    return Scaffold(
      key: const Key('placeholderScreen'),
      appBar: AppBar(
        title: Text(title),
        leading: IconButton(
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/home');
            }
          },
          icon: const Icon(Icons.arrow_forward_rounded),
          tooltip: l10n.back,
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      color: (section?.accent ?? AppPalette.navy).withValues(
                        alpha: 0.12,
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      section?.icon ?? Icons.auto_awesome_rounded,
                      size: 44,
                      color: section?.accent ?? AppPalette.navy,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: theme.colorScheme.onSurface,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (isAbout)
                    Text(
                      l10n.aboutSchoolBody,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontSize: 14,
                        height: 1.8,
                      ),
                    )
                  else if (isProfile)
                    _ProfileBody(user: user, onSignOut: onSignOut)
                  else ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppPalette.gold.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        l10n.comingSoon,
                        style: const TextStyle(
                          color: Color(0xFF8A6420),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      l10n.placeholderBody,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontSize: 14,
                        height: 1.7,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileBody extends StatelessWidget {
  const _ProfileBody({required this.user, required this.onSignOut});

  final AppUser user;
  final Future<void> Function() onSignOut;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final initial = user.displayName.isEmpty
        ? '?'
        : user.displayName.substring(0, 1);

    return Column(
      children: [
        Container(
          margin: const EdgeInsets.only(top: 6),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: theme.brightness == Brightness.dark
                ? AppPalette.nightCard
                : Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6),
            ),
          ),
          child: Column(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: AppPalette.gold,
                child: Text(
                  initial,
                  style: const TextStyle(
                    color: AppPalette.navyDeep,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                user.displayName,
                style: TextStyle(
                  color: theme.colorScheme.onSurface,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                user.email,
                textDirection: TextDirection.ltr,
                style: TextStyle(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: (user.isAdmin ? AppPalette.navy : AppPalette.success)
                      .withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  user.isAdmin ? l10n.adminBadge : l10n.statusOnline,
                  style: TextStyle(
                    color: user.isAdmin ? AppPalette.navy : AppPalette.success,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            key: const Key('placeholderSignOutButton'),
            onPressed: () async {
              await onSignOut();
            },
            icon: const Icon(Icons.logout_rounded),
            label: Text(l10n.signOut),
            style: OutlinedButton.styleFrom(
              foregroundColor: theme.colorScheme.error,
              minimumSize: const Size.fromHeight(52),
              side: BorderSide(
                color: theme.colorScheme.error.withValues(alpha: 0.5),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
