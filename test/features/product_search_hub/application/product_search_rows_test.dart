import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_row.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_rows.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'product_search_rules.dart';

import '../acceptance/search_hub_scenario.dart';
import '../support/fake_search_vorrat.dart';

List<ProductSearchRow> _brands(
  List<OffProductSearchResult> hits, {
  String query = 'Haferflocken',
  Set<String> milliliterFoods = const {},
}) => productSearchBrandRows(
  hits,
  query: query,
  milliliterFoods: milliliterFoods,
);

void main() {
  group('identical brand hits show once (K17)', () {
    final nutrition = label(kcal: 241, fat: 2.7, carbs: 45, protein: 7.5);
    OffProductSearchResult hitOf({String size = '500 g', double kcal = 241}) =>
        hit(
          'Haferflocken',
          brand: 'Gut & Günstig',
          size: size,
          nutrition: label(kcal: kcal, fat: 2.7, carbs: 45, protein: 7.5),
        );

    test('twice the same: one row', () {
      expect(_brands([hitOf(), hitOf()]), hasLength(1));
    });

    test('one has 380 g: two rows', () {
      expect(_brands([hitOf(), hitOf(size: '380 g')]), hasLength(2));
    });

    test('one has 229 kcal: two rows', () {
      expect(_brands([hitOf(), hitOf(kcal: 229)]), hasLength(2));
    });

    test('the rows keep the order of the search and have their own ids', () {
      final rows = _brands([
        hit('Haferflocken', brand: 'A', nutrition: nutrition, code: '1'),
        hit('Haferflocken', brand: 'B', nutrition: nutrition, code: '1'),
        hit('Haferflocken', brand: 'C', nutrition: nutrition, code: '2'),
      ]);
      expect([for (final row in rows) row.name], ['A', 'B', 'C']);
      expect({for (final row in rows) row.id}, hasLength(3));
    });
  });

  group('per 100 g or per 100 ml (K12)', () {
    // (package size, the Vorrat holds it in ml, per 100 ml)
    final table = <(String?, bool, bool)>[
      ('1 l', false, true),
      ('500 ml', false, true),
      ('500 g', false, false),
      (null, true, true),
      (null, false, false),
    ];
    for (final (size, inVorratInMl, per100Ml) in table) {
      test('size $size, Vorrat in ml $inVorratInMl: '
          '${per100Ml ? 'per 100 ml' : 'per 100 g'}', () {
        final row = _brands(
          [hit('Milch', brand: 'Weihenstephan', size: size)],
          query: 'Milch',
          milliliterFoods: inVorratInMl
              ? {productSearchFoodKey('Milch', 'Weihenstephan')}
              : const {},
        ).single;
        expect(row.per100Ml, per100Ml);
      });
    }

    test(
      'the Vorrat holds the food in ml: the foods that count per 100 ml',
      () {
        final foods = productSearchMilliliterFoods([
          vorratFood('Milch', unit: InventoryAmountUnit.milliliter, left: 600),
          vorratFood('Mehl'),
        ]);
        expect(foods, {productSearchFoodKey('Milch', null)});
      },
    );
  });

  group('the rows of the own packs (K14 to K16)', () {
    test('the row has the name, the stock and the packs', () {
      final rows = productSearchOwnRows([
        vorratFood('Haferflocken', brand: 'Crownfield', left: 450),
      ], 'Haferflocken');
      final row = rows.single;
      expect(row.name, 'Crownfield');
      expect(row.stock?.amount, 450);
      expect(row.packs, hasLength(1));
      expect(row.per100Ml, isFalse);
    });

    test('a drink in the Vorrat counts per 100 ml', () {
      final row = productSearchOwnRows([
        vorratFood('Milch', unit: InventoryAmountUnit.milliliter, left: 600),
      ], 'Milch').single;
      expect(row.per100Ml, isTrue);
      expect(row.stock?.unit, InventoryAmountUnit.milliliter);
    });
  });

  group('the rows of "Zuletzt" (K12, K16)', () {
    test('a recent food in the Vorrat shows what is left, one that is not '
        'shows nothing', () {
      final skyr = vorratFood('Skyr', left: 350, manual: true, id: 'skyr');
      final rows = productSearchRecentRows(
        [skyr, vorratFood('Quark', left: 0, initial: 500, id: 'quark')],
        [skyr, vorratFood('Quark', left: 0, initial: 500, id: 'quark')],
      );
      expect(rows[0].stock?.amount, 350);
      expect(rows[1].stock, isNull);
    });

    test('packs of another unit do not add to the stock of the unit shown', () {
      final recent = vorratFood('Skyr', left: 300, id: 'a');
      final rows = productSearchRecentRows(
        [recent],
        [
          recent,
          vorratFood(
            'Skyr',
            unit: InventoryAmountUnit.milliliter,
            left: 900,
            id: 'b',
          ),
        ],
      );
      expect(rows.single.stock?.amount, 300);
    });

    test('no package size but held in ml: per 100 ml', () {
      final recent = vorratFood('Milch', left: 0, initial: 600, id: 'milk');
      final rows = productSearchRecentRows(
        [recent],
        [
          vorratFood(
            'Milch',
            unit: InventoryAmountUnit.milliliter,
            left: 600,
            id: 'vorrat',
          ),
        ],
      );
      expect(rows.single.per100Ml, isTrue);
    });
  });
}
