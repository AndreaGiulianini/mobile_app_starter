import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_app_starter/router/app_shell.dart';
import 'package:mobile_app_starter/screens/favorites_screen/favorites_screen.dart';
import 'package:mobile_app_starter/screens/pokedex_screen/pokedex_screen.dart';
import 'package:mobile_app_starter/screens/pokemon_detail_screen/pokemon_detail_screen.dart';
import 'package:mobile_app_starter/screens/settings_screen/settings_screen.dart';

part 'routes.g.dart';

@TypedStatefulShellRoute<AppShellRoute>(
  branches: <TypedStatefulShellBranch<StatefulShellBranchData>>[
    TypedStatefulShellBranch<PokedexBranch>(
      routes: <TypedRoute<RouteData>>[
        TypedGoRoute<PokedexScreenPage>(
          path: '/',
          routes: <TypedRoute<RouteData>>[
            TypedGoRoute<PokemonDetailPage>(path: 'pokemon/:id'),
          ],
        ),
      ],
    ),
    TypedStatefulShellBranch<FavoritesBranch>(
      routes: <TypedRoute<RouteData>>[
        TypedGoRoute<FavoritesPage>(
          path: '/favorites',
          routes: <TypedRoute<RouteData>>[
            TypedGoRoute<FavoriteDetailPage>(path: ':id'),
          ],
        ),
      ],
    ),
    TypedStatefulShellBranch<SettingsBranch>(
      routes: <TypedRoute<RouteData>>[
        TypedGoRoute<SettingsPage>(path: '/settings'),
      ],
    ),
  ],
)
class AppShellRoute extends StatefulShellRouteData {
  const AppShellRoute();

  @override
  Widget builder(
    BuildContext context,
    GoRouterState state,
    StatefulNavigationShell navigationShell,
  ) => AppShell(navigationShell: navigationShell);
}

class PokedexBranch extends StatefulShellBranchData {
  const PokedexBranch();
}

class FavoritesBranch extends StatefulShellBranchData {
  const FavoritesBranch();
}

class SettingsBranch extends StatefulShellBranchData {
  const SettingsBranch();
}

class PokedexScreenPage extends GoRouteData with $PokedexScreenPage {
  const PokedexScreenPage();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const PokedexScreen();
}

/// Detail route, nested under the Pokédex so `pop` returns to the list.
class PokemonDetailPage extends GoRouteData with $PokemonDetailPage {
  const PokemonDetailPage({required this.id});

  final int id;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      PokemonDetailScreen(id: id);
}

class FavoritesPage extends GoRouteData with $FavoritesPage {
  const FavoritesPage();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const FavoritesScreen();
}

/// The same screen as [PokemonDetailPage], in the other tab: `pop` returns to
/// the favourites.
class FavoriteDetailPage extends GoRouteData with $FavoriteDetailPage {
  const FavoriteDetailPage({required this.id});

  final int id;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      PokemonDetailScreen(id: id);
}

class SettingsPage extends GoRouteData with $SettingsPage {
  const SettingsPage();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const SettingsScreen();
}
