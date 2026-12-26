import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_app_starter/data/repositories/pokemon_repository.dart';
import 'package:mobile_app_starter/data/services/app_storage.dart';
import 'package:mobile_app_starter/domain/models/pokemon.dart';
import 'package:mobile_app_starter/domain/models/pokemon_page.dart';
import 'package:mobile_app_starter/main.dart';
import 'package:mobile_app_starter/ui/pokemon_detail/widgets/pokemon_detail_screen.dart';
import 'package:mocktail/mocktail.dart';

import 'helpers/fixtures.dart';
import 'helpers/pump_app.dart';

void main() {
  Future<void> tapTab(WidgetTester tester, String label) async {
    await tester.tap(find.widgetWithText(NavigationDestination, label));
    await tester.pumpAndSettle();
  }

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

    testWidgets('a tapped heart adds the Pokémon to its own tab', (
      WidgetTester tester,
    ) async {
      final Pokemon bulbasaur = buildPokemon(id: 1, name: 'bulbasaur');
      when(() => repository.cachedById(1)).thenReturn(bulbasaur);
      when(
        () =>
            repository.getByIds(any(), cancelToken: any(named: 'cancelToken')),
      ).thenAnswer((Invocation invocation) async {
        final Set<int> ids = invocation.positionalArguments.first as Set<int>;
        return <Pokemon>[if (ids.contains(1)) bulbasaur];
      });

      await tester.pumpWidget(MyApp(pokemonRepository: repository));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Add to favourites'));
      await tapTab(tester, 'Favourites');
      expect(find.widgetWithText(AppBar, 'Favourites'), findsOneWidget);

      // The detail opens in this tab, not in the Pokédex one.
      await tester.tap(find.text('Bulbasaur'));
      await tester.pumpAndSettle();
      expect(find.byType(PokemonDetailScreen), findsOneWidget);
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        1,
      );

      await tester.tap(find.byTooltip('Remove from favourites'));
      await tapTab(tester, 'Favourites');
      expect(find.textContaining('No favourites yet'), findsOneWidget);
    });

    testWidgets('a tab keeps its open screen until it is tapped again', (
      WidgetTester tester,
    ) async {
      when(() => repository.cachedById(1))
          .thenReturn(buildPokemon(id: 1, name: 'bulbasaur'));
      final Finder detail = find.byType(PokemonDetailScreen);

      await tester.pumpWidget(MyApp(pokemonRepository: repository));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bulbasaur'));
      await tester.pumpAndSettle();
      expect(detail, findsOneWidget);

      await tapTab(tester, 'Settings');
      expect(detail, findsNothing);
      await tapTab(tester, 'Pokédex');
      expect(detail, findsOneWidget);
      await tapTab(tester, 'Pokédex');
      expect(detail, findsNothing);
    });

    testWidgets('the settings change theme and language at once', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(MyApp(pokemonRepository: repository));
      await tester.pumpAndSettle();

      await tapTab(tester, 'Settings');
      await tester.tap(find.text('Dark'));
      await tester.tap(find.text('Italiano'));
      await tester.pumpAndSettle();

      expect(
        Theme.of(tester.element(find.byType(NavigationBar))).brightness,
        Brightness.dark,
      );
      expect(find.widgetWithText(AppBar, 'Impostazioni'), findsOneWidget);
    });
  });
}
