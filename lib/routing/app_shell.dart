import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_app_starter/l10n/app_localizations.dart';

/// The navigation bar around the tabs.
///
/// Every tab is a branch with a navigator of its own, so it keeps its scroll
/// position and its open screens while the user is on another one.
class AppShell extends StatelessWidget {
  const AppShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (int index) => navigationShell.goBranch(
          index,
          // Tapping the current tab goes back to its first screen.
          initialLocation: index == navigationShell.currentIndex,
        ),
        // In the order of the branches in routes.dart.
        destinations: <Widget>[
          NavigationDestination(
            icon: const Icon(Icons.catching_pokemon),
            label: l10n.appTitle,
          ),
          NavigationDestination(
            icon: const Icon(Icons.favorite_border),
            selectedIcon: const Icon(Icons.favorite),
            label: l10n.favoritesTitle,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings),
            label: l10n.settingsTitle,
          ),
        ],
      ),
    );
  }
}
