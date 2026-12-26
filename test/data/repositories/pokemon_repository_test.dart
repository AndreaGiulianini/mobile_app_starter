import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app_starter/data/repositories/pokemon_repository.dart';
import 'package:mobile_app_starter/data/services/client.dart';
import 'package:mobile_app_starter/domain/app_exception.dart';
import 'package:mobile_app_starter/domain/models/pokemon.dart';
import 'package:mobile_app_starter/domain/models/pokemon_page.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fake_http_client_adapter.dart';
import '../../helpers/fixtures.dart';

class MockClientAPI extends Mock implements ClientAPI;

void main() {
  late MockClientAPI client;
  late PokemonRepository repository;

  setUpAll(() {
    registerFallbackValue(Request(url: '', method: HttpMethod.get));
  });

  setUp(() {
    client = MockClientAPI();
    repository = PokemonRepository(client);
  });

  /// Stubs [ClientAPI.request], not the extension methods on top of it — those
  /// are dispatched statically and mocktail cannot intercept them. See
  /// ARCHITECTURE.md, "Two mocking seams".
  void stubTransport({
    required List<String> names,
    Set<int> failingDetailIds = const <int>{},
    AppException? detailFailure,
  }) {
    when(() => client.request(request: any(named: 'request'))).thenAnswer((
      Invocation invocation,
    ) async {
      final Request req = invocation.namedArguments[#request]! as Request;
      final RequestOptions options = RequestOptions(path: req.url);

      // The list endpoint is '/pokemon' with queryParameters; details are
      // '/pokemon/<id>'.
      if (req.url == '/pokemon') {
        return Response<dynamic>(
          requestOptions: options,
          data: <String, dynamic>{
            'count': names.length,
            'results': <Map<String, dynamic>>[
              for (int i = 0; i < names.length; i++)
                <String, dynamic>{
                  'name': names[i],
                  'url': 'https://pokeapi.co/api/v2/pokemon/${i + 1}/',
                },
            ],
          },
        );
      }

      final int id = idFromPath(req.url);
      if (failingDetailIds.contains(id)) {
        // An AppException, as the real ClientAPI guarantees: the repository
        // deliberately does not swallow anything broader.
        throw detailFailure ??
            ServerException('detail $id unavailable', statusCode: 500);
      }
      return Response<dynamic>(
        requestOptions: options,
        data: <String, dynamic>{...pokemonDetailJson(id), 'name': 'detail-$id'},
      );
    });
  }

  int listCalls() => verify(
    () => client.request(
      request: any(
        named: 'request',
        that: predicate<Request>((Request r) => r.url == '/pokemon'),
      ),
    ),
  ).callCount;

  group('getPage', () {
    test('hydrates every entry with its detail payload', () async {
      stubTransport(names: <String>['a', 'b', 'c']);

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
      stubTransport(names: <String>['a', 'b'], failingDetailIds: <int>{2});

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
        stubTransport(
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
      stubTransport(names: <String>['a', 'b', 'c']);
      await repository.getById(3);

      final List<Pokemon> favorites = await repository.getByIds(<int>{3, 1});

      expect(favorites.map((Pokemon p) => p.pokemonId), <int>[1, 3]);
      verify(() => client.request(request: any(named: 'request'))).called(2);
    });

    test('fails when one of them cannot be fetched', () async {
      // An id alone has no name to show, so there is nothing to degrade to.
      stubTransport(names: <String>['a', 'b'], failingDetailIds: <int>{2});

      await expectLater(
        repository.getByIds(<int>{1, 2}),
        throwsA(isA<ServerException>()),
      );
    });
  });

  group('searchByName', () {
    test('returns nothing for a blank query, without any request', () async {
      stubTransport(names: <String>['pikachu']);

      expect(await repository.searchByName('   '), isEmpty);
      verifyNever(() => client.request(request: any(named: 'request')));
    });

    test('matches on a substring, case-insensitively', () async {
      stubTransport(names: <String>['bulbasaur', 'pikachu', 'raichu']);

      final List<Pokemon> results = await repository.searchByName('CHU');

      // pikachu and raichu, not bulbasaur.
      expect(results.length, 2);
    });

    test('fetches the name index once and reuses it', () async {
      stubTransport(names: <String>['pikachu', 'raichu']);

      await repository.searchByName('chu');
      await repository.searchByName('pika');
      await repository.searchByName('rai');

      // The real index is ~1350 entries and ~90 KB. Refetching it on every
      // keystroke is exactly what this cache exists to prevent.
      expect(listCalls(), 1);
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
      final PokemonRepository repository = PokemonRepository(
        ClientAPI(dio: dio),
      );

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
      stubTransport(names: List<String>.generate(50, (int i) => 'pokemon-$i'));

      final List<Pokemon> results = await repository.searchByName(
        'pokemon',
        limit: 5,
      );

      expect(results.length, 5);
    });
  });
}
