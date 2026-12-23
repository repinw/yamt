// The plain-food lookup of "Egal, irgendeins" (#967, GF14, GF15): one POST
// to the search server, the food's name in the body and not in the address.

import 'dart:convert';
import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:yamt/features/inventory/data/generic_food_repository.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';
import 'package:yamt/features/inventory/domain/inventory_amount_parser.dart';

import '../support/generic_food_server_examples.dart';

class _Server {
  new(this.answer);

  final http.Response Function(http.Request request) answer;
  final requests = <http.Request>[];

  http.Client get client => MockClient((request) async {
    requests.add(request);
    return answer(request);
  });
}

http.Response _ok(Object body) => http.Response(
  jsonEncode(body),
  200,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

HttpGenericFoodRepository _repository(
  http.Client client, {
  Locale locale = const Locale('de'),
  String searchUrl = 'https://example.com/search',
}) => HttpGenericFoodRepository(
  client: client,
  searchUri: Uri.parse(searchUrl),
  deviceLocale: () => locale,
);

void main() {
  test('GF14: one POST to /generic-foods with the name and the language in '
      'the body, never in the address', () async {
    final server = _Server(
      (_) => _ok({
        'ok': true,
        'foods': {'Reis': serverReisRoh},
      }),
    );

    await _repository(server.client).loadFood(['Reis']);

    expect(server.requests, hasLength(1));
    final request = server.requests.single;
    expect(request.method, 'POST');
    expect(request.url.host, 'example.com');
    expect(request.url.path, '/generic-foods');
    expect(request.url.query, isEmpty);
    expect(request.url.toString(), isNot(contains('Reis')));
    expect(jsonDecode(request.body), {
      'names': ['Reis'],
      'lang': 'de',
    });
  });

  test('GF14: the lookup keeps a prefix of the search address, and an '
      'address without a search path gets the endpoint appended', () async {
    const paths = {
      'https://example.com': '/generic-foods',
      'https://example.com/api': '/api/generic-foods',
      'https://example.com/api/search': '/api/generic-foods',
    };
    for (final MapEntry(key: searchUrl, value: path) in paths.entries) {
      final server = _Server(
        (_) => _ok({
          'ok': true,
          'foods': {'Reis': null},
        }),
      );

      await _repository(server.client, searchUrl: searchUrl).loadFood(['Reis']);

      expect(server.requests.single.url.path, path, reason: searchUrl);
    }
  });

  test('GF14: a name that is no address character is sent whole, in the '
      'body', () async {
    final server = _Server(
      (_) => _ok({
        'ok': true,
        'foods': {'Käse & Öl?x=1': null},
      }),
    );

    await _repository(server.client).loadFood(['Käse & Öl?x=1']);

    final request = server.requests.single;
    expect(request.url.query, isEmpty);
    expect(jsonDecode(request.body), {
      'names': ['Käse & Öl?x=1'],
      'lang': 'de',
    });
  });

  test('GF14: the food of the answer is read in its raw form', () async {
    final server = _Server(
      (_) => _ok({
        'ok': true,
        'foods': {'Reis': serverReisRoh},
      }),
    );

    final food = await _repository(server.client).loadFood(['Reis']);

    expect(food, isNotNull);
    expect(food!.id, 'reis_roh');
    expect(food.name, 'Reis');
    expect(food.unit, InventoryAmountUnit.gram);
    expect(food.nutrition.per100Kcal, 351);
    expect(
      [for (final portion in food.portions) (portion.id, portion.amount)],
      [('portion', 55.0)],
    );
  });

  test('GF14: all names go in one request body, in their order', () async {
    final server = _Server(
      (_) => _ok({
        'ok': true,
        'foods': {
          'Reis, gekocht': serverReisGekocht,
          'gekochter Reis': serverReisGekocht,
          'Reis': serverReisRoh,
        },
      }),
    );

    await _repository(server.client)
        .loadFood(['Reis, gekocht', 'gekochter Reis', 'Reis']);

    expect(server.requests, hasLength(1));
    expect(jsonDecode(server.requests.single.body), {
      'names': ['Reis, gekocht', 'gekochter Reis', 'Reis'],
      'lang': 'de',
    });
  });

  test('GF14: the first known name wins although a later one is known '
      'too', () async {
    final server = _Server(
      (_) => _ok({
        'ok': true,
        'foods': {
          'Reis, gekocht': null,
          'gekochter Reis': serverReisGekocht,
          'Reis': serverReisRoh,
        },
      }),
    );

    final food = await _repository(server.client)
        .loadFood(['Reis, gekocht', 'gekochter Reis', 'Reis']);

    expect(food?.id, 'reis_gekocht');
  });

  test('GF15: no known name gives null', () async {
    final server = _Server(
      (_) => _ok({
        'ok': true,
        'foods': {'Pandanblatt, frisch': null, 'Pandanblatt': null},
      }),
    );

    expect(
      await _repository(server.client)
          .loadFood(['Pandanblatt, frisch', 'Pandanblatt']),
      isNull,
    );
  });

  test('GF15: a name that is not in the list is null', () async {
    final server = _Server(
      (_) => _ok({
        'ok': true,
        'foods': {'Pandanblatt': null},
      }),
    );

    expect(await _repository(server.client).loadFood(['Pandanblatt']), isNull);
  });

  test('GF15: an error status throws, so that the AI is asked', () async {
    final server = _Server((_) => http.Response('boom', 500));

    await expectLater(
      _repository(server.client).loadFood(['Reis']),
      throwsA(anything),
    );
  });

  test('GF15: no connection throws, so that the AI is asked', () async {
    final client = MockClient(
      (_) async => throw http.ClientException('offline'),
    );

    await expectLater(
      _repository(client).loadFood(['Reis']),
      throwsA(anything),
    );
  });

  test('GF15: an answer that is not JSON gives no food (it throws or is '
      'null), never a half food', () async {
    final server = _Server((_) => http.Response('<html>', 200));

    await _givesNoFood(_repository(server.client).loadFood(['Reis']));
  });

  test('GF15: a food the app cannot read gives no food', () async {
    final server = _Server(
      (_) => _ok({
        'ok': true,
        'foods': {
          'Reis': {'id': 'reis_roh', 'name': 'Reis'},
        },
      }),
    );

    await _givesNoFood(_repository(server.client).loadFood(['Reis']));
  });

  test('GF15: an answer with ok false gives no food', () async {
    final server = _Server((_) => _ok({'ok': false}));

    await _givesNoFood(_repository(server.client).loadFood(['Reis']));
  });
  test('GF14: an empty name and one over 100 characters are left out of the '
      'request', () async {
    final server = _Server(
      (_) => _ok({
        'ok': true,
        'foods': {'Reis': serverReisRoh},
      }),
    );
    final tooLong = 'R' * 101;

    final food = await _repository(server.client)
        .loadFood(['', tooLong, 'Reis', 'R' * 100]);
    expect(food?.id, 'reis_roh');

    expect((jsonDecode(server.requests.single.body) as Map)['names'], [
      'Reis',
      'R' * 100,
    ]);
  });

  test('GF14: no name left sends no request and gives null', () async {
    final server = _Server(
      (_) => _ok({'ok': true, 'foods': <String, Object?>{}}),
    );

    final food = await _repository(server.client).loadFood(['', 'R' * 101]);

    expect(food, isNull);
    expect(server.requests, isEmpty);
  });
}

// The lookup either throws or says "no food"; it never gives a food.
Future<void> _givesNoFood(Future<GenericFood?> lookup) async {
  try {
    expect(await lookup, isNull);
  } on Object catch (error) {
    if (error is TestFailure) rethrow;
  }
}
