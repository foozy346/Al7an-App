import 'package:al7an_app/features/auth/domain/app_user.dart';
import 'package:al7an_app/features/home/domain/home_section.dart';
import 'package:al7an_app/features/home/presentation/widgets/home_header.dart';
import 'package:al7an_app/features/home/presentation/widgets/menu_tile.dart';
import 'package:al7an_app/features/hymns/data/connectivity_service.dart';
import 'package:al7an_app/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.user, this.connectivity});

  final AppUser user;
  final ConnectivityService? connectivity;

  void _openSection(BuildContext context, String sectionId) {
    if (sectionId == 'hymns') {
      context.push('/home/hymns');
      return;
    }
    context.push('/home/section/$sectionId');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: HomeHeader(user: user, connectivity: connectivity),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 14),
            sliver: SliverToBoxAdapter(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.homeSectionTitle,
                          style: TextStyle(
                            color: theme.colorScheme.onSurface,
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.homeSectionSubtitle,
                          style: TextStyle(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 10,
                    height: 10,
                    margin: const EdgeInsets.only(bottom: 7),
                    decoration: const BoxDecoration(
                      color: Color(0xFFC9A24A),
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 0.92,
              ),
              delegate: SliverChildBuilderDelegate((context, index) {
                final section = HomeSection.menu[index];
                return MenuTile(
                  section: section,
                  title: section.titleFor(l10n),
                  subtitle: section.subtitleFor(l10n),
                  onTap: () => _openSection(context, section.id),
                );
              }, childCount: HomeSection.menu.length),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 26)),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        key: const Key('homeBottomNav'),
        selectedIndex: 0,
        onDestinationSelected: (index) {
          switch (index) {
            case 0:
              context.go('/home');
              break;
            case 1:
              _openSection(context, 'library');
              break;
            case 2:
              _openSection(context, 'about');
              break;
            case 3:
              _openSection(context, 'profile');
              break;
          }
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: l10n.navHome,
          ),
          NavigationDestination(
            icon: const Icon(Icons.local_library_outlined),
            selectedIcon: const Icon(Icons.local_library_rounded),
            label: l10n.navLibrary,
          ),
          NavigationDestination(
            icon: const Icon(Icons.info_outline_rounded),
            selectedIcon: const Icon(Icons.info_rounded),
            label: l10n.navAbout,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline_rounded),
            selectedIcon: const Icon(Icons.person_rounded),
            label: l10n.navAccount,
          ),
        ],
      ),
    );
  }
}
