import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/domain/'
    'product_search_rules.dart';

import '../acceptance/search_hub_scenario.dart';

List<String> _names(List<ProductSearchOwnPack> packs) => [
  for (final pack in packs) pack.packs.first.name,
];

void main() {
  group('package sizes (K18)', () {
    // (from the source, value, symbol); null: nothing is shown
    final table = <String?, (double, String)?>{
      '500g': (500, 'g'),
      '500 g': (500, 'g'),
      '0380 g': (380, 'g'),
      '1000 g': (1000, 'g'),
      '1 kg': (1, 'kg'),
      '0.2 l': (0.2, 'l'),
      '1pcs': null,
      '': null,
      null: null,
    };
    for (final entry in table.entries) {
      test('"${entry.key}"', () {
        final size = parseProductSearchPackageSize(entry.key);
        final expected = entry.value;
        if (expected == null) {
          expect(size, isNull);
        } else {
          expect(size?.value, expected.$1);
          expect(size?.symbol, expected.$2);
        }
      });
    }

    test('a multipack counts its packs, a size in ml is a drink', () {
      final size = parseProductSearchPackageSize('6 x 1,5 l')!;
      expect(size.count, 6);
      expect(size.value, 1.5);
      expect(size.unit, InventoryAmountUnit.milliliter);
    });
  });

  group('the name of an own pack (K15)', () {
    // (name, brand, typed, shown)
    final table = <(String, String?, String, String)>[
      ('Haferflocken', 'Crownfield', 'Haferflocken', 'Crownfield'),
      ('Bauernbrot', null, 'Brot', 'Bauernbrot'),
      ('Brot', null, 'brot', 'Brot'),
      ('Brot', 'Harry', 'BROT', 'Harry'),
      ('Bauernbrot', 'Harry', 'Brot', 'Bauernbrot'),
    ];
    for (final (name, brand, typed, shown) in table) {
      test('"$name", brand $brand, typed "$typed": "$shown"', () {
        expect(
          productSearchOwnPackName(name: name, brand: brand, query: typed),
          shown,
        );
      });
    }
  });

  group('the name of a brand hit (K17)', () {
    // (typed, name, brand, shown); null reads "Ohne Marke"
    final table = <(String, String, String?, String?)>[
      ('Apfel', 'Apfel', 'Vergro', 'Vergro'),
      ('Apfel', 'Apfel', null, null),
      ('Brot', 'Toastbrot', 'Golden Toast', 'Toastbrot Golden Toast'),
      ('Brot', 'Toastbrot', null, 'Toastbrot'),
      ('apfel', 'Apfel', 'Vergro', 'Vergro'),
    ];
    for (final (typed, name, brand, shown) in table) {
      test('typed "$typed", "$name", brand $brand: $shown', () {
        expect(
          productSearchBrandHitName(name: name, brand: brand, query: typed),
          shown,
        );
      });
    }
  });

  test('a food is one food apart from case and spaces (K16)', () {
    expect(
      productSearchFoodKey(' Skyr ', 'Milbona'),
      productSearchFoodKey('skyr', 'MILBONA'),
    );
    expect(
      productSearchFoodKey('Skyr', null),
      isNot(productSearchFoodKey('Skyr', 'Milbona')),
    );
  });

  group('what lies in the Vorrat with something left (K16)', () {
    List<String> stocked(List<InventoryItem> items) => [
      for (final item in productSearchStockedItems(items)) item.id,
    ];

    test('a food with something left counts, a used-up one does not', () {
      expect(
        stocked([
          vorratFood('Skyr', left: 300, id: 'left'),
          vorratFood('Quark', left: 0, initial: 500, id: 'gone'),
        ]),
        ['left'],
      );
    });

    test('a food made only to be eaten is no stock', () {
      expect(
        stocked([
          vorratFood('Skyr', left: 0, neverStocked: true, id: 'eaten'),
          vorratFood('Skyr', left: 300, neverStocked: true, id: 'never'),
        ]),
        isEmpty,
      );
    });

    test('two packs of 500 g, one half eaten: 750 g in one row', () {
      final packs = [
        vorratFood('Skyr', id: 'a'),
        vorratFood('Skyr', left: 250, initial: 500, id: 'b'),
      ];
      final own = productSearchOwnPacks(packs, 'Skyr');
      expect(own, hasLength(1));
      expect(own.single.stock.amount, 750);
      expect(own.single.stock.unit, InventoryAmountUnit.gram);
    });

    test('6 apples counted in pieces: 6 pieces', () {
      final stock = productSearchOwnPacks([
        vorratFood('Apfel', unit: InventoryAmountUnit.piece, left: 6),
      ], 'Apfel').single.stock;
      expect(stock.amount, 6);
      expect(stock.unit, InventoryAmountUnit.piece);
    });
  });

  group('which own packs fit a search (K15)', () {
    test('the name or the brand holds every typed word, apart from case', () {
      final packs = [
        vorratFood('Haferflocken', brand: 'Crownfield', left: 450),
        vorratFood('Skyr', left: 200),
      ];
      expect(_names(productSearchOwnPacks(packs, 'crownfield hafer')), [
        'Haferflocken',
      ]);
      expect(_names(productSearchOwnPacks(packs, 'hafer skyr')), isEmpty);
    });

    test(
      'the pack whose name is the typed word stands first, none is hidden',
      () {
        final packs = [
          vorratFood('Bauernbrot', left: 320),
          vorratFood('Brot', brand: 'Harry', left: 1),
        ];
        expect(_names(productSearchOwnPacks(packs, 'Brot')), [
          'Brot',
          'Bauernbrot',
        ]);
      },
    );

    test('two different packs that fit, none named like the word: both', () {
      final packs = [
        vorratFood('Bauernbrot', left: 320),
        vorratFood('Toastbrot', left: 100),
      ];
      expect(_names(productSearchOwnPacks(packs, 'Brot')), hasLength(2));
    });
  });
}
