import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app_starter/data/models/pokemon_dto.dart';
import 'package:mobile_app_starter/domain/models/pokemon.dart';

import '../../helpers/fixtures.dart';

void main() {
  Pokemon parse(Map<String, dynamic> json) =>
      PokemonDto.fromJson(json).toDomain();

  test('a detail response becomes a Pokemon', () {
    expect(
      parse(pokemonDetailJson(1)),
      const Pokemon(
        id: 1,
        name: 'pokemon-1',
        imageUrl: 'https://img.test/official/1.png',
        types: <String>['grass'],
        height: 7,
        weight: 69,
        baseExperience: 64,
        stats: <PokemonStat>[PokemonStat(name: 'special-attack', value: 65)],
        abilities: <PokemonAbility>[
          PokemonAbility(name: 'chlorophyll', isHidden: true),
        ],
      ),
    );
  });

  test('without the artwork the image is the sprite', () {
    final Map<String, dynamic> json = pokemonDetailJson(1);
    (json['sprites'] as Map<String, dynamic>).remove('other');

    expect(parse(json).imageUrl, 'https://img.test/1.png');
  });

  test('what the API leaves empty stays empty', () {
    // Recent Pokémon have no base experience, and some have no image yet.
    final Pokemon pokemon = parse(<String, dynamic>{
      'id': 1,
      'name': 'new',
      'base_experience': null,
      'sprites': <String, dynamic>{'front_default': null},
    });

    expect(pokemon, const Pokemon(id: 1, name: 'new'));
  });
}
