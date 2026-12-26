import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_app_starter/data/repositories/pokemon_repository.dart';
import 'package:mobile_app_starter/domain/app_exception.dart';
import 'package:mobile_app_starter/domain/models/pokemon.dart';
import 'package:mobile_app_starter/ui/favorites/bloc/favorite_pokemon_state.dart';
import 'package:mobile_app_starter/utils/safe_emit.dart';

/// Turns the favourite ids into the Pokémon to show.
///
/// `FavoritesBloc` only knows ids. The view passes them on, now and at every
/// change, so the two blocs do not know about each other.
class FavoritePokemonCubit extends Cubit<FavoritePokemonState>
    with SafeEmit<FavoritePokemonState> {
  FavoritePokemonCubit(this._repository)
    : super(const FavoritePokemonLoading());

  final PokemonRepository _repository;

  /// Cancelled when the ids change again and on close.
  CancelToken? _requestToken;

  Future<void> load(Set<int> ids) async {
    _requestToken?.cancel();
    final CancelToken token = CancelToken();
    _requestToken = token;

    // Usually everything is in memory: hearts are tapped on Pokémon already on
    // screen. No spinner then, or removing one would make the list blink.
    if (ids.any((int id) => _repository.cachedById(id) == null)) {
      emit(const FavoritePokemonLoading());
    }

    try {
      final List<Pokemon> pokemonList = await _repository.getByIds(
        ids,
        cancelToken: token,
      );
      // The token only stops requests, and a cached list makes none.
      if (!token.isCancelled) {
        safeEmit(
          FavoritePokemonLoaded(List<Pokemon>.unmodifiable(pokemonList)),
        );
      }
    } on RequestCancelledException {
      // A newer set of ids, or the screen is gone.
    } catch (e, stackTrace) {
      addError(e, stackTrace);
      safeEmit(FavoritePokemonFailure(AppException.from(e, stackTrace)));
    }
  }

  @override
  Future<void> close() {
    _requestToken?.cancel();
    return super.close();
  }
}
