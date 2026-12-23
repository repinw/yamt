// `keyOf` finds the collected food of a row (also for a brand hit that is an
// own pack, S37), and `stockPacks` finds the Vorrat packs of a row (K23).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/application/'
    'inventory_same_food_service.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_row.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_rows.dart';
import 'package:yamt/features/product_search_hub/domain/collected_amount.dart';
import 'package:yamt/features/product_search_hub/domain/collected_food.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'collected_food_builders.dart';
import 'package:yamt/features/product_search_hub/presentation/controllers/'
    'product_search_collection_controller.dart';

import '../../acceptance/search_hub_scenario.dart';

const _code = '4000000000017';

ProductSearchRow _hitRow(String name, {String? brand, String code = _code}) =>
    productSearchBrandRows(
      [hit(name, brand: brand, code: code, nutrition: fullLabel(63))],
      query: name,
      milliliterFoods: const {},
    ).single;

InventoryItem _skyr({String? barcode = _code}) =>
    vorratFood('Skyr', barcode: barcode);

CollectedFood _stockFood(String key, List<InventoryItem> packs) =>
    collectedStockFood(
      key,
      packs,
      const CollectedMeasure(150, InventoryAmountUnit.gram),
    );

/// A service whose read of the Vorrat throws, or answers [packs].
class _Service extends Fake implements InventorySameFoodService {
  new(this.packs, {this.fails = false});

  final List<InventoryItem> packs;
  final bool fails;
  final asked = <String?>[];

  @override
  Future<List<InventoryItem>> loadPacksWithBarcode(String? barcode) async {
    asked.add(barcode);
    if (fails) throw StateError('Vorrat cannot be read');
    return packs;
  }
}

ProviderContainer _container({_Service? service}) {
  final container = ProviderContainer(
    overrides: [
      if (service != null)
        inventorySameFoodServiceProvider.overrideWithValue(service),
    ],
  );
  addTearDown(container.dispose);
  container.listen(productSearchCollectionControllerProvider, (_, _) {});
  return container;
}

void main() {
  group('ProductSearchCollection.keyOf', () {
    test('a row of the food collected is found by the food key of the row', () {
      final row = _hitRow('Apfel', brand: 'Vergro');
      final food = _stockFood(row.foodKey, [_skyr(barcode: null)]);
      final collection = ProductSearchCollection(foods: [food]);

      expect(collection.keyOf(row), row.foodKey);
    });

    test('a row of a food that is not collected has no key', () {
      final collection = ProductSearchCollection(
        foods: [
          _stockFood('skyr|', [_skyr()]),
        ],
      );

      expect(
        collection.keyOf(
          _hitRow('Apfel', brand: 'Vergro', code: '4000000000024'),
        ),
        isNull,
      );
    });

    test('a brand hit whose barcode lies in the collected own pack is found '
        'by that pack (S37)', () {
      final pack = _skyr();
      final collection = ProductSearchCollection(
        foods: [
          _stockFood('skyr|', [pack]),
        ],
      );

      expect(
        collection.keyOf(_hitRow('Skyr Natur', brand: 'Milbona')),
        'skyr|',
      );
    });

    test('a brand hit with another barcode is not found by the pack', () {
      final collection = ProductSearchCollection(
        foods: [
          _stockFood('skyr|', [_skyr()]),
        ],
      );

      expect(
        collection.keyOf(
          _hitRow('Skyr Natur', brand: 'Milbona', code: '4000000000024'),
        ),
        isNull,
      );
    });
  });

  group('ProductSearchCollectionController.stockPacks', () {
    test('a row that is an own pack gives its packs without reading the '
        'Vorrat', () async {
      final service = _Service(const []);
      final container = _container(service: service);
      final pack = _skyr();
      final row = productSearchOwnRows([pack], 'Skyr').single;

      final packs = await container
          .read(productSearchCollectionControllerProvider.notifier)
          .stockPacks(row);

      expect(packs.map((p) => p.id), [pack.id]);
      expect(service.asked, isEmpty);
    });

    test('a brand hit gives the packs with its barcode', () async {
      final pack = _skyr();
      final service = _Service([pack]);
      final container = _container(service: service);

      final packs = await container
          .read(productSearchCollectionControllerProvider.notifier)
          .stockPacks(_hitRow('Skyr Natur', brand: 'Milbona'));

      expect(packs.map((p) => p.id), [pack.id]);
      expect(service.asked, [_code]);
    });

    test('a Vorrat that cannot be read holds none of the hit, and the plus '
        'does not throw', () async {
      final service = _Service(const [], fails: true);
      final container = _container(service: service);

      final packs = await container
          .read(productSearchCollectionControllerProvider.notifier)
          .stockPacks(_hitRow('Skyr Natur', brand: 'Milbona'));

      expect(packs, isEmpty);
      expect(service.asked, [_code]);
    });
  });
}
