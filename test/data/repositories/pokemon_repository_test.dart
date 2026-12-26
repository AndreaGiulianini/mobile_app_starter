import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app_starter/data/models/pokemon_dto.dart';
import 'package:mobile_app_starter/data/repositories/pokemon_repository.dart';
import 'package:mobile_app_starter/data/services/pokemon_api.dart';
import 'package:mobile_app_starter/domain/app_exception.dart';
import 'package:mobile_app_starter/domain/models/pokemon.dart';
import 'package:mobile_app_starter/domain/models/pokemon_page.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fake_http_client_adapter.dart';
import '../../helpers/fixtures.dart';

class MockPokemonApi extends Mock implements PokemonApi;

void main() {
  late MockPokemonApi api;
  late PokemonRepository repository;

  setUp(() {
    api = MockPokemonApi();
    repository = PokemonRepository(api);
  });

  Future<PokemonListDto> listRequest() => api.getList(
    limit: any(named: 'limit'),
    offset: any(named: 'offset'),
  );

  Future<PokemonDto> detailRequest() =>
      api.getById(any(), cancelToken: any(named: 'cancelToken'));

  /// The list has [names], numbered from 1, and every detail is named
  /// `detail-<id>`, so a test can tell the two apart.
  void stubApi({
    required List<String> names,
    Set<int> failingDetailIds = const <int>{},
    AppException detailFailure = const ServerException('boom', statusCode: 500),
  }) {
    when(
      () => api.getList(
        limit: any(named: 'limit'),
        offset: any(named: 'offset'),
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer(
      (_) async => PokemonListDto(
        count: names.length,
        results: <PokemonListItemDto>[
          for (final (int i, String name) in names.indexed)
            PokemonListItemDto(id: i + 1, name: name),
        ],
      ),
    );
    when(detailRequest).thenAnswer((Invocation invocation) async {
      final int id = invocation.positionalArguments.first as int;
      if (failingDetailIds.contains(id)) {
        throw detailFailure;
      }
      return PokemonDto(id: id, name: 'detail-$id');
    });
  }

  group('getPage', () {
    test('hydrates every entry with its detail payload', () async {
      stubApi(names: <String>['a', 'b', 'c']);

      final PokemonPage page = await repository.getPage();

      expect(page.items.length, 3);
      expect(page.total, 3, reason: "the API's count must survive the layer");
      // Names come from the detail responses, proving the second request ran.
      expect(
        page.items.map((Pokemon p) => p.name),
        everyElement(startsWith('detail-')),
      );
    });

    test('degrades one failed detail request instead of failing the page', () async {
      stubApi(names: <String>['a', 'b'], failingDetailIds: <int>{2});

      final PokemonPage page = await repository.getPage();

      expect(page.items.length, 2);
      expect(page.items[0].name, 'detail-1');
      // The failed one falls back to its name-only form rather than taking the
      // whole page down with it.
      expect(page.items[1].name, 'b');
    });

    for (final AppException failure in const <AppException>[
      NetworkException('offline'),
      RequestTimeoutException('too slow'),
    ]) {
      test('fails the page on a ${failure.runtimeType}', () async {
        // Degrading here filled the grid with name-only cards and no error, so
        // the user had nothing to retry.
        stubApi(
          names: <String>['a', 'b'],
          failingDetailIds: <int>{2},
          detailFailure: failure,
        );

        await expectLater(repository.getPage(), throwsA(failure));
      });
    }
  });

  group('getByIds', () {
    test('sorts by number and asks only for what is missing', () async {
      stubApi(names: <String>['a', 'b', 'c']);
      await repository.getById(3);

      final List<Pokemon> favorites = await repository.getByIds(<int>{3, 1});

      expect(favorites.map((Pokemon p) => p.id), <int>[1, 3]);
      verify(detailRequest).called(2);
    });

    test('fails when one of them cannot be fetched', () async {
      // An id alone has no name to show, so there is nothing to degrade to.
      stubApi(names: <String>['a', 'b'], failingDetailIds: <int>{2});

      await expectLater(
        repository.getByIds(<int>{1, 2}),
        throwsA(isA<ServerException>()),
      );
    });
  });

  group('searchByName', () {
    test('returns nothing for a blank query, without any request', () async {
      stubApi(names: <String>['pikachu']);

      expect(await repository.searchByName('   '), isEmpty);
      verifyNever(listRequest);
    });

    test('matches on a substring, case-insensitively', () async {
      stubApi(names: <String>['bulbasaur', 'pikachu', 'raichu']);

      final List<Pokemon> results = await repository.searchByName('CHU');

      // pikachu and raichu, not bulbasaur.
      expect(results.length, 2);
    });

    test('fetches the name index once and reuses it', () async {
      stubApi(names: <String>['pikachu', 'raichu']);

      await repository.searchByName('chu');
      await repository.searchByName('pika');
      await repository.searchByName('rai');

      // The real index is ~1350 entries and ~90 KB. Refetching it on every
      // keystroke is exactly what this cache exists to prevent.
      verify(listRequest).called(1);
    });

    test('a superseded search leaves the index to the next one', () async {
      // The index download is shared: cancelling it with the search that
      // started it also failed the next search, which was waiting for the same
      // future, and the screen stayed on the spinner.
      final Completer<void> indexArrives = Completer<void>();
      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
        ..httpClientAdapter = FakeHttpClientAdapter((
          RequestOptions options,
        ) async {
          if (options.uri.path != '/pokemon') {
            return jsonBody(pokemonDetailJson(idFromPath(options.uri.path)));
          }
          await indexArrives.future;
          return jsonBody(pokemonListJson(count: 3));
        });
      final PokemonRepository repository = PokemonRepository(PokemonApi(dio));

      final CancelToken superseded = CancelToken();
      final Future<void> first = expectLater(
        repository.searchByName('poke', cancelToken: superseded),
        throwsA(isA<RequestCancelledException>()),
      );
      superseded.cancel();
      final Future<List<Pokemon>> second = repository.searchByName(
        'pokemon',
        cancelToken: CancelToken(),
      );
      indexArrives.complete();

      await first;
      expect(await second, hasLength(3));
    });

    test('caps how many matches get hydrated', () async {
      stubApi(names: List<String>.generate(50, (int i) => 'pokemon-$i'));

      final List<Pokemon> results = await repository.searchByName(
        'pokemon',
        limit: 5,
      );

      expect(results.length, 5);
    });
  });
}
