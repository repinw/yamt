// The rows of the generic foods of one server answer (K14, K17, S23): at most
// three, in the order of the server, named by the row rules, and the food the
// brand hits are ordered around (K20).
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/generic_food.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_generic_rows.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_rows.dart';

import '../acceptance/generic_scenario.dart';

List<String> _names(List<ProductSearchRow> rows) => [
  for (final row in rows) row.name!,
];

void main() {
  group('productSearchGenericRows', () {
    test('an empty answer makes no row', () {
      expect(productSearchGenericRows(const []), isEmpty);
    });

    test('at most three rows, the first three of the server', () async {
      final rows = productSearchGenericRows(
        await foodsOf([
          serverBrot,
          serverToastbrot,
          serverFiller('Vollkornbrot'),
          serverFiller('Roggenbrot'),
          serverFiller('Knäckebrot'),
        ]),
      );

      expect(_names(rows), ['Brot', 'Toastbrot', 'Vollkornbrot']);
    });

    test(
      'a name stands alone when no other food of the answer has it',
      () async {
        final rows = productSearchGenericRows(await foodsOf([serverApfel]));

        expect(_names(rows), ['Apfel']);
      },
    );

    test(
      'different names show without their addition: Brot, Toastbrot',
      () async {
        final rows = productSearchGenericRows(
          await foodsOf([serverBrot, serverToastbrot]),
        );

        expect(_names(rows), ['Brot', 'Toastbrot']);
      },
    );

    test('two foods of one name show with their additions', () async {
      final rows = productSearchGenericRows(
        await foodsOf([serverReisGekocht, serverReisRoh]),
      );

      expect(_names(rows), ['Reis, gekocht', 'Reis, roh']);
    });

    test('Milch with two additions shows both', () async {
      final rows = productSearchGenericRows(
        await foodsOf([serverMilch, serverMilchFettarm]),
      );

      expect(_names(rows), ['Milch, 3,5 % Fett', 'Milch, fettarm, 1,5 % Fett']);
    });

    test('only the first row names its basis ("je 100 g")', () async {
      final rows = productSearchGenericRows(
        await foodsOf([serverReisGekocht, serverReisRoh]),
      );

      expect(
        [
          for (final row in rows)
            (row.source as ProductSearchGenericSource).namesBasis,
        ],
        [true, false],
      );
    });

    test('a drink is counted per 100 ml, a food per 100 g', () async {
      final rows = productSearchGenericRows(
        await foodsOf([serverMilch, serverApfel]),
      );

      expect([for (final row in rows) row.per100Ml], [true, false]);
    });

    test('the row carries the values of its food', () async {
      final foods = await foodsOf([serverApfel]);
      final row = productSearchGenericRows(foods).single;

      expect(row.nutrition, foods.single.nutrition);
      expect(row.genericFood?.id, 'apfel');
    });

    test('each row has an id and a key of its own', () async {
      final rows = productSearchGenericRows(
        await foodsOf([serverReisGekocht, serverReisRoh]),
      );

      expect({for (final row in rows) row.id}, hasLength(2));
      expect({for (final row in rows) row.foodKey}, hasLength(2));
    });
  });

  group('productSearchOrderFood (K20)', () {
    test('the first food gives the kcal and the unit', () async {
      final foods = await foodsOf([serverMilch, serverApfel]);

      expect(productSearchOrderFood(foods), (kcal: 62.0, per100Ml: true));
    });

    test('a food per 100 g is not a drink', () async {
      final foods = await foodsOf([serverBrot]);

      expect(productSearchOrderFood(foods), (kcal: 207.0, per100Ml: false));
    });

    test('no food, no order', () {
      expect(productSearchOrderFood(const <GenericFood>[]), isNull);
    });

    test('a first food without kcal gives no order', () async {
      final food = (await foodsOf([serverApfel])).single;
      final withoutKcal = GenericFood(
        id: food.id,
        name: food.name,
        note: food.note,
        icon: food.icon,
        unit: InventoryAmountUnit.gram,
        nutrition: food.nutrition.copyWith(per100Kcal: null),
        portions: food.portions,
      );

      expect(productSearchOrderFood([withoutKcal]), isNull);
    });
  });
}
