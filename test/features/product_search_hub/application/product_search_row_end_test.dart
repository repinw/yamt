import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/application/product_search_row.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_row_end.dart';
import 'package:yamt/features/product_search_hub/domain/collected_amount.dart';
import 'package:yamt/features/product_search_hub/domain/collected_stock.dart';

import '../acceptance/search_hub_scenario.dart';

ProductSearchRow _own(InventoryItem pack, {bool nutrition = true}) =>
    ProductSearchRow(
      id: pack.id,
      foodKey: pack.name,
      source: ProductSearchOwnPackSource([pack]),
      name: pack.name,
      per100Ml: false,
      nutrition: nutrition ? fullLabel(58) : null,
    );

ProductSearchRow _hit(String? size, {bool nutrition = true}) {
  final result = hit('Skyr', brand: 'Milbona', size: size);
  return ProductSearchRow(
    id: 'hit',
    foodKey: 'skyr',
    source: ProductSearchHitSource(result),
    name: 'Milbona',
    per100Ml: false,
    nutrition: nutrition ? fullLabel(63) : null,
    size: size == null
        ? null
        : (
            count: null,
            value: 500,
            symbol: 'g',
            unit: InventoryAmountUnit.gram,
          ),
  );
}

(double, InventoryAmountUnit)? _amount(ProductSearchRowEnd? end) =>
    end is ProductSearchAmountEnd ? (end.value, end.unit) : null;

void main() {
  group('K50: the right end in the diary is what the plus takes (K23)', () {
    // (serving, left, shown)
    final table = <String, (double?, int, double)>{
      'serving 150 g, 500 g left': (150, 500, 150),
      'serving 150 g, 100 g left, at most what is left': (150, 100, 100),
      'no serving, 60 g left': (null, 60, 60),
    };
    for (final entry in table.entries) {
      test(entry.key, () {
        final (serving, left, shown) = entry.value;
        final end = productSearchRowEnd(
          _own(vorratFood('Skyr', left: left, initial: 500, serving: serving)),
          isDiary: true,
          offersPlus: true,
          vorrat: const [],
        );

        expect(_amount(end), (shown, InventoryAmountUnit.gram));
      });
    }
  });

  group('K50, K33: the right end in the Vorrat is one pack', () {
    test('an own pack of 500 g shows its size', () {
      final end = productSearchRowEnd(
        _own(vorratFood('Skyr', left: 300, initial: 500, weight: '500 g')),
        isDiary: false,
        offersPlus: true,
        vorrat: const [],
      );

      expect(end, isA<ProductSearchSizeEnd>());
      expect((end! as ProductSearchSizeEnd).size.value, 500);
    });

    test('a brand hit of 500 g shows its size', () {
      final end = productSearchPackEnd(_hit('500 g'));

      expect((end! as ProductSearchSizeEnd).size.symbol, 'g');
    });

    test('a hit with "1pcs" and no weight shows nothing (K33)', () {
      final result = hit('Lasagne', brand: 'Betty Bossi', size: '1pcs');
      final row = ProductSearchRow(
        id: 'lasagne',
        foodKey: 'lasagne',
        source: ProductSearchHitSource(result),
        name: 'Betty Bossi',
        per100Ml: false,
        nutrition: fullLabel(150),
      );

      expect(productSearchPackEnd(row), isNull);
    });
  });

  group('K19, K62: rows that lack a value or are typed', () {
    test('without a plus a known size shows (Beleg, Kombinieren)', () {
      final end = productSearchRowEnd(
        _hit('500 g'),
        isDiary: false,
        offersPlus: false,
        vorrat: const [],
      );

      expect(end, isA<ProductSearchSizeEnd>());
    });

    test('a row with a missing value shows nothing where a plus stands', () {
      final end = productSearchRowEnd(
        _own(vorratFood('Skyr', weight: '500 g'), nutrition: false),
        isDiary: false,
        offersPlus: true,
        vorrat: const [],
      );

      expect(end, isNull);
    });

    test('a typed amount is what the row shows, and is marked typed', () {
      final row = ProductSearchRow(
        id: 'typed',
        foodKey: 'apfel',
        source: ProductSearchOwnPackSource([vorratFood('Apfel')]),
        name: 'Apfel',
        per100Ml: false,
        nutrition: fullLabel(58),
        typedTake: const CollectedMeasure(200, InventoryAmountUnit.gram),
        typedView: (
          forAmount: const CollectedMeasure(200, InventoryAmountUnit.gram),
          saysBasis: false,
        ),
      );
      final end = productSearchRowEnd(
        row,
        isDiary: true,
        offersPlus: true,
        vorrat: const [],
      );

      expect(_amount(end), (200, InventoryAmountUnit.gram));
      expect((end! as ProductSearchAmountEnd).isTyped, isTrue);
    });

    test('a unit that does not fit a typed amount says "je 100 ml"', () {
      final row = ProductSearchRow(
        id: 'milch',
        foodKey: 'milch',
        source: ProductSearchOwnPackSource([vorratFood('Milch')]),
        name: 'Milch',
        per100Ml: true,
        nutrition: fullLabel(64),
        typedView: (forAmount: null, saysBasis: true),
      );
      final end = productSearchRowEnd(
        row,
        isDiary: true,
        offersPlus: true,
        vorrat: const [],
      );

      expect((end! as ProductSearchBasisEnd).per100Ml, isTrue);
    });
  });

  group('K50 (Review 2026-12-24): a brand hit without a barcode', () {
    ProductSearchRow noCode() {
      final row = _hit('500 g');
      return ProductSearchRow(
        id: 'no-code',
        foodKey: 'skyr',
        source: ProductSearchHitSource(
          hit('Skyr', brand: 'Milbona', size: '500 g', code: ''),
        ),
        name: 'Milbona',
        per100Ml: false,
        nutrition: fullLabel(63),
        size: row.size,
      );
    }

    test('Vorrat: the plus opens the form, so nothing stands at the end', () {
      final end = productSearchRowEnd(
        noCode(),
        isDiary: false,
        offersPlus: true,
        vorrat: const [],
      );

      expect(end, isNull);
    });

    test('with a barcode the Vorrat shows its size', () {
      final end = productSearchRowEnd(
        _hit('500 g'),
        isDiary: false,
        offersPlus: true,
        vorrat: const [],
      );

      expect((end! as ProductSearchSizeEnd).size.value, 500);
    });

    test('Beleg, Kombinieren, "Produkt ersetzen" have no plus: 500 g', () {
      final end = productSearchRowEnd(
        noCode(),
        isDiary: false,
        offersPlus: false,
        vorrat: const [],
      );

      expect((end! as ProductSearchSizeEnd).size.value, 500);
    });
  });

  group('K50, K62 (Review 2026-12-24): a typed amount, no package size', () {
    // The values stay per 100 under "je 100 g/ml"; the plus takes the typed
    // amount, and the end says it.
    const typed = (forAmount: null, saysBasis: false);

    test('an own pack without a size: the typed 200 g', () {
      final row = ProductSearchRow(
        id: 'skyr',
        foodKey: 'skyr',
        source: ProductSearchOwnPackSource([vorratFood('Skyr')]),
        name: 'Skyr',
        per100Ml: false,
        nutrition: fullLabel(63),
        typedTake: const CollectedMeasure(200, InventoryAmountUnit.gram),
        typedView: typed,
      );
      final end = productSearchRowEnd(
        row,
        isDiary: false,
        offersPlus: true,
        vorrat: const [],
      );

      expect(_amount(end), (200, InventoryAmountUnit.gram));
    });

    test('a brand hit per 100 ml without a size: the typed 500 ml', () {
      final row = ProductSearchRow(
        id: 'oel',
        foodKey: 'olivenöl',
        source: ProductSearchHitSource(hit('Olivenöl', brand: 'Bertolli')),
        name: 'Bertolli',
        per100Ml: true,
        nutrition: fullLabel(828),
        typedTake: const CollectedMeasure(500, InventoryAmountUnit.milliliter),
        typedView: typed,
      );
      final end = productSearchRowEnd(
        row,
        isDiary: false,
        offersPlus: true,
        vorrat: const [],
      );

      expect(_amount(end), (500, InventoryAmountUnit.milliliter));
    });

    test('a brand hit per 100 ml with 750 ml: its size, not the typed 500', () {
      final result = hit('Olivenöl', brand: 'Filippo', size: '750 ml');
      final row = ProductSearchRow(
        id: 'oel750',
        foodKey: 'olivenöl',
        source: ProductSearchHitSource(result),
        name: 'Filippo',
        per100Ml: true,
        nutrition: fullLabel(828),
        size: (
          count: null,
          value: 750,
          symbol: 'ml',
          unit: InventoryAmountUnit.milliliter,
        ),
        typedTake: const CollectedMeasure(500, InventoryAmountUnit.milliliter),
        typedView: typed,
      );
      final end = productSearchRowEnd(
        row,
        isDiary: false,
        offersPlus: true,
        vorrat: const [],
      );

      expect((end! as ProductSearchSizeEnd).size.value, 750);
    });
  });

  group('K24: whole pieces eaten of a pack', () {
    final eggs = vorratFood(
      'Eier',
      left: 9,
      initial: 10,
      unit: InventoryAmountUnit.piece,
      serving: 55,
    );

    test('55 g and 110 g are 1 and 2 pieces', () {
      expect(collectedEatenPieces([eggs], 55), 1);
      expect(collectedEatenPieces([eggs], 110), 2);
    });

    test('60 g are no whole number of pieces', () {
      expect(collectedEatenPieces([eggs], 60), isNull);
    });

    test('a pack counted in grams has no pieces', () {
      expect(collectedEatenPieces([vorratFood('Mehl')], 100), isNull);
    });
  });
}
