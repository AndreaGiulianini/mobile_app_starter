import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:mobile_app_starter/model/classes/pokemon.dart';
import 'package:mobile_app_starter/screens/pokedex_screen/widgets/pokemon_card.dart';
import 'package:mobile_app_starter/widgets/app_state_views.dart';

/// Grid of [PokemonCard]s, shared by the paginated list, the search results and
/// the favourites.
///
/// Only the paginated list passes a [controller], to drive infinite scroll: the
/// other two are a single page and must never trigger `loadMore`.
class PokemonGrid extends StatelessWidget {
  const PokemonGrid({
    required this.pokemonList,
    required this.onPokemonTap,
    this.controller,
    this.header,
    this.footer,
    super.key,
  });

  /// Scales with width instead of a fixed column count: phones still get two
  /// columns, a tablet gets as many ~200dp columns as fit rather than two
  /// enormous cards.
  ///
  /// The height follows the text size: half of a card is text, and a fixed
  /// ratio cut it at 200%.
  static SliverGridDelegate _gridDelegate(BuildContext context) {
    // Measured on the card's smallest text, which Android scales the most.
    final double textScale = math.max(
      1,
      MediaQuery.textScalerOf(context).scale(10) / 10,
    );
    return SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: 200,
      childAspectRatio: 0.75 * 2 / (1 + textScale),
      crossAxisSpacing: 8,
      mainAxisSpacing: 8,
    );
  }

  final List<Pokemon> pokemonList;

  /// Each tab has a detail route of its own, so the screen decides where to go.
  final ValueChanged<Pokemon> onPokemonTap;

  final ScrollController? controller;

  /// Caption above the grid, e.g. a search result count.
  final String? header;

  /// Strip below the grid: [AppLoadingMoreIndicator] or [AppLoadMoreError].
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final String? headerText = header;

    return Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        children: <Widget>[
          if (headerText != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  headerText,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
            ),
          Expanded(
            child: GridView.builder(
              controller: controller,
              gridDelegate: _gridDelegate(context),
              itemCount: pokemonList.length,
              itemBuilder: (BuildContext context, int index) {
                final Pokemon pokemon = pokemonList[index];
                return PokemonCard(
                  key: ValueKey<int>(pokemon.pokemonId),
                  pokemon: pokemon,
                  onTap: () => onPokemonTap(pokemon),
                );
              },
            ),
          ),
          // Null-aware element: contributes nothing when `footer` is null.
          ?footer,
        ],
      ),
    );
  }
}
