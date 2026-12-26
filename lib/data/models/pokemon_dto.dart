import 'package:json_annotation/json_annotation.dart';
import 'package:mobile_app_starter/domain/models/pokemon.dart';

part 'pokemon_dto.g.dart';

// The responses of PokeAPI, field by field, for the fields the app uses. Only
// the repository reads them: `toDomain` is where a change in the API stops.

/// Response of `GET /pokemon`.
///
/// `next`/`previous` are deliberately not parsed: pagination follows `count`
/// and an explicit offset, so the cursor fields were dead weight.
@JsonSerializable()
class PokemonListDto {
  const PokemonListDto({required this.count, required this.results});

  factory PokemonListDto.fromJson(Map<String, dynamic> json) =>
      _$PokemonListDtoFromJson(json);

  final int count;
  final List<PokemonListItemDto> results;

  List<Pokemon> toDomain() => <Pokemon>[
    for (final PokemonListItemDto item in results) item.toDomain(),
  ];
}

@JsonSerializable()
class PokemonListItemDto {
  const PokemonListItemDto({required this.name, required this.id});

  factory PokemonListItemDto.fromJson(Map<String, dynamic> json) =>
      _$PokemonListItemDtoFromJson(json);

  final String name;

  /// The list has no `id` field, only the address of the detail that ends with
  /// it: `https://pokeapi.co/api/v2/pokemon/25/`.
  @JsonKey(name: 'url', fromJson: _lastSegment)
  final int id;

  static int _lastSegment(String url) => int.parse(
    Uri.parse(url).pathSegments.lastWhere((String s) => s.isNotEmpty),
  );

  Pokemon toDomain() => Pokemon(id: id, name: name);
}

/// Response of `GET /pokemon/{id}`.
@JsonSerializable()
class PokemonDto {
  const PokemonDto({
    required this.id,
    required this.name,
    this.sprites,
    this.types = const <TypeSlotDto>[],
    this.height,
    this.weight,
    this.baseExperience,
    this.stats = const <StatSlotDto>[],
    this.abilities = const <AbilitySlotDto>[],
  });

  factory PokemonDto.fromJson(Map<String, dynamic> json) =>
      _$PokemonDtoFromJson(json);

  final int id;
  final String name;
  final SpritesDto? sprites;
  final List<TypeSlotDto> types;
  final int? height;
  final int? weight;
  @JsonKey(name: 'base_experience')
  final int? baseExperience;
  final List<StatSlotDto> stats;
  final List<AbilitySlotDto> abilities;

  Pokemon toDomain() => Pokemon(
    id: id,
    name: name,
    imageUrl:
        sprites?.other?.officialArtwork?.frontDefault ?? sprites?.frontDefault,
    types: <String>[for (final TypeSlotDto slot in types) slot.type.name],
    height: height,
    weight: weight,
    baseExperience: baseExperience,
    stats: <PokemonStat>[
      for (final StatSlotDto slot in stats)
        PokemonStat(name: slot.stat.name, value: slot.baseStat),
    ],
    abilities: <PokemonAbility>[
      for (final AbilitySlotDto slot in abilities)
        PokemonAbility(name: slot.ability.name, isHidden: slot.isHidden),
    ],
  );
}

@JsonSerializable()
class SpritesDto {
  const SpritesDto({this.frontDefault, this.other});

  factory SpritesDto.fromJson(Map<String, dynamic> json) =>
      _$SpritesDtoFromJson(json);

  @JsonKey(name: 'front_default')
  final String? frontDefault;
  final OtherSpritesDto? other;
}

@JsonSerializable()
class OtherSpritesDto {
  const OtherSpritesDto({this.officialArtwork});

  factory OtherSpritesDto.fromJson(Map<String, dynamic> json) =>
      _$OtherSpritesDtoFromJson(json);

  @JsonKey(name: 'official-artwork')
  final SpritesDto? officialArtwork;
}

@JsonSerializable()
class TypeSlotDto {
  const TypeSlotDto({required this.type});

  factory TypeSlotDto.fromJson(Map<String, dynamic> json) =>
      _$TypeSlotDtoFromJson(json);

  final NamedDto type;
}

@JsonSerializable()
class StatSlotDto {
  const StatSlotDto({required this.baseStat, required this.stat});

  factory StatSlotDto.fromJson(Map<String, dynamic> json) =>
      _$StatSlotDtoFromJson(json);

  @JsonKey(name: 'base_stat')
  final int baseStat;
  final NamedDto stat;
}

@JsonSerializable()
class AbilitySlotDto {
  const AbilitySlotDto({required this.ability, required this.isHidden});

  factory AbilitySlotDto.fromJson(Map<String, dynamic> json) =>
      _$AbilitySlotDtoFromJson(json);

  final NamedDto ability;
  @JsonKey(name: 'is_hidden')
  final bool isHidden;
}

/// A type, a stat or an ability, as PokeAPI refers to it from elsewhere.
@JsonSerializable()
class NamedDto {
  const NamedDto({required this.name});

  factory NamedDto.fromJson(Map<String, dynamic> json) =>
      _$NamedDtoFromJson(json);

  final String name;
}
