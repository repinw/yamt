import 'dart:async';
import 'dart:convert';
import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:yamt/features/inventory/data/'
    'off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';

void main() {
  test('search forwards query params and parses text payload', () async {
    late Uri capturedUri;
    final repository = HttpOffProductSearchRepository(
      client: MockClient((request) async {
        capturedUri = request.url;
        return http.Response('''
Score: 34 | token=20 | gram=14 | store=0 | 1 | [Mucci] Waffel | /i.jpg
Score: 22 | token=10 | gram=12 | store=0 | 2 | [bofrost] Vanille
''', 200);
      }),
      searchUri: Uri.parse('https://example.com/search'),
    );

    final results = await repository.search(
      query: 'Waffelh Edb/Nuss',
      store: 'Aldi',
      brand: 'Mucci',
      weight: '1000g',
      limit: 5,
    );

    expect(capturedUri.queryParameters['q'], 'Waffelh Edb/Nuss');
    expect(capturedUri.queryParameters['store'], 'Aldi');
    expect(capturedUri.queryParameters['brand'], 'Mucci');
    expect(capturedUri.queryParameters['weight'], '1000g');
    expect(capturedUri.queryParameters['limit'], '5');
    expect(results, hasLength(2));
    expect(results.first.code, '1');
    expect(results.first.brand, 'Mucci');
    expect(results.first.name, 'Waffel');
    expect(results.first.imageUrl, '/i.jpg');
    expect(results.first.score, 34);
  });

  test('search sends the device country and language', () async {
    late Uri capturedUri;
    final repository = HttpOffProductSearchRepository(
      client: MockClient((request) async {
        capturedUri = request.url;
        return http.Response('{"results": []}', 200);
      }),
      searchUri: Uri.parse('https://example.com/search'),
      deviceLocale: () => const Locale('de', 'AT'),
    );

    await repository.search(query: 'Milch');

    expect(capturedUri.queryParameters['country'], 'at');
    expect(capturedUri.queryParameters['lang'], 'de');
  });

  test(
    'search sends only the language when the locale has no country',
    () async {
      late Uri capturedUri;
      final repository = HttpOffProductSearchRepository(
        client: MockClient((request) async {
          capturedUri = request.url;
          return http.Response('{"results": []}', 200);
        }),
        searchUri: Uri.parse('https://example.com/search'),
        deviceLocale: () => const Locale('en'),
      );

      await repository.search(query: 'Milk');

      expect(capturedUri.queryParameters.containsKey('country'), isFalse);
      expect(capturedUri.queryParameters['lang'], 'en');
    },
  );

  test('search sends a receipt line as raw instead of q', () async {
    late Uri capturedUri;
    final repository = HttpOffProductSearchRepository(
      client: MockClient((request) async {
        capturedUri = request.url;
        return http.Response('{"results": []}', 200);
      }),
      searchUri: Uri.parse('https://example.com/search'),
    );

    await repository.search(
      query: 'SG GGN Raeucherlachs 200g',
      store: 'Netto',
      isReceiptLine: true,
    );

    expect(capturedUri.queryParameters['raw'], 'SG GGN Raeucherlachs 200g');
    expect(capturedUri.queryParameters.containsKey('q'), isFalse);
    expect(capturedUri.queryParameters['store'], 'Netto');
  });

  group('search sends the readable name of a receipt line as name', () {
    Future<Uri> searchWith(
      String? readableName, {
      bool isReceiptLine = true,
      String query = 'Bananen Lose MT',
    }) async {
      late Uri capturedUri;
      final repository = HttpOffProductSearchRepository(
        client: MockClient((request) async {
          capturedUri = request.url;
          return http.Response('{"results": []}', 200);
        }),
        searchUri: Uri.parse('https://example.com/search'),
      );
      await repository.search(
        query: query,
        isReceiptLine: isReceiptLine,
        readableName: readableName,
      );
      return capturedUri;
    }

    test('a different readable name goes out next to raw', () async {
      final uri = await searchWith('Bananen lose');

      expect(uri.queryParameters['raw'], 'Bananen Lose MT');
      expect(uri.queryParameters['name'], 'Bananen lose');
    });

    test('the readable name is trimmed', () async {
      final uri = await searchWith('  Bananen lose ');

      expect(uri.queryParameters['name'], 'Bananen lose');
    });

    test('a readable name equal to the printed line is not sent', () async {
      final uri = await searchWith('Bananen Lose MT');

      expect(uri.queryParameters.containsKey('name'), isFalse);
    });

    test('no, empty and blank readable names are not sent', () async {
      for (final name in <String?>[null, '', '   ']) {
        final uri = await searchWith(name);

        expect(uri.queryParameters.containsKey('name'), isFalse);
        expect(uri.queryParameters['raw'], 'Bananen Lose MT');
      }
    });

    test('a plain search never sends name', () async {
      final uri = await searchWith('Bananen lose', isReceiptLine: false);

      expect(uri.queryParameters['q'], 'Bananen Lose MT');
      expect(uri.queryParameters.containsKey('name'), isFalse);
    });
  });

  test('search parses json payload', () async {
    final repository = HttpOffProductSearchRepository(
      client: MockClient((request) async {
        return http.Response('''
{
  "results": [
    {
      "code": "4063367095306",
      "product_name": "Waffelhörnchen Haselnuss",
      "brands": "K Classic, Kaufland",
      "weight": "800g",
      "image_url": "/images/products/406/336/709/5306/front_de.3.400.jpg",
      "nutrition": {
        "quality_status": "verified",
        "per_100_kcal": 210,
        "per_100_protein": 5.4,
        "per_100_carbs": 24.0,
        "per_100_fat": 8.0,
        "per_100_salt": 1.1
      },
      "score": 34
    }
  ]
}
''', 200);
      }),
      searchUri: Uri.parse('https://example.com/search'),
    );

    final results = await repository.search(query: 'Waffelh Edb/Nuss');

    expect(results, hasLength(1));
    expect(results.single.code, '4063367095306');
    expect(results.single.name, 'Waffelhörnchen Haselnuss');
    expect(results.single.brand, 'K Classic, Kaufland');
    expect(results.single.packageWeight, '800g');
    expect(
      results.single.imageUrl,
      '/images/products/406/336/709/5306/front_de.3.400.jpg',
    );
    expect(results.single.nutrition, isNotNull);
    expect(results.single.nutrition!.per100Kcal, 210);
    expect(results.single.nutrition!.per100Salt, 1.1);
    expect(results.single.score, 34);
  });

  test('search parses v5 nutrition keys from json payload', () async {
    final repository = HttpOffProductSearchRepository(
      client: MockClient((request) async {
        return http.Response('''
{
  "results": [
    {
      "code": "4015051095802",
      "product_name": "Hackfleisch gemischt",
      "brands": "Gut Ponholz",
      "weight": "800 g",
      "image_url": "https://example.com/4015051095802.jpg",
      "nutrition": {
        "energy_kcal_100g": 234.0,
        "proteins_100g": 18.0,
        "carbohydrates_100g": 0.0,
        "fat_100g": 18.0,
        "salt_100g": 0.1775
      },
      "score": 137
    }
  ]
}
''', 200);
      }),
      searchUri: Uri.parse('https://example.com/search'),
    );

    final results = await repository.search(query: 'Hackfleisch gem.');

    expect(results, hasLength(1));
    expect(results.single.nutrition, isNotNull);
    expect(results.single.nutrition!.per100Kcal, 234);
    expect(results.single.nutrition!.per100Protein, 18);
    expect(results.single.nutrition!.per100Carbs, 0);
    expect(results.single.nutrition!.per100Fat, 18);
    expect(results.single.nutrition!.per100Salt, 0.1775);
  });

  test('search parses flat v5 nutrition keys from result root', () async {
    final repository = HttpOffProductSearchRepository(
      client: MockClient((request) async {
        return http.Response('''
{
  "results": [
    {
      "code": "4061462542046",
      "product_name": "Speisequark Magerstufe 0,3 % Fett",
      "brands": "Milsani",
      "weight": "500g",
      "serving_size": "100 g",
      "serving_quantity": 100,
      "serving_quantity_unit": "g",
      "nutrition_quality_status": "verified",
      "energy-kcal_100g": 70.0,
      "proteins_100g": 11.8,
      "carbohydrates_100g": 4.0,
      "fat_100g": 0.3,
      "salt_100g": 0.1,
      "score": 100
    }
  ]
}
''', 200);
      }),
      searchUri: Uri.parse('https://example.com/search'),
    );

    final results = await repository.search(query: '4061462542046');

    expect(results, hasLength(1));
    expect(results.single.servingSize, '100 g');
    expect(results.single.servingQuantity, 100);
    expect(results.single.servingQuantityUnit, 'g');
    expect(results.single.nutrition, isNotNull);
    expect(
      results.single.nutrition!.qualityStatus,
      GlobalFoodNutritionQualityStatus.verified,
    );
    expect(results.single.nutrition!.per100Kcal, 70);
    expect(results.single.nutrition!.per100Protein, 11.8);
    expect(results.single.nutrition!.per100Carbs, 4);
    expect(results.single.nutrition!.per100Fat, 0.3);
    expect(results.single.nutrition!.per100Salt, 0.1);
  });

  test(
    'lookupCandidatesByBarcode prefers exact search match with nutrition',
    () async {
      final requestedPaths = <String>[];
      final repository = HttpOffProductSearchRepository(
        client: MockClient((request) async {
          requestedPaths.add(request.url.path);
          if (request.url.path == '/search') {
            return http.Response('''
{
  "results": [
    {
      "code": "4316268671224",
      "product_name": "Cashews Sour Creme & Onion",
      "brands": "Clarkys",
      "nutrition_quality_status": "verified",
      "nutrition": {
        "energy_kcal_100g": 553.0,
        "proteins_100g": 18.2,
        "carbohydrates_100g": 29.0,
        "fat_100g": 42.0,
        "salt_100g": 1.3
      },
      "score": 100
    }
  ]
}
''', 200);
          }
          return http.Response('''
{
  "ok": true,
  "code": "4316268671224",
  "found": true,
  "product": {
    "code": "4316268671224",
    "name": "Cashews Sour Creme & Onion",
    "brand": "Clarkys",
    "score": 100
  }
}
''', 200);
        }),
        searchUri: Uri.parse('https://example.com/search'),
      );

      final results = await repository.lookupCandidatesByBarcode(
        barcode: '4316268671224',
      );

      expect(requestedPaths, <String>['/search']);
      expect(results, hasLength(1));
      expect(results.single.code, '4316268671224');
      expect(results.single.name, 'Cashews Sour Creme & Onion');
      expect(results.single.brand, 'Clarkys');
      expect(results.single.nutrition, isNotNull);
      expect(
        results.single.nutrition!.qualityStatus,
        GlobalFoodNutritionQualityStatus.verified,
      );
      expect(results.single.nutrition!.per100Kcal, 553);
    },
  );

  test('lookupCandidatesByBarcode falls back to barcode endpoint '
      'when search has no exact match', () async {
    final requestedPaths = <String>[];
    final repository = HttpOffProductSearchRepository(
      client: MockClient((request) async {
        requestedPaths.add(request.url.path);
        if (request.url.path == '/search') {
          return http.Response('''
{
  "results": [
    {
      "code": "999",
      "product_name": "Other product",
      "score": 50
    }
  ]
}
''', 200);
        }
        return http.Response('''
{
  "ok": true,
  "code": "4316268671224",
  "found": true,
  "product": {
    "code": "4316268671224",
    "name": "Cashews Sour Creme & Onion",
    "brand": "Clarkys",
    "score": 100
  }
}
''', 200);
      }),
      searchUri: Uri.parse('https://example.com/search'),
    );

    final results = await repository.lookupCandidatesByBarcode(
      barcode: '4316268671224',
    );

    expect(requestedPaths, <String>['/search', '/barcode']);
    expect(results, hasLength(1));
    expect(results.single.code, '4316268671224');
    expect(results.single.name, 'Cashews Sour Creme & Onion');
  });

  test('lookupCandidatesByBarcode falls back to barcode endpoint '
      'when barcode search returns http 500', () async {
    final requestedPaths = <String>[];
    final repository = HttpOffProductSearchRepository(
      client: MockClient((request) async {
        requestedPaths.add(request.url.path);
        if (request.url.path == '/search') {
          return http.Response('server error', 500);
        }
        return http.Response('''
{
  "ok": true,
  "code": "4316268671224",
  "found": true,
  "product": {
    "code": "4316268671224",
    "name": "Cashews Sour Creme & Onion",
    "brand": "Clarkys",
    "score": 100
  }
}
''', 200);
      }),
      searchUri: Uri.parse('https://example.com/search'),
    );

    final results = await repository.lookupCandidatesByBarcode(
      barcode: '4316268671224',
    );

    expect(requestedPaths, <String>['/search', '/barcode']);
    expect(results, hasLength(1));
    expect(results.single.code, '4316268671224');
    expect(results.single.name, 'Cashews Sour Creme & Onion');
  });

  test('lookupCandidatesByBarcode returns empty list when not found', () async {
    final repository = HttpOffProductSearchRepository(
      client: MockClient((request) async {
        if (request.url.path == '/search') {
          return http.Response('{"results":[]}', 200);
        }
        return http.Response('''
{
  "ok": true,
  "code": "4006381333931",
  "found": false,
  "product": null
}
''', 200);
      }),
      searchUri: Uri.parse('https://example.com/search'),
    );

    final result = await repository.lookupCandidatesByBarcode(
      barcode: '4006381333931',
    );

    expect(result, isEmpty);
  });

  test('lookupCandidatesByBarcode throws when the server cannot be reached '
      'so an unknown barcode stays distinguishable', () async {
    final requestedPaths = <String>[];
    final repository = HttpOffProductSearchRepository(
      client: MockClient((request) async {
        requestedPaths.add(request.url.path);
        throw http.ClientException('Failed host lookup', request.url);
      }),
      searchUri: Uri.parse('https://example.com/search'),
    );

    await expectLater(
      repository.lookupCandidatesByBarcode(barcode: '4006381333931'),
      throwsA(isA<http.ClientException>()),
    );
    // The first unreachable request already answers: no second timeout.
    expect(requestedPaths, <String>['/search']);
  });

  test('lookupCandidatesByBarcode still asks the barcode endpoint when the '
      'search times out', () async {
    final repository = HttpOffProductSearchRepository(
      client: MockClient((request) async {
        if (request.url.path == '/search') {
          throw TimeoutException('slow search');
        }
        return http.Response(
          jsonEncode({
            'ok': true,
            'code': '4006381333931',
            'found': true,
            'product': {'code': '4006381333931', 'name': 'Milk', 'score': 100},
          }),
          200,
        );
      }),
      searchUri: Uri.parse('https://example.com/search'),
    );

    final result = await repository.lookupCandidatesByBarcode(
      barcode: '4006381333931',
    );

    expect(result.map((product) => product.name), ['Milk']);
  });

  test('lookupCandidatesByBarcode still asks the barcode endpoint when the '
      'search answers with a server error, and throws when that fails '
      'too', () async {
    final requestedPaths = <String>[];
    final repository = HttpOffProductSearchRepository(
      client: MockClient((request) async {
        requestedPaths.add(request.url.path);
        return http.Response('oops', 500);
      }),
      searchUri: Uri.parse('https://example.com/search'),
    );

    await expectLater(
      repository.lookupCandidatesByBarcode(barcode: '4006381333931'),
      throwsA(isA<OffProductSearchStatusException>()),
    );
    expect(requestedPaths, <String>['/search', '/barcode']);
  });

  test('search throws when the server cannot be reached', () async {
    final repository = HttpOffProductSearchRepository(
      client: MockClient((request) async {
        throw http.ClientException('Failed host lookup', request.url);
      }),
      searchUri: Uri.parse('https://example.com/search'),
    );

    await expectLater(
      repository.search(query: 'Milch'),
      throwsA(isA<http.ClientException>()),
    );
  });

  test('search throws on a server error (status 500)', () async {
    final repository = HttpOffProductSearchRepository(
      client: MockClient((request) async => http.Response('boom', 500)),
      searchUri: Uri.parse('https://example.com/search'),
    );

    await expectLater(
      repository.search(query: 'Milch'),
      throwsA(isA<OffProductSearchStatusException>()),
    );
  });
}
