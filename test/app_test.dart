import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:mobile_app_starter/core/storage/app_storage.dart';
import 'package:mobile_app_starter/main.dart';
import 'package:mobile_app_starter/model/classes/pokemon.dart';
import 'package:mobile_app_starter/model/classes/pokemon_page.dart';
import 'package:mobile_app_starter/repository/pokemon_repository.dart';
import 'package:mocktail/mocktail.dart';

import 'helpers/fixtures.dart';
import 'helpers/pump_app.dart';

void main() {
  group('MyApp', () {
    late PokemonRepository repository;

    setUp(() {
      HydratedBloc.storage = InMemoryStorage();
      repository = MockPokemonRepository();
      when(() => repository.getPage(offset: any(named: 'offset'))).thenAnswer(
        (_) async => PokemonPage(
          items: <Pokemon>[buildPokemon(id: 1, name: 'bulbasaur')],
          total: 1,
        ),
      );
    });

    // The only test that goes through the real providers: every other one
    // brings its own.
    testWidgets('starts on the Pokédex with the repository it was given', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(MyApp(pokemonRepository: repository));
      await tester.pumpAndSettle();

      expect(find.text('Bulbasaur'), findsOneWidget);
    });

    testWidgets('a tapped heart fills in', (WidgetTester tester) async {
      await tester.pumpWidget(MyApp(pokemonRepository: repository));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Add to favourites'));
      await tester.pumpAndSettle();

      expect(find.byTooltip('Remove from favourites'), findsOneWidget);
    });
  });
}
