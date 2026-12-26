// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pokemon_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PokemonListDto _$PokemonListDtoFromJson(Map<String, dynamic> json) =>
    PokemonListDto(
      count: (json['count'] as num).toInt(),
      results: (json['results'] as List<dynamic>)
          .map((e) => PokemonListItemDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

PokemonListItemDto _$PokemonListItemDtoFromJson(Map<String, dynamic> json) =>
    PokemonListItemDto(
      name: json['name'] as String,
      id: PokemonListItemDto._lastSegment(json['url'] as String),
    );

PokemonDto _$PokemonDtoFromJson(Map<String, dynamic> json) => PokemonDto(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  sprites: json['sprites'] == null
      ? null
      : SpritesDto.fromJson(json['sprites'] as Map<String, dynamic>),
  types:
      (json['types'] as List<dynamic>?)
          ?.map((e) => TypeSlotDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <TypeSlotDto>[],
  height: (json['height'] as num?)?.toInt(),
  weight: (json['weight'] as num?)?.toInt(),
  baseExperience: (json['base_experience'] as num?)?.toInt(),
  stats:
      (json['stats'] as List<dynamic>?)
          ?.map((e) => StatSlotDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <StatSlotDto>[],
  abilities:
      (json['abilities'] as List<dynamic>?)
          ?.map((e) => AbilitySlotDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <AbilitySlotDto>[],
);

SpritesDto _$SpritesDtoFromJson(Map<String, dynamic> json) => SpritesDto(
  frontDefault: json['front_default'] as String?,
  other: json['other'] == null
      ? null
      : OtherSpritesDto.fromJson(json['other'] as Map<String, dynamic>),
);

OtherSpritesDto _$OtherSpritesDtoFromJson(Map<String, dynamic> json) =>
    OtherSpritesDto(
      officialArtwork: json['official-artwork'] == null
          ? null
          : SpritesDto.fromJson(
              json['official-artwork'] as Map<String, dynamic>,
            ),
    );

TypeSlotDto _$TypeSlotDtoFromJson(Map<String, dynamic> json) =>
    TypeSlotDto(type: NamedDto.fromJson(json['type'] as Map<String, dynamic>));

StatSlotDto _$StatSlotDtoFromJson(Map<String, dynamic> json) => StatSlotDto(
  baseStat: (json['base_stat'] as num).toInt(),
  stat: NamedDto.fromJson(json['stat'] as Map<String, dynamic>),
);

AbilitySlotDto _$AbilitySlotDtoFromJson(Map<String, dynamic> json) =>
    AbilitySlotDto(
      ability: NamedDto.fromJson(json['ability'] as Map<String, dynamic>),
      isHidden: json['is_hidden'] as bool,
    );

NamedDto _$NamedDtoFromJson(Map<String, dynamic> json) =>
    NamedDto(name: json['name'] as String);
