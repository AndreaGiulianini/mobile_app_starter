import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app_starter/domain/app_exception.dart';
import 'package:mobile_app_starter/domain/models/pokemon.dart';
import 'package:mobile_app_starter/ui/favorites/bloc/favorite_pokemon_cubit.dart';
import 'package:mobile_app_starter/ui/favorites/bloc/favorite_pokemon_state.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fixtures.dart';
import '../../../helpers/pump_app.dart';

void main() {
  group('FavoritePokemonCubit', () {
    late MockPokemonRepository repository;
    final Pokemon bulbasaur = buildPokemon(id: 1, name: 'bulbasaur');
    final Pokemon pikachu = buildPokemon(id: 25, name: 'pikachu');

    setUp(() => repository = MockPokemonRepository());

    When<Future<List<Pokemon>>> whenFetching(Set<int> ids) => when(
      () => repository.getByIds(ids, cancelToken: any(named: 'cancelToken')),
    );

    blocTest<FavoritePokemonCubit, FavoritePokemonState>(
      'shows no spinner when every favourite is in memory',
      setUp: () {
        when(() => repository.cachedById(25)).thenReturn(pikachu);
        whenFetching(<int>{25}).thenAnswer((_) async => <Pokemon>[pikachu]);
      },
      build: () => FavoritePokemonCubit(repository),
      seed: () => FavoritePokemonLoaded(<Pokemon>[bulbasaur, pikachu]),
      act: (FavoritePokemonCubit cubit) => cubit.load(<int>{25}),
      expect: () => <FavoritePokemonState>[
        FavoritePokemonLoaded(<Pokemon>[pikachu]),
      ],
    );

    blocTest<FavoritePokemonCubit, FavoritePokemonState>(
      'a failure can be retried',
      setUp: () {
        int calls = 0;
        whenFetching(<int>{1}).thenAnswer((_) async {
          if (calls++ == 0) {
            throw const NetworkException('offline');
          }
          return <Pokemon>[bulbasaur];
        });
      },
      build: () => FavoritePokemonCubit(repository),
      act: (FavoritePokemonCubit cubit) async {
        await cubit.load(<int>{1});
        await cubit.load(<int>{1});
      },
      expect: () => <FavoritePokemonState>[
        const FavoritePokemonLoading(),
        const FavoritePokemonFailure(NetworkException('offline')),
        const FavoritePokemonLoading(),
        FavoritePokemonLoaded(<Pokemon>[bulbasaur]),
      ],
    );

    test('a slow list does not overwrite a newer one', () async {
      final Completer<List<Pokemon>> slow = Completer<List<Pokemon>>();
      whenFetching(<int>{1, 25}).thenAnswer((_) => slow.future);
      whenFetching(<int>{25}).thenAnswer((_) async => <Pokemon>[pikachu]);
      final FavoritePokemonCubit cubit = FavoritePokemonCubit(repository);
      addTearDown(cubit.close);

      final Future<void> superseded = cubit.load(<int>{1, 25});
      await cubit.load(<int>{25});
      slow.complete(<Pokemon>[bulbasaur, pikachu]);
      await superseded;

      expect(cubit.state, FavoritePokemonLoaded(<Pokemon>[pikachu]));
    });
  });
}
