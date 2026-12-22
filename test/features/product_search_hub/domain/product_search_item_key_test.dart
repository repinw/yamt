// Which food an item is (productSearchItemKey): the key that ties a row, the
// collection and the check mark together (K22, K29).
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/generic_food_item.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/domain/'
    'inventory_receipt_manual_product_models.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_generic_rows.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'product_search_rules.dart';

import '../acceptance/generic_scenario.dart';
import '../acceptance/search_hub_scenario.dart';

Future<InventoryItem> _picked(Map<String, Object?> server, String name) async =>
    genericFoodResult(
      baseItem: InventoryItem.create(
        id: 'base',
        name: '',
        entryDate: DateTime.utc(2026, 12, 20),
        storeName: 'Manual',
        quantity: 1,
      ),
      food: await genericFoodFromServer(server),
      name: name,
      amount: const GenericFoodMeasure(100),
      action: InventoryReceiptManualProductAction.eatNow,
    ).item;

void main() {
  group('productSearchItemKey', () {
    test('a product is its name and brand, apart from case and spaces', () {
      expect(
        productSearchItemKey(vorratFood(' Skyr ', brand: 'MILBONA')),
        productSearchItemKey(vorratFood('skyr', brand: 'Milbona')),
      );
    });

    test('a product without a brand is another food than one with a brand', () {
      expect(
        productSearchItemKey(vorratFood('Skyr')),
        isNot(productSearchItemKey(vorratFood('Skyr', brand: 'Milbona'))),
      );
    });

    test(
      'a generic food is another food than a brand hit of its name',
      () async {
        expect(
          productSearchItemKey(await _picked(serverApfel, 'Apfel')),
          isNot(productSearchItemKey(vorratFood('Apfel'))),
        );
      },
    );

    test('two generic foods of one name but two ids are two foods', () async {
      expect(
        productSearchItemKey(await _picked(serverReisRoh, 'Reis')),
        isNot(productSearchItemKey(await _picked(serverReisGekocht, 'Reis'))),
      );
    });

    test('a generic food is its id and the name it was picked under', () async {
      expect(
        productSearchItemKey(await _picked(serverReisRoh, 'Reis, roh')),
        isNot(productSearchItemKey(await _picked(serverReisRoh, 'Reis'))),
      );
      expect(
        productSearchItemKey(await _picked(serverReisRoh, 'Reis, Roh ')),
        productSearchItemKey(await _picked(serverReisRoh, 'reis, roh')),
      );
    });

    test('the row of a generic food and the item picked from it share one '
        'key, so its check mark shows', () async {
      final foods = await foodsOf([serverReisGekocht, serverReisRoh]);
      final row = productSearchGenericRows(foods).first;

      expect(
        productSearchItemKey(await _picked(serverReisGekocht, row.name!)),
        row.foodKey,
      );
    });
  });
}
