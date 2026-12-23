// #940, S66: the search result keeps whether the server gave the values per
// 100 ml. Own file: it needs `OffProductSearchResult.per100Ml` (bool, default
// false) and does not compile before the builder adds it.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/data/off_product_search_response_parser.dart';
import 'package:yamt/features/inventory/data/off_product_search_result.dart';
import 'package:yamt/features/inventory/data/off_product_search_result_quality.dart';
import 'package:yamt/features/inventory/domain/global_food_nutrition.dart';

String _payload(String basis) =>
    '''
{
  "results": [
    {
      "code": "1",
      "product_name": "Milch",
      "brands": "Alpro",
      "nutrition": {
        "energy_kcal_$basis": 64,
        "fat_$basis": 3.5,
        "carbohydrates_$basis": 4.8,
        "proteins_$basis": 3.4
      }
    }
  ]
}
''';

OffProductSearchResult _result({
  bool per100Ml = false,
  GlobalFoodNutrition? nutrition,
}) => OffProductSearchResult(
  code: 'x',
  name: 'Milch',
  score: 1,
  per100Ml: per100Ml,
  nutrition: nutrition,
);

void main() {
  const parser = OffProductSearchResponseParser();

  test('S66: values named _100ml give a result that says per 100 ml', () {
    final result = parser.parse(_payload('100ml')).single;
    expect(result.nutrition!.per100Kcal, 64);
    expect(result.per100Ml, isTrue);
  });

  test('S66: values named _100g do not say per 100 ml', () {
    final result = parser.parse(_payload('100g')).single;
    expect(result.nutrition!.per100Kcal, 64);
    expect(result.per100Ml, isFalse);
  });

  test('S66: per100Ml is false by default', () {
    expect(_result().per100Ml, isFalse);
  });

  test('S66: merging results keeps per 100 ml of the preferred result', () {
    final merged = mergeMatchingSearchResults(
      preferred: _result(per100Ml: true),
      secondary: _result(),
    );
    expect(merged.per100Ml, isTrue);
  });

  test('S66: merging takes the nutrition and its basis from the secondary '
      'result when the preferred one has none', () {
    const nutrition = GlobalFoodNutrition(
      qualityStatus: GlobalFoodNutritionQualityStatus.unverified,
      per100Kcal: 64,
    );
    final merged = mergeMatchingSearchResults(
      preferred: _result(),
      secondary: _result(per100Ml: true, nutrition: nutrition),
    );
    expect(merged.nutrition, nutrition);
    expect(merged.per100Ml, isTrue);
  });

  group('S66: a saved food and a server hit with one barcode collapse', () {
    const nutrition = GlobalFoodNutrition(
      qualityStatus: GlobalFoodNutritionQualityStatus.unverified,
      per100Kcal: 828,
      per100Fat: 92,
      per100Carbs: 0,
      per100Protein: 0,
    );

    // The catalog copy of the saved food: never per 100 ml, and it scores
    // higher (it has a catalog id).
    OffProductSearchResult catalog() => const OffProductSearchResult(
      code: '4000000000099',
      name: 'Avocadoöl',
      score: 1,
      nutrition: nutrition,
      globalFoodItemId: 'item-1',
    );

    OffProductSearchResult server({required bool per100Ml}) =>
        OffProductSearchResult(
          code: '4000000000099',
          name: 'Avocadoöl',
          score: 1,
          nutrition: nutrition,
          per100Ml: per100Ml,
        );

    for (final catalogFirst in [true, false]) {
      final order = catalogFirst ? 'catalog first' : 'server first';
      test('S66: server says per 100 ml, catalog does not: one result, '
          'per 100 ml ($order)', () {
        final list = [catalog(), server(per100Ml: true)];
        final results = collapseDominatedOffProductSearchResults(
          catalogFirst ? list : list.reversed.toList(),
        );
        expect(results, hasLength(1));
        expect(results.single.per100Ml, isTrue);
      });

      test('S66: neither says per 100 ml: one result, not per 100 ml '
          '($order)', () {
        final list = [catalog(), server(per100Ml: false)];
        final results = collapseDominatedOffProductSearchResults(
          catalogFirst ? list : list.reversed.toList(),
        );
        expect(results, hasLength(1));
        expect(results.single.per100Ml, isFalse);
      });
    }
  });
}
