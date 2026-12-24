import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:yamt/features/inventory/data/global_food_item_repository.dart';
import 'package:yamt/features/inventory/data/'
    'off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';
import 'package:yamt/features/inventory/domain/global_food_item.dart';
import 'package:yamt/features/inventory/domain/inventory_amount_parser.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_service.dart';

import '../../inventory/support/generic_food_server_examples.dart';

/// A search server that records what it is asked and answers by [answer].
class _Server {
  new(this.answer);

  http.Response Function(http.Request request) answer;
  final requests = <Uri>[];

  http.Client get client => MockClient((request) async {
    requests.add(request.url);
    return answer(request);
  });
}

http.Response _ok(String body) => http.Response(
  body,
  200,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

HttpOffProductSearchRepository _repository(_Server server) =>
    HttpOffProductSearchRepository(
      client: server.client,
      searchUri: Uri.parse('https://example.com/search'),
      deviceLocale: () => const Locale('de'),
    );

class _Catalog implements GlobalFoodItemRepository {
  new({this.items = const [], this.fails = false});

  final List<GlobalFoodItem> items;
  final bool fails;

  @override
  Future<List<GlobalFoodItem>> searchCandidates({
    String? normalizedName,
    String? normalizedStoreName,
    String? barcode,
    String? foodFingerprint,
    List<String> searchTokens = const <String>[],
    int limit = 20,
  }) async {
    await Future<void>.delayed(Duration.zero);
    if (fails) throw StateError('catalog down');
    return items;
  }

  @override
  Future<bool> appendAll(List<GlobalFoodItem> items) async => true;
}

ProductSearchService _service(_Server server, {_Catalog? catalog}) =>
    ProductSearchService(
      offRepository: _repository(server),
      globalFoodItemRepository: catalog ?? _Catalog(),
    );

GlobalFoodItem _catalogApfel() => GlobalFoodItem.create(
  id: 'cat-apfel',
  name: 'Apfel',
  now: DateTime.utc(2026, 12, 22),
);

void main() {
  group('GF12 the repository asks once, with the order', () {
    for (final order in GenericFoodOrder.values) {
      test('GF12: a typed word with ${order.name} is one request with '
          'generic=${order.name} and the word', () async {
        final server = _Server((_) => _ok(searchAnswerBody()));

        await _repository(server)
            .searchWithGenericFoods(query: 'Reis', order: order, limit: 15);

        expect(server.requests, hasLength(1));
        final query = server.requests.single.queryParameters;
        expect(query['generic'], order.name);
        expect(query['q'], 'Reis');
      });
    }

    test(
      'GF12: store, brand and weight go along in the same request',
      () async {
        final server = _Server((_) => _ok(searchAnswerBody()));

        await _repository(server).searchWithGenericFoods(
          query: 'Reis',
          order: GenericFoodOrder.raw,
          store: 'Lidl',
          brand: 'Ja!',
          weight: '1000g',
          limit: 15,
        );

        expect(server.requests, hasLength(1));
        final query = server.requests.single.queryParameters;
        expect(query['generic'], 'raw');
        expect(query['q'], 'Reis');
        expect(query['store'], 'Lidl');
        expect(query['brand'], 'Ja!');
        expect(query['weight'], '1000g');
      },
    );

    test('GF12: without an order there is no generic parameter', () async {
      final server = _Server((_) => _ok(searchAnswerBody()));

      await _repository(server).search(query: 'Reis', store: 'Lidl');

      expect(server.requests, hasLength(1));
      expect(
        server.requests.single.queryParameters,
        isNot(contains('generic')),
      );
    });

    test('GF12: a printed receipt line never asks for plain foods', () async {
      final server = _Server((_) => _ok(searchAnswerBody()));

      await _repository(server).search(
        query: 'REIS 1KG',
        store: 'Lidl',
        isReceiptLine: true,
        readableName: 'Reis',
      );

      expect(server.requests, hasLength(1));
      final query = server.requests.single.queryParameters;
      expect(query, isNot(contains('generic')));
      expect(query['raw'], 'REIS 1KG');
    });

    test('GF12: the answer gives the products and the plain foods with all '
        'their fields', () async {
      final server = _Server(
        (_) => _ok(
          searchAnswerBody(
            products: [serverVollmilch],
            genericFoods: [serverApfel, serverMilch, serverToastbrot],
          ),
        ),
      );

      final answer = await _repository(server).searchWithGenericFoods(
        query: 'Apfel',
        order: GenericFoodOrder.eaten,
        limit: 15,
      );

      expect(answer.products.map((p) => p.name), ['Vollmilch']);
      expect(answer.products.single.brand, 'Ja!');
      expect(answer.genericFoods.map((f) => f.id), [
        'apfel',
        'milch',
        'toastbrot',
      ]);
      final apfel = answer.genericFoods[0];
      expect(apfel.name, 'Apfel');
      expect(apfel.note, 'roh');
      expect(apfel.icon, 'apfel');
      expect(apfel.unit, InventoryAmountUnit.gram);
      expect(apfel.nutrition.per100Kcal, 58);
      expect(apfel.nutrition.per100Fat, 0.5);
      expect(apfel.nutrition.per100SaturatedFat, 0.2);
      expect(apfel.nutrition.per100Carbs, 11.7);
      expect(apfel.nutrition.per100Sugar, 10.49);
      expect(apfel.nutrition.per100Protein, 0.42);
      expect(apfel.nutrition.per100Salt, 0);
      expect(portionSummary(apfel.portions), [
        ('small', '1 Stück, klein', 90.0, true),
        ('medium', '1 Stück, mittel', 125.0, true),
        ('large', '1 Stück, groß', 165.0, true),
      ]);
      final milch = answer.genericFoods[1];
      expect(milch.unit, InventoryAmountUnit.milliliter);
      expect(portionSummary(milch.portions), [
        ('glass_small', '1 Glas, klein', 150.0, false),
        ('glass', '1 Glas', 200.0, false),
      ]);
      expect(answer.genericFoods[2].note, isNull);
    });

    test('GF12: no generic_foods in the answer means no plain foods', () async {
      final server = _Server(
        (_) => _ok(searchAnswerBody(products: [serverVollmilch])),
      );

      final answer = await _repository(server).searchWithGenericFoods(
        query: 'Milch',
        order: GenericFoodOrder.raw,
        limit: 15,
      );

      expect(answer.genericFoods, isEmpty);
      expect(answer.products.map((p) => p.name), ['Vollmilch']);
    });

    test('GF12: an unreadable plain food entry leaves the products as they '
        'are', () async {
      final server = _Server(
        (_) => _ok(
          searchAnswerBody(
            products: [serverVollmilch],
            genericFoods: [
              {'id': 'kaputt'},
            ],
          ),
        ),
      );

      final answer = await _repository(server).searchWithGenericFoods(
        query: 'Milch',
        order: GenericFoodOrder.raw,
        limit: 15,
      );

      expect(answer.products.map((p) => p.name), ['Vollmilch']);
      expect(answer.genericFoods.map((f) => f.id), isNot(contains('kaputt')));
    });

    test('GF12: one broken plain food entry between two good ones drops '
        'alone: both good ones and the products stay', () async {
      final server = _Server(
        (_) => _ok(
          searchAnswerBody(
            products: [serverVollmilch],
            genericFoods: [
              serverBanane,
              {'id': 'kaputt'},
              serverApfel,
            ],
          ),
        ),
      );

      final answer = await _repository(server).searchWithGenericFoods(
        query: 'Apfel',
        order: GenericFoodOrder.eaten,
        limit: 15,
      );

      expect(answer.products.map((p) => p.name), ['Vollmilch']);
      expect(answer.genericFoods.map((f) => f.id), ['banane', 'apfel']);
    });

    test('GF12: a generic_foods field that is no list leaves the products as '
        'they are', () async {
      final server = _Server(
        (_) => _ok(
          searchAnswerBody(products: [serverVollmilch], genericFoods: 'nope'),
        ),
      );

      final answer = await _repository(server).searchWithGenericFoods(
        query: 'Milch',
        order: GenericFoodOrder.raw,
        limit: 15,
      );

      expect(answer.products.map((p) => p.name), ['Vollmilch']);
      expect(answer.genericFoods, isEmpty);
    });
  });

  group('GF12 the service asks once, in the order of the way in', () {
    for (final order in GenericFoodOrder.values) {
      test('GF12: a typed word with ${order.name} is one request with the '
          'order, and the plain foods come back', () async {
        final server = _Server(
          (_) => _ok(
            searchAnswerBody(
              products: [serverVollmilch],
              genericFoods: [serverReisGekocht, serverReisRoh],
            ),
          ),
        );

        final result = await _service(server)
            .search(query: 'Reis', limit: 15, genericFoods: order);

        expect(server.requests, hasLength(1));
        expect(server.requests.single.queryParameters['generic'], order.name);
        expect(server.requests.single.queryParameters['q'], 'Reis');
        expect(result.hasFailed, isFalse);
        expect(result.genericFoods.map((f) => f.id), [
          'reis_gekocht',
          'reis_roh',
        ]);
        expect(result.results.map((p) => p.name), ['Vollmilch']);
      });
    }

    test('GF12: a Lidl receipt search sends store, brand and weight with the '
        'order, in one request', () async {
      final server = _Server(
        (_) => _ok(searchAnswerBody(genericFoods: [serverReisRoh])),
      );

      final result = await _service(server).search(
        query: 'Reis',
        limit: 15,
        store: 'Lidl',
        brand: 'Ja!',
        weight: '1000g',
        genericFoods: GenericFoodOrder.raw,
      );

      expect(server.requests, hasLength(1));
      final query = server.requests.single.queryParameters;
      expect(query['generic'], 'raw');
      expect(query['store'], 'Lidl');
      expect(query['brand'], 'Ja!');
      expect(query['weight'], '1000g');
      expect(result.genericFoods.map((f) => f.id), ['reis_roh']);
    });

    test('GF12: without an order nothing asks for plain foods and none '
        'come', () async {
      final server = _Server(
        (_) => _ok(searchAnswerBody(products: [serverVollmilch])),
      );

      final result = await _service(server).search(query: 'Reis', limit: 15);

      expect(server.requests, isNotEmpty);
      for (final request in server.requests) {
        expect(request.queryParameters, isNot(contains('generic')));
      }
      expect(result.genericFoods, isEmpty);
    });

    test('GF12: a barcode never asks for plain foods', () async {
      final server = _Server(
        (_) => _ok(
          searchAnswerBody(
            products: [serverVollmilch],
            genericFoods: [serverApfel],
          ),
        ),
      );

      final result = await _service(server).search(
        query: '4000000000017',
        limit: 15,
        genericFoods: GenericFoodOrder.raw,
      );

      for (final request in server.requests) {
        expect(request.queryParameters, isNot(contains('generic')));
      }
      expect(result.genericFoods, isEmpty);
    });
  });

  group('GF13 the search server fails, the catalog still answers', () {
    test('GF13: catalog found Apfel, server failed: the catalog product, no '
        'plain food, no error', () async {
      final server = _Server((_) => http.Response('boom', 500));

      final result = await _service(
        server,
        catalog: _Catalog(items: [_catalogApfel()]),
      ).search(query: 'Apfel', limit: 15, genericFoods: GenericFoodOrder.eaten);

      expect(result.hasFailed, isFalse);
      expect(result.results.map((p) => p.name), ['Apfel']);
      expect(result.genericFoods, isEmpty);
    });

    test(
      'GF13: nothing in the catalog, server failed: the search failed',
      () async {
        final server = _Server((_) => http.Response('boom', 500));

        final result = await _service(server).search(
          query: 'Apfel',
          limit: 15,
          genericFoods: GenericFoodOrder.eaten,
        );

        expect(result.hasFailed, isTrue);
        expect(result.results, isEmpty);
        expect(result.genericFoods, isEmpty);
      },
    );

    test('GF13: nothing in the catalog, server unreachable: the search '
        'failed', () async {
      final result = await ProductSearchService(
        offRepository: HttpOffProductSearchRepository(
          client: MockClient(
            (_) async => throw http.ClientException('no connection'),
          ),
          searchUri: Uri.parse('https://example.com/search'),
          deviceLocale: () => const Locale('de'),
        ),
        globalFoodItemRepository: _Catalog(),
      ).search(query: 'Apfel', limit: 15, genericFoods: GenericFoodOrder.eaten);

      expect(result.hasFailed, isTrue);
    });

    test('GF13: catalog failed, server found Apfel and brands: both, no '
        'error', () async {
      final server = _Server(
        (_) => _ok(
          searchAnswerBody(
            products: [serverVollmilch],
            genericFoods: [serverApfel],
          ),
        ),
      );

      final result = await _service(
        server,
        catalog: _Catalog(fails: true),
      ).search(query: 'Apfel', limit: 15, genericFoods: GenericFoodOrder.eaten);

      expect(result.hasFailed, isFalse);
      expect(result.results.map((p) => p.name), ['Vollmilch']);
      expect(result.genericFoods.map((f) => f.id), ['apfel']);
    });

    test('GF13: nothing in the catalog, server answered no plain food and no '
        'brand: empty, no error', () async {
      final server = _Server((_) => _ok(searchAnswerBody()));

      final result = await _service(
        server,
      ).search(query: 'Apfel', limit: 15, genericFoods: GenericFoodOrder.eaten);

      expect(result.hasFailed, isFalse);
      expect(result.results, isEmpty);
      expect(result.genericFoods, isEmpty);
    });

    test('GF13: nothing in the catalog, server answered Apfel and no brand: '
        'Apfel, no error', () async {
      final server = _Server(
        (_) => _ok(searchAnswerBody(genericFoods: [serverApfel])),
      );

      final result = await _service(
        server,
      ).search(query: 'Apfel', limit: 15, genericFoods: GenericFoodOrder.eaten);

      expect(result.hasFailed, isFalse);
      expect(result.results, isEmpty);
      expect(result.genericFoods.map((f) => f.id), ['apfel']);
    });

    test('GF13: asking again asks the catalog and the server again, and the '
        'plain foods come back', () async {
      var fails = true;
      final server = _Server(
        (_) => fails
            ? http.Response('boom', 500)
            : _ok(searchAnswerBody(genericFoods: [serverApfel])),
      );
      final service = _service(server);

      final first = await service.search(
        query: 'Apfel',
        limit: 15,
        genericFoods: GenericFoodOrder.eaten,
      );
      fails = false;
      final second = await service.search(
        query: 'Apfel',
        limit: 15,
        genericFoods: GenericFoodOrder.eaten,
      );

      expect(first.hasFailed, isTrue);
      expect(second.hasFailed, isFalse);
      expect(second.genericFoods.map((f) => f.id), ['apfel']);
      expect(server.requests, hasLength(2));
    });
  });
}
