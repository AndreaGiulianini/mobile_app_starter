import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_app_starter/data/repositories/pokemon_repository.dart';
import 'package:mobile_app_starter/domain/app_exception.dart';
import 'package:mobile_app_starter/domain/models/pokemon.dart';
import 'package:mobile_app_starter/l10n/app_localizations.dart';
import 'package:mobile_app_starter/routing/routes.dart';
import 'package:mobile_app_starter/ui/core/app_exception_l10n.dart';
import 'package:mobile_app_starter/ui/core/widgets/app_state_views.dart';
import 'package:mobile_app_starter/ui/core/widgets/pokemon_grid.dart';
import 'package:mobile_app_starter/ui/favorites/bloc/favorite_pokemon_cubit.dart';
import 'package:mobile_app_starter/ui/favorites/bloc/favorite_pokemon_state.dart';
import 'package:mobile_app_starter/ui/favorites/bloc/favorites_bloc.dart';
import 'package:mobile_app_starter/ui/favorites/bloc/favorites_state.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<FavoritePokemonCubit>(
      create: (BuildContext context) =>
          FavoritePokemonCubit(context.read<PokemonRepository>()),
      child: const _FavoritesView(),
    );
  }
}

class _FavoritesView extends StatefulWidget {
  const _FavoritesView();

  @override
  State<_FavoritesView> createState() => _FavoritesViewState();
}

class _FavoritesViewState extends State<_FavoritesView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _load();
      }
    });
  }

  void _load() => context.read<FavoritePokemonCubit>().load(
    context.read<FavoritesBloc>().state.ids,
  );

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.favoritesTitle)),
      // Hearts are also tapped on the other screens, while this one stays alive
      // in its tab.
      body: BlocListener<FavoritesBloc, FavoritesState>(
        listener: (BuildContext context, FavoritesState state) => _load(),
        child: BlocBuilder<FavoritePokemonCubit, FavoritePokemonState>(
          builder: (BuildContext context, FavoritePokemonState state) =>
              switch (state) {
                FavoritePokemonLoading() => const AppLoadingView(),
                FavoritePokemonFailure(:final AppException error) =>
                  AppErrorView.withRetry(
                    message: error.localizedMessage(l10n),
                    retryLabel: l10n.pokedexRetry,
                    onRetry: _load,
                  ),
                FavoritePokemonLoaded(:final List<Pokemon> pokemonList) =>
                  pokemonList.isEmpty
                      ? AppEmptyView(
                          icon: Icons.favorite_border,
                          message: l10n.favoritesEmpty,
                        )
                      : PokemonGrid(
                          pokemonList: pokemonList,
                          onPokemonTap: (Pokemon pokemon) =>
                              FavoriteDetailPage(id: pokemon.pokemonId)
                                  .go(context),
                        ),
              },
        ),
      ),
    );
  }
}
