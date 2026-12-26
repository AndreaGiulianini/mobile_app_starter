import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_app_starter/domain/app_exception.dart';
import 'package:mobile_app_starter/domain/models/pokemon.dart';
import 'package:mobile_app_starter/l10n/app_localizations.dart';
import 'package:mobile_app_starter/routing/routes.dart';
import 'package:mobile_app_starter/ui/core/app_exception_l10n.dart';
import 'package:mobile_app_starter/ui/core/widgets/app_state_views.dart';
import 'package:mobile_app_starter/ui/core/widgets/pokemon_grid.dart';
import 'package:mobile_app_starter/ui/pokedex/bloc/pokemon_cubit.dart';
import 'package:mobile_app_starter/ui/pokedex/bloc/pokemon_state.dart';
import 'package:mobile_app_starter/ui/pokedex/bloc/search_bloc.dart';
import 'package:mobile_app_starter/ui/pokedex/bloc/search_state.dart';
import 'package:mobile_app_starter/ui/pokedex/widgets/search_field.dart';

class PokedexScreen extends StatefulWidget {
  const PokedexScreen({super.key});

  @override
  State<PokedexScreen> createState() => _PokedexScreenState();
}

class _PokedexScreenState extends State<PokedexScreen> {
  final ScrollController _scrollController = ScrollController();

  static const double _scrollThreshold = 0.9;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);

    // The view owns the initial load, not the cubit's constructor: a fetch
    // started there is unawaitable and unstubbable. Post-frame because
    // `context.read` is not available during initState.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<PokemonCubit>().loadPokemon();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) {
      context.read<PokemonCubit>().loadMore();
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) {
      return false;
    }
    final double maxScroll = _scrollController.position.maxScrollExtent;
    final double currentScroll = _scrollController.offset;
    // maxScrollExtent is 0 before the first layout, which would otherwise
    // read as "already at the bottom" while the list is at rest.
    return maxScroll > 0 && currentScroll >= (maxScroll * _scrollThreshold);
  }

  /// A page shorter than the screen, as on a tablet, never scrolls, so
  /// [_onScroll] never fires: ask for the next one until there is something to
  /// scroll. Metrics also change on rotation and resize.
  bool _onMetricsChanged(ScrollMetricsNotification notification) {
    if (notification.metrics.maxScrollExtent == 0) {
      context.read<PokemonCubit>().loadMore();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    // Styling comes from `appBarTheme`: overriding colors here forced the
    // light-mode primary onto the dark theme's surface app bar.
    appBar: AppBar(title: const SearchField()),
    // BlocListener, not BlocBuilder: a failed search is a notification, not a
    // screen.
    body: BlocListener<SearchBloc, SearchState>(
      listenWhen: (SearchState previous, SearchState current) =>
          current is SearchFailure,
      listener: (BuildContext context, SearchState state) {
        if (state is SearchFailure) {
          _showSnackBar(
            context,
            state.error.localizedMessage(AppLocalizations.of(context)),
          );
        }
      },
      child: BlocBuilder<SearchBloc, SearchState>(
        // Swapping between two states that render the same body must not
        // rebuild the whole grid.
        buildWhen: (SearchState previous, SearchState current) =>
            !(_showsPaginatedBody(previous) && _showsPaginatedBody(current)),
        builder: (BuildContext context, SearchState searchState) {
          final AppLocalizations l10n = AppLocalizations.of(context);
          return switch (searchState) {
            // Keep in step with _showsPaginatedBody.
            SearchIdle() ||
            SearchFailure() => NotificationListener<ScrollMetricsNotification>(
              onNotification: _onMetricsChanged,
              child: _PokedexBody(scrollController: _scrollController),
            ),
            SearchLoading() => const AppLoadingView(),
            SearchEmpty(:final String query) => AppEmptyView(
              message: l10n.searchNoResults(query),
            ),
            SearchSuccess(:final List<Pokemon> results) => PokemonGrid(
              pokemonList: results,
              onPokemonTap: (Pokemon pokemon) => _openDetail(context, pokemon),
              header: l10n.searchResultCount(results.length),
            ),
          };
        },
      ),
    ),
  );
}

void _openDetail(BuildContext context, Pokemon pokemon) =>
    PokemonDetailPage(id: pokemon.pokemonId).go(context);

/// Replaces whatever is already showing, so two failures in a row do not
/// queue up behind each other.
void _showSnackBar(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// Whether [state] renders the paginated list rather than search results: a
/// failed search stays on the list and reports itself with a SnackBar.
bool _showsPaginatedBody(SearchState state) =>
    state is SearchIdle || state is SearchFailure;

/// The paginated list, shown whenever no search is active.
class _PokedexBody extends StatelessWidget {
  const _PokedexBody({required this.scrollController});

  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return BlocBuilder<PokemonCubit, PokemonState>(
      builder: (BuildContext context, PokemonState state) {
        return switch (state) {
          PokemonInitial() ||
          PokemonLoading() => AppLoadingView(message: l10n.pokedexLoading),
          PokemonError(:final AppException error) => AppErrorView.withRetry(
            message: error.localizedMessage(l10n),
            retryLabel: l10n.pokedexRetry,
            onRetry: () => context.read<PokemonCubit>().retry(),
          ),
          PokemonSuccess(
            :final List<Pokemon> pokemonList,
            :final bool loadMoreFailed,
          ) =>
            pokemonList.isEmpty
                ? AppEmptyView(message: l10n.pokedexEmpty)
                : PokemonGrid(
                    pokemonList: pokemonList,
                    onPokemonTap: (Pokemon pokemon) =>
                        _openDetail(context, pokemon),
                    controller: scrollController,
                    footer: loadMoreFailed
                        ? AppLoadMoreError(
                            message: l10n.pokedexLoadMoreFailed,
                            retryLabel: l10n.pokedexRetry,
                            onRetry: () => context.read<PokemonCubit>().retry(),
                          )
                        : null,
                  ),
          PokemonLoadingMore(:final List<Pokemon> currentList) => PokemonGrid(
            pokemonList: currentList,
            onPokemonTap: (Pokemon pokemon) => _openDetail(context, pokemon),
            controller: scrollController,
            footer: AppLoadingMoreIndicator(message: l10n.pokedexLoadingMore),
          ),
        };
      },
    );
  }
}
