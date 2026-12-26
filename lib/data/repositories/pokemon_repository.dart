import 'dart:math' as math;

import 'package:dio/dio.dart';
import 'package:mobile_app_starter/config/app_config.dart';
import 'package:mobile_app_starter/data/services/client.dart';
// The endpoints live in an extension on ClientAPI, so the import has to be
// explicit even though `_client` is typed by client.dart.
import 'package:mobile_app_starter/data/services/pokemon_api.dart';
import 'package:mobile_app_starter/domain/app_exception.dart';
import 'package:mobile_app_starter/domain/models/pokemon.dart';
import 'package:mobile_app_starter/domain/models/pokemon_page.dart';

// The one re-export in the app, and it earns its place: it enforces a layer
// boundary, letting blocs pass a CancelToken without importing dio at all.
export 'package:dio/dio.dart' show CancelToken;

/// Sits between the blocs and [ClientAPI]. See ARCHITECTURE.md, "Layers".
class PokemonRepository {
  PokemonRepository(this._client);

  final ClientAPI _client;

  /// How many detail requests may be in flight at once: 20 simultaneous
  /// sockets against a public, rate-limited API is asking to be throttled.
  static const int _detailConcurrency = 6;

  /// Fetched at most once per app run: ~1350 entries, ~90 KB. The future is
  /// cached rather than the value, so concurrent searches share one request
  /// instead of each firing its own.
  Future<List<Pokemon>>? _nameIndexFuture;

  /// PokeAPI data is immutable, so cached details never go stale.
  final Map<int, Pokemon> _detailCache = <int, Pokemon>{};

  /// One page, each entry already populated with its detail payload.
  Future<PokemonPage> getPage({
    int limit = AppConfig.pageSize,
    int offset = 0,
    CancelToken? cancelToken,
  }) async {
    final PokemonPage page = await _client.getListPokemon(
      limit: limit,
      offset: offset,
      cancelToken: cancelToken,
    );
    return PokemonPage(
      items: await _withDetails(page.items, cancelToken: cancelToken),
      total: page.total,
    );
  }

  /// The detail already in memory, if any. Synchronous, so a screen can use it
  /// on its first frame.
  Pokemon? cachedById(int id) => _detailCache[id];

  Future<Pokemon> getById(int id, {CancelToken? cancelToken}) async {
    final Pokemon? cached = cachedById(id);
    if (cached != null) {
      return cached;
    }
    final Pokemon detail = await _client.getPokemonById(
      id,
      cancelToken: cancelToken,
    );
    _detailCache[id] = detail;
    return detail;
  }

  /// The Pokémon with these [ids], lowest number first.
  ///
  /// Unlike [getPage] there is no name to fall back on, so a detail that cannot
  /// be fetched fails the whole list.
  Future<List<Pokemon>> getByIds(
    Iterable<int> ids, {
    CancelToken? cancelToken,
  }) => _mapBounded(
    ids.toList()..sort(),
    (int id) => getById(id, cancelToken: cancelToken),
  );

  /// Pokémon whose name contains [query], case-insensitively.
  ///
  /// PokeAPI has no search endpoint, so this filters a cached index in memory
  /// and hydrates only the first [limit] matches.
  Future<List<Pokemon>> searchByName(
    String query, {
    int limit = AppConfig.pageSize,
    CancelToken? cancelToken,
  }) async {
    final String needle = query.trim().toLowerCase();
    if (needle.isEmpty) {
      return <Pokemon>[];
    }

    final List<Pokemon> index = await _loadNameIndex();
    if (cancelToken?.isCancelled ?? false) {
      throw const RequestCancelledException();
    }
    final List<Pokemon> matches = index
        .where((Pokemon p) => p.name.toLowerCase().contains(needle))
        .take(limit)
        .toList();

    return await _withDetails(matches, cancelToken: cancelToken);
  }

  /// Takes no [CancelToken]: the download is shared, so a superseded search
  /// must not cancel it for the next one, already waiting for the same future.
  Future<List<Pokemon>> _loadNameIndex() =>
      _nameIndexFuture ??= _fetchNameIndex();

  Future<List<Pokemon>> _fetchNameIndex() async {
    try {
      final PokemonPage page = await _client.getListPokemon(
        limit: AppConfig.nameIndexLimit,
      );
      return page.items;
    } catch (_) {
      // A transient failure must not be cached as "the index" forever.
      _nameIndexFuture = null;
      rethrow;
    }
  }

  /// Hydrates [basicList] with detail payloads. Repeats cost nothing because
  /// [getById] serves them from [_detailCache].
  Future<List<Pokemon>> _withDetails(
    List<Pokemon> basicList, {
    CancelToken? cancelToken,
  }) => _mapBounded(
    basicList,
    (Pokemon pokemon) => _hydrate(pokemon, cancelToken: cancelToken),
  );

  /// Runs [fetch] on every item, [_detailConcurrency] at a time and in order.
  Future<List<Pokemon>> _mapBounded<T>(
    List<T> items,
    Future<Pokemon> Function(T item) fetch,
  ) async {
    final List<Pokemon> fetched = <Pokemon>[];
    for (final List<T> chunk in _chunks(items, _detailConcurrency)) {
      fetched.addAll(await Future.wait(chunk.map(fetch)));
    }
    return fetched;
  }

  /// A detail the server fails to give keeps the name-only entry: one broken
  /// Pokémon must not take the page down. A lost connection does fail it, or
  /// the grid would fill with empty cards and nothing to retry; the details
  /// already received are cached, so the retry only asks for the missing ones.
  /// Cancellation is flow control, not failure, so it propagates too.
  Future<Pokemon> _hydrate(Pokemon pokemon, {CancelToken? cancelToken}) async {
    final int id = pokemon.pokemonId;
    if (id == kUnknownPokemonId) {
      return pokemon;
    }
    try {
      return await getById(id, cancelToken: cancelToken);
    } on RequestCancelledException {
      rethrow;
    } on NetworkException {
      rethrow;
    } on RequestTimeoutException {
      rethrow;
    } on AppException {
      return pokemon;
    }
  }
}

/// Successive slices of [items], at most [size] each.
Iterable<List<T>> _chunks<T>(List<T> items, int size) sync* {
  for (int start = 0; start < items.length; start += size) {
    yield items.sublist(start, math.min(start + size, items.length));
  }
}
