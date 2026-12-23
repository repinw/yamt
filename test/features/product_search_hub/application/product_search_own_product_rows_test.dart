// K51: under a searched code a hit with other values is marked as a product of
// its own; for typed words nothing is marked. `keyOf` and `stockPacks` of the
// collection follow the mark.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/application/'
    'inventory_same_food_service.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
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

import '../acceptance/search_hub_scenario.dart';
import '../support/fake_search_vorrat.dart';

const _code = '4012345678901';

OffProductSearchResult _cola(double kcal) => hit(
  'Cola Zero',
  brand: 'Coca',
  code: _code,
  nutrition: label(kcal: kcal, fat: 0, carbs: 11, protein: 0),
);

List<ProductSearchRow> _brandRows(
  List<OffProductSearchResult> hits,
  String query,
) => productSearchBrandRows(hits, query: query, milliliterFoods: const {});

/// What the page shows under [query]: the own rows, then the hits that remain.
List<ProductSearchRow> _shown(
  List<OffProductSearchResult> hits,
  List<InventoryItem> vorrat,
  String query,
) {
  final brands = _brandRows(hits, query);
  final own = productSearchOwnRows(vorrat, query, brandRows: brands);
  final isCode = query == _code;
  return [
    ...own,
    ...productSearchWithoutOwnPacks(brands, own, isBarcode: isCode),
  ];
}

InventoryItem _pack(double kcal) => vorratFood(
  'Cola Zero',
  brand: 'Coca',
  barcode: _code,
  nutrition: label(kcal: kcal, fat: 0, carbs: 11, protein: 0),
);

class _Service extends Fake implements InventorySameFoodService {
  final asked = <String?>[];

  @override
  Future<List<InventoryItem>> loadPacksWithBarcode(String? barcode) async {
    asked.add(barcode);
    return [_pack(42)];
  }
}

void main() {
  group('productSearchWithoutOwnPacks marks a product of its own (K51)', () {
    test('under a code, a hit with other values than the own pack is '
        'marked and stands below it', () {
      final rows = _shown([_cola(45)], [_pack(42)], _code);

      expect(rows, hasLength(2));
      expect(rows[0].source, isA<ProductSearchOwnPackSource>());
      expect(rows[1].ownProductKey, isNotNull);
      expect(rows[1].stockBarcode, isNull, reason: 'not the own pack');
    });

    test('under a code, a hit with the same values as the own pack is not '
        'shown again', () {
      final rows = _shown([_cola(42)], [_pack(42)], _code);

      expect(rows, hasLength(1));
      expect(rows.single.source, isA<ProductSearchOwnPackSource>());
    });

    test('without an own pack, the second hit of one name and brand with '
        'other values is marked, the first is not, and the keys differ', () {
      final rows = _shown([_cola(42), _cola(45)], const [], _code);

      expect(rows, hasLength(2));
      expect(rows[0].ownProductKey, isNull);
      expect(rows[1].ownProductKey, isNotNull);
      expect(rows[1].foodKey, isNot(rows[0].foodKey));
    });

    test('for typed words no hit is marked, and a hit with the barcode of '
        'the own pack stays hidden (S33)', () {
      final typed = _shown([_cola(45)], const [], 'Cola');
      expect(typed.single.ownProductKey, isNull);
      expect(typed.single.stockBarcode, _code);

      final withPack = _shown([_cola(45)], [_pack(42)], 'Cola');
      expect(withPack, hasLength(1));
      expect(withPack.single.source, isA<ProductSearchOwnPackSource>());
    });
  });

  group('the collection follows the mark (K51)', () {
    final marked = _shown([_cola(45)], [_pack(42)], _code)[1];
    final unmarked = _brandRows([_cola(45)], 'Cola').single;

    CollectedFood food(String key, List<InventoryItem> packs) =>
        collectedStockFood(
          key,
          packs,
          const CollectedMeasure(150, InventoryAmountUnit.gram),
        );

    test('keyOf: the own pack collected does not tick the marked hit', () {
      final collection = ProductSearchCollection(
        foods: [
          food('cola zero|coca', [_pack(42)]),
        ],
      );

      expect(collection.keyOf(marked), isNull);
      expect(
        collection.keyOf(unmarked),
        'cola zero|coca',
        reason: 'an unmarked hit with the barcode is the own pack (S37)',
      );
    });

    test('keyOf: the marked hit is found by its own key', () {
      final collection = ProductSearchCollection(
        foods: [
          food('cola zero|coca', [_pack(42)]),
          food(marked.foodKey, [_pack(45)]),
        ],
      );

      expect(collection.keyOf(marked), marked.foodKey);
    });

    test(
      'stockPacks: a marked hit has none and does not read the Vorrat',
      () async {
        final service = _Service();
        final container = ProviderContainer(
          overrides: [
            inventorySameFoodServiceProvider.overrideWithValue(service),
          ],
        );
        addTearDown(container.dispose);
        container.listen(productSearchCollectionControllerProvider, (_, _) {});
        final controller = container.read(
          productSearchCollectionControllerProvider.notifier,
        );

        expect(await controller.stockPacks(marked), isEmpty);
        expect(service.asked, isEmpty);
        expect(await controller.stockPacks(unmarked), isNotEmpty);
        expect(service.asked, [_code]);
      },
    );
  });
}
