import 'package:equatable/equatable.dart';
import 'package:mobile_app_starter/core/errors/app_exception.dart';
import 'package:mobile_app_starter/model/classes/pokemon.dart';

/// State of the favourites screen. An empty [FavoritePokemonLoaded] is a user
/// with no favourites.
sealed class FavoritePokemonState extends Equatable {
  const FavoritePokemonState();

  @override
  List<Object?> get props => <Object?>[];
}

final class FavoritePokemonLoading extends FavoritePokemonState {
  const FavoritePokemonLoading();
}

final class FavoritePokemonLoaded extends FavoritePokemonState {
  const FavoritePokemonLoaded(this.pokemonList);

  final List<Pokemon> pokemonList;

  @override
  List<Object?> get props => <Object?>[pokemonList];
}

final class FavoritePokemonFailure extends FavoritePokemonState {
  const FavoritePokemonFailure(this.error);

  final AppException error;

  @override
  List<Object?> get props => <Object?>[error];
}
