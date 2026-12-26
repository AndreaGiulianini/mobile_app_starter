import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app_starter/data/models/pokemon_dto.dart';
import 'package:mobile_app_starter/data/services/pokemon_api.dart';
import 'package:mobile_app_starter/domain/app_exception.dart';

import '../../helpers/fake_http_client_adapter.dart';
import '../../helpers/fixtures.dart';

void main() {
  PokemonApi apiAnswering(
    Future<ResponseBody> Function(RequestOptions options) responder,
  ) => PokemonApi(
    Dio(BaseOptions(baseUrl: 'https://api.test/v2'))
      ..httpClientAdapter = FakeHttpClientAdapter(responder),
  );

  // Future.error, not an async throw: Dio needs a rejected Future.
  PokemonApi apiFailingWith(DioExceptionType type) => apiAnswering(
    (RequestOptions options) => Future<ResponseBody>.error(
      DioException(requestOptions: options, type: type),
    ),
  );

  group('getList', () {
    test('resolves against the base URL and reads names and ids', () async {
      late String requested;
      final PokemonApi api = apiAnswering((RequestOptions options) async {
        requested = options.uri.toString();
        return jsonBody(pokemonListJson(offset: 20, count: 2));
      });

      final PokemonListDto page = await api.getList(limit: 2, offset: 20);

      expect(requested, 'https://api.test/v2/pokemon?limit=2&offset=20');
      expect(page.count, 1302);
      expect(page.results.map((PokemonListItemDto p) => p.id), <int>[21, 22]);
      expect(page.results.first.name, 'pokemon-21');
    });

    test('parses the whole index, on another isolate', () async {
      final PokemonApi api = apiAnswering(
        (_) async => jsonBody(pokemonListJson(count: 300)),
      );

      final PokemonListDto index = await api.getList(limit: 100000);

      expect(index.results, hasLength(300));
    });
  });

  group('errors', () {
    for (final (DioExceptionType type, Matcher matcher)
        in <(DioExceptionType, Matcher)>[
          (DioExceptionType.connectionTimeout, isA<RequestTimeoutException>()),
          // Added in dio 5.11. It is a timeout and must not degrade into
          // UnknownException.
          (DioExceptionType.transformTimeout, isA<RequestTimeoutException>()),
          (DioExceptionType.connectionError, isA<NetworkException>()),
          (DioExceptionType.cancel, isA<RequestCancelledException>()),
        ]) {
      test('maps ${type.name}', () async {
        await expectLater(apiFailingWith(type).getById(1), throwsA(matcher));
      });
    }

    test('maps a 404, keeping the message of the server', () async {
      final PokemonApi api = apiAnswering(
        (_) async => jsonBody(<String, dynamic>{
          'message': 'no such pokemon',
        }, statusCode: 404),
      );

      await expectLater(
        api.getById(9999),
        throwsA(
          isA<NotFoundException>().having(
            (NotFoundException e) => e.message,
            'message',
            'no such pokemon',
          ),
        ),
      );
    });

    test('maps a 500, keeping the status code', () async {
      final PokemonApi api = apiAnswering(
        // Not a string: the mapping must not trip over it.
        (_) async => jsonBody(<String, dynamic>{
          'message': <String>['boom'],
        }, statusCode: 500),
      );

      await expectLater(
        api.getById(1),
        throwsA(
          isA<ServerException>().having(
            (ServerException e) => e.statusCode,
            'statusCode',
            500,
          ),
        ),
      );
    });

    // All of these arrive with a 200, so Dio has nothing to complain about.
    for (final (String name, ResponseBody Function() body)
        in <(String, ResponseBody Function())>[
          (
            'an HTML page',
            () => ResponseBody.fromString(
              '<html></html>',
              200,
              headers: <String, List<String>>{
                Headers.contentTypeHeader: <String>['text/html'],
              },
            ),
          ),
          (
            'truncated JSON',
            () => ResponseBody.fromString(
              '{"id": 1, "na',
              200,
              headers: <String, List<String>>{
                Headers.contentTypeHeader: <String>[Headers.jsonContentType],
              },
            ),
          ),
          ('an empty body', () => ResponseBody.fromString('', 200)),
          ('a list', () => jsonBody(<int>[1])),
          (
            'a missing field',
            () => jsonBody(pokemonDetailJson(1)..remove('name')),
          ),
        ]) {
      test('maps $name instead of the JSON onto ParsingException', () async {
        final PokemonApi api = apiAnswering((_) async => body());

        await expectLater(api.getById(1), throwsA(isA<ParsingException>()));
      });
    }
  });
}
