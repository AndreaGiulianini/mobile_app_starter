import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_app_starter/domain/models/pokemon.dart';
import 'package:mobile_app_starter/ui/core/widgets/pokemon_grid.dart';
import 'package:mobile_app_starter/ui/core/widgets/pokemon_type_chip.dart';

import '../../../helpers/fixtures.dart';
import '../../../helpers/pump_app.dart';

void main() {
  group('PokemonGrid', () {
    // Android goes up to 200%, iOS past 300% with the accessibility sizes.
    for (final double textScale in <double>[1, 1.5, 2, 3]) {
      testWidgets('cards hold their text at ${textScale}x', (
        WidgetTester tester,
      ) async {
        tester.view
          ..physicalSize = const Size(411, 914)
          ..devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = textScale;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        await tester.pumpApp(
          Scaffold(
            body: PokemonGrid(
              onPokemonTap: (_) {},
              pokemonList: <Pokemon>[
                buildPokemon(
                  id: 25,
                  name: 'pikachu',
                  types: <String>['electric', 'poison'],
                ),
              ],
            ),
          ),
        );
        await tester.pump();

        expect(tester.takeException(), isNull, reason: 'the card overflowed');
        expect(
          tester.getSize(find.byType(PokemonTypeChip).first).height,
          greaterThanOrEqualTo(tester.getSize(find.text('Electric')).height),
          reason: 'the type chip cuts its own label',
        );
      });
    }
  });
}
