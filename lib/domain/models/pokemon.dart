import 'package:equatable/equatable.dart';

/// A Pokémon as the app sees it, whatever the API looks like.
///
/// Only [id] and [name] are always there: when its detail cannot be fetched, an
/// entry of the list has nothing else.
///
/// Equatable, like the classes below, because these objects sit inside state
/// `props`: without value equality two identical states never compare equal, and
/// every emit rebuilds the whole grid.
final class Pokemon extends Equatable {
  const Pokemon({
    required this.id,
    required this.name,
    this.imageUrl,
    this.types = const <String>[],
    this.height,
    this.weight,
    this.baseExperience,
    this.stats = const <PokemonStat>[],
    this.abilities = const <PokemonAbility>[],
  });

  final int id;
  final String name;
  final String? imageUrl;

  /// English keys such as `grass`, translated by the widgets.
  final List<String> types;

  /// In decimetres.
  final int? height;

  /// In hectograms.
  final int? weight;
  final int? baseExperience;
  final List<PokemonStat> stats;
  final List<PokemonAbility> abilities;

  @override
  List<Object?> get props => <Object?>[
    id,
    name,
    imageUrl,
    types,
    height,
    weight,
    baseExperience,
    stats,
    abilities,
  ];
}

final class PokemonStat extends Equatable {
  const PokemonStat({required this.name, required this.value});

  /// An English key such as `special-attack`, translated by the widgets.
  final String name;
  final int value;

  @override
  List<Object?> get props => <Object?>[name, value];
}

final class PokemonAbility extends Equatable {
  const PokemonAbility({required this.name, required this.isHidden});

  final String name;
  final bool isHidden;

  @override
  List<Object?> get props => <Object?>[name, isHidden];
}
