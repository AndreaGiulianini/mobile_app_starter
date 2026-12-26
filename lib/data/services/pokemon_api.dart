import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:mobile_app_starter/data/models/pokemon_dto.dart';
import 'package:mobile_app_starter/data/services/app_exception_mapper.dart';

/// Above this many items, JSON-to-object construction moves off the UI
/// isolate: the full name index (~1350 entries) is requested on the user's
/// first search keystroke, the worst possible moment to jank.
const int _isolateParseThreshold = 200;

/// The PokeAPI endpoints the app uses: one method each, returning the response
/// as the API sends it. Making models of it is up to the repository.
class PokemonApi {
  PokemonApi(this._dio);

  final Dio _dio;

  /// One page of the index, names and ids only.
  Future<PokemonListDto> getList({
    required int limit,
    int offset = 0,
    CancelToken? cancelToken,
  }) => withAppExceptions(() async {
    final Response<Map<String, dynamic>> response = await _dio.get(
      '/pokemon',
      queryParameters: <String, dynamic>{'limit': limit, 'offset': offset},
      cancelToken: cancelToken,
    );
    final Map<String, dynamic> json = response.data!;
    return limit > _isolateParseThreshold
        ? await compute(PokemonListDto.fromJson, json)
        : PokemonListDto.fromJson(json);
  });

  /// Takes an id, not the absolute URL the list endpoint returns, so the base
  /// URL keeps coming from the Dio configuration.
  Future<PokemonDto> getById(int id, {CancelToken? cancelToken}) =>
      withAppExceptions(() async {
        final Response<Map<String, dynamic>> response = await _dio.get(
          '/pokemon/$id',
          cancelToken: cancelToken,
        );
        return PokemonDto.fromJson(response.data!);
      });
}
