import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_app_starter/domain/app_exception.dart';
import 'package:mobile_app_starter/domain/models/pokemon.dart';
import 'package:mobile_app_starter/domain/models/pokemon_page.dart';
import 'package:mobile_app_starter/ui/core/widgets/pokemon_card.dart';
import 'package:mobile_app_starter/ui/pokedex/bloc/pokemon_cubit.dart';
import 'package:mobile_app_starter/ui/pokedex/bloc/pokemon_state.dart';
import 'package:mobile_app_starter/ui/pokedex/bloc/search_event.dart';
import 'package:mobile_app_starter/ui/pokedex/bloc/search_state.dart';
import 'package:mobile_app_starter/ui/pokedex/widgets/pokedex_screen.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fixtures.dart';
import '../../../helpers/pump_app.dart';

void main() {
  group('PokedexScreen', () {
    testWidgets('renders one card per Pokémon on success', (
      WidgetTester tester,
    ) async {
      final MockPokemonCubit cubit = buildMockPokemonCubit(
        state: PokemonSuccess(
          <Pokemon>[
            buildPokemon(id: 1, name: 'bulbasaur'),
            buildPokemon(id: 2, name: 'ivysaur'),
          ],
          hasMore: false,
          nextOffset: 2,
        ),
      );

      await tester.pumpApp(const PokedexScreen(), pokemonCubit: cubit);
      await tester.pumpAndSettle();

      expect(find.byType(PokemonCard), findsNWidgets(2));
      // Capitalised by StringCasing.capitalized.
      expect(find.text('Bulbasaur'), findsOneWidget);
      // Fixtures have sprites: null, so the placeholder icon renders and no
      // image request is made.
      expect(find.byIcon(Icons.catching_pokemon), findsNWidgets(2));
    });

    testWidgets('shows the localized empty message', (
      WidgetTester tester,
    ) async {
      final MockPokemonCubit cubit = buildMockPokemonCubit(
        state: const PokemonSuccess(<Pokemon>[], hasMore: false, nextOffset: 0),
      );

      await tester.pumpApp(const PokedexScreen(), pokemonCubit: cubit);
      await tester.pumpAndSettle();

      expect(find.text('No Pokémon found'), findsOneWidget);
    });

    testWidgets('shows the error and wires Retry to the cubit', (
      WidgetTester tester,
    ) async {
      final MockPokemonCubit cubit = buildMockPokemonCubit(
        state: const PokemonError(NetworkException('offline')),
      );

      await tester.pumpApp(const PokedexScreen(), pokemonCubit: cubit);
      await tester.pumpAndSettle();

      expect(
        find.text("Can't reach the server. Check your connection."),
        findsOneWidget,
      );

      await tester.tap(find.widgetWithText(ElevatedButton, 'Retry'));
      await tester.pump();

      verify(() => cubit.retry()).called(1);
    });

    testWidgets('typing dispatches SearchQueryChanged on every keystroke', (
      WidgetTester tester,
    ) async {
      // One event per keystroke; debouncing is the bloc's job.
      final MockSearchBloc search = MockSearchBloc();
      whenListen(
        search,
        const Stream<SearchState>.empty(),
        initialState: const SearchIdle(),
      );

      // pump(), not pumpAndSettle(): the spinner never settles.
      await tester.pumpApp(const PokedexScreen(), searchBloc: search);
      await tester.pump();

      await tester.enterText(find.byType(TextField), 'pik');
      await tester.pump();

      verify(() => search.add(const SearchQueryChanged('pik'))).called(1);
    });

    testWidgets('search results replace the paginated grid', (
      WidgetTester tester,
    ) async {
      final MockSearchBloc search = MockSearchBloc();
      whenListen(
        search,
        const Stream<SearchState>.empty(),
        initialState: SearchSuccess(<Pokemon>[
          buildPokemon(id: 25, name: 'pikachu'),
        ], query: 'pika'),
      );

      await tester.pumpApp(const PokedexScreen(), searchBloc: search);
      await tester.pumpAndSettle();

      expect(find.text('1 result'), findsOneWidget);
      expect(find.byType(PokemonCard), findsOneWidget);
      expect(find.text('Pikachu'), findsOneWidget);
    });

    testWidgets('an empty search shows the query back to the user', (
      WidgetTester tester,
    ) async {
      final MockSearchBloc search = MockSearchBloc();
      whenListen(
        search,
        const Stream<SearchState>.empty(),
        initialState: const SearchEmpty('zzzz'),
      );

      await tester.pumpApp(const PokedexScreen(), searchBloc: search);
      await tester.pumpAndSettle();

      expect(find.textContaining('zzzz'), findsOneWidget);
    });

    testWidgets('scrolling near the bottom asks for the next page', (
      WidgetTester tester,
    ) async {
      final MockPokemonCubit cubit = buildMockPokemonCubit(
        state: PokemonSuccess(
          List<Pokemon>.generate(
            30,
            (int i) => buildPokemon(id: i + 1, name: 'p${i + 1}'),
          ),
          hasMore: true,
          nextOffset: 30,
        ),
      );

      await tester.pumpApp(const PokedexScreen(), pokemonCubit: cubit);
      await tester.pump();

      await tester.fling(find.byType(GridView), const Offset(0, -2000), 3000);
      await tester.pumpAndSettle();

      verify(() => cubit.loadMore()).called(greaterThanOrEqualTo(1));
    });

    testWidgets('search results never trigger pagination', (
      WidgetTester tester,
    ) async {
      // The documented contract of PokemonGrid.controller: search results are
      // a single page, so their grid gets no controller and no infinite
      // scroll.
      final MockSearchBloc search = MockSearchBloc();
      whenListen(
        search,
        const Stream<SearchState>.empty(),
        initialState: SearchSuccess(
          List<Pokemon>.generate(
            30,
            (int i) => buildPokemon(id: i + 1, name: 'p${i + 1}'),
          ),
          query: 'p',
        ),
      );
      final PokemonCubit cubit = buildMockPokemonCubit();

      await tester.pumpApp(
        const PokedexScreen(),
        pokemonCubit: cubit,
        searchBloc: search,
      );
      await tester.pump();

      await tester.fling(find.byType(GridView), const Offset(0, -2000), 3000);
      await tester.pumpAndSettle();

      verifyNever(() => cubit.loadMore());
    });

    testWidgets('a failed page keeps the list and offers a Retry', (
      WidgetTester tester,
    ) async {
      final MockPokemonCubit cubit = buildMockPokemonCubit(
        state: PokemonSuccess(
          <Pokemon>[buildPokemon(id: 1, name: 'bulbasaur')],
          hasMore: true,
          nextOffset: 20,
          loadMoreFailed: true,
        ),
      );

      await tester.pumpApp(const PokedexScreen(), pokemonCubit: cubit);
      await tester.pumpAndSettle();

      expect(find.byType(PokemonCard), findsOneWidget);

      await tester.tap(find.widgetWithText(TextButton, 'Retry'));
      verify(() => cubit.retry()).called(1);
    });

    group('on a screen taller than the first page', () {
      // 20 cards at 1024x1366 leave nothing to scroll, and scrolling was the
      // only thing that asked for the next page.
      const Size tablet = Size(1024, 1366);

      late MockPokemonRepository repository;
      late PokemonCubit cubit;

      setUp(() {
        repository = MockPokemonRepository();
        cubit = PokemonCubit(repository);
      });

      tearDown(() => cubit.close());

      Future<void> pumpTablet(WidgetTester tester) async {
        tester.view
          ..physicalSize = tablet
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpApp(const PokedexScreen(), pokemonCubit: cubit);
        await tester.pumpAndSettle();
      }

      PokemonPage page(int offset) => PokemonPage(
        items: List<Pokemon>.generate(
          20,
          (int i) => buildPokemon(id: offset + i + 1, name: 'p$offset-$i'),
        ),
        total: 1000,
      );

      testWidgets('loads pages until there is something to scroll', (
        WidgetTester tester,
      ) async {
        when(() => repository.getPage(offset: any(named: 'offset')))
            .thenAnswer((Invocation invocation) async {
              return page(invocation.namedArguments[#offset] as int? ?? 0);
            });

        await pumpTablet(tester);

        // Two pages fill the screen, and it stops there.
        expect((cubit.state as PokemonSuccess).pokemonList, hasLength(40));
      });

      testWidgets('waits for Retry when the next page fails', (
        WidgetTester tester,
      ) async {
        int calls = 0;
        when(() => repository.getPage(offset: any(named: 'offset')))
            .thenAnswer((_) async {
              if (calls++ > 0) {
                throw const NetworkException('offline');
              }
              return page(0);
            });

        await pumpTablet(tester);
        // The page that failed is not asked for again and again.
        expect(calls, 2);

        await tester.tap(find.widgetWithText(TextButton, 'Retry'));
        await tester.pumpAndSettle();
        expect(calls, 3);
      });
    });

    testWidgets('a search failure surfaces as a SnackBar, not a page', (
      WidgetTester tester,
    ) async {
      // The grid must stay on screen underneath.
      final MockSearchBloc search = MockSearchBloc();
      whenListen(
        search,
        Stream<SearchState>.fromIterable(const <SearchState>[
          SearchFailure(NetworkException('offline')),
        ]),
        initialState: const SearchIdle(),
      );

      await tester.pumpApp(const PokedexScreen(), searchBloc: search);
      await tester.pump();
      await tester.pump();

      expect(
        find.widgetWithText(
          SnackBar,
          "Can't reach the server. Check your connection.",
        ),
        findsOneWidget,
      );
    });
  });
}
