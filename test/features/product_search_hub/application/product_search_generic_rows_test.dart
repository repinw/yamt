// The order of brand hits below a generic food (K20), the brand hits that an
// own pack hides (K17, S33) and the rows that have a plus (K19).
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/data/off_product_search_repository.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_hit_order.dart';
import 'package:yamt/features/product_search_hub/application/'
    'product_search_rows.dart';

import '../acceptance/search_hub_scenario.dart';
import '../support/fake_search_vorrat.dart';

List<String> _order(
  List<OffProductSearchResult> hits, {
  required String query,
  ProductSearchGenericFood? generic,
  Set<String> milliliterFoods = const {},
}) => [
  for (final hit in productSearchOrderHits(
    hits,
    query: query,
    milliliterFoods: milliliterFoods,
    generic: generic,
  ))
    hit.name + (hit.brand == null ? '' : ' ${hit.brand}'),
];

OffProductSearchResult _hit(
  String name, {
  String? brand,
  double? kcal,
  String? size,
  String? code,
}) => hit(
  name,
  brand: brand,
  size: size,
  code: code,
  nutrition: kcal == null ? null : fullLabel(kcal),
);

const ProductSearchGenericFood _brot = (kcal: 207.0, per100Ml: false);
const ProductSearchGenericFood _apfel = (kcal: 58.0, per100Ml: false);

void main() {
  group('productSearchOrderHits with a generic food (K20)', () {
    test('the five groups stand in order', () {
      final order = _order(
        [
          _hit('Apfel', brand: 'Bio Hof'),
          _hit('Apfel', brand: 'Edeka', kcal: 39, size: '1 l'),
          _hit('Apfel', brand: 'Rauch', kcal: 50, size: '1 l'),
          _hit('Apfel', brand: 'Marks & Spencers', kcal: 591),
          _hit('Apfel', brand: 'Vergro', kcal: 52),
        ],
        query: 'Apfel',
        generic: _apfel,
      );

      expect(order, [
        'Apfel Vergro',
        'Apfel Marks & Spencers',
        'Apfel Rauch',
        'Apfel Edeka',
        'Apfel Bio Hof',
      ]);
    });

    test('a drink as the generic food turns the units around', () {
      final order = _order(
        [
          _hit('Milch', brand: 'A', kcal: 62),
          _hit('Milch', brand: 'B', kcal: 62, size: '1 l'),
        ],
        query: 'Milch',
        generic: (kcal: 62.0, per100Ml: true),
      );

      expect(order, ['Milch B', 'Milch A']);
    });

    for (final (kcal, kept) in [
      (210.0, false),
      (269.0, false),
      (270.0, true),
      (145.0, false),
    ]) {
      test('a hit "Brot" without brand, $kcal kcal, against 207 kcal is '
          '${kept ? 'kept' : 'left out'}', () {
        final order = _order(
          [_hit('Brot', kcal: kcal)],
          query: 'Brot',
          generic: _brot,
        );

        expect(order, kept ? ['Brot'] : isEmpty);
      });
    }

    test('a hit with a brand is never left out, a near name without brand '
        'stays', () {
      final order = _order(
        [
          _hit('Brot', brand: 'Lieken', kcal: 210),
          _hit('Roggenbrot', kcal: 210),
          _hit('Toastbrot', kcal: 261),
        ],
        query: 'Brot',
        generic: _brot,
      );

      expect(order, ['Brot Lieken', 'Roggenbrot', 'Toastbrot']);
    });

    test('Lieken at 145 kcal, 30 % away, stands in group 1', () {
      final order = _order(
        [
          _hit('Brot', kcal: 420),
          _hit('Brot', brand: 'Lieken', kcal: 145),
        ],
        query: 'Brot',
        generic: _brot,
      );

      expect(order, ['Brot Lieken', 'Brot']);
    });

    test('the groups come first, the name only orders inside a group', () {
      final order = _order(
        [
          _hit('Garnelen Knoblauch', kcal: 95),
          _hit('Knoblauch', brand: 'Lidl', kcal: 142),
          _hit('Knoblauch', brand: 'Condy', kcal: 108),
        ],
        query: 'Knoblauch',
        generic: (kcal: 97.0, per100Ml: false),
      );

      expect(order, [
        'Knoblauch Condy',
        'Garnelen Knoblauch',
        'Knoblauch Lidl',
      ]);
    });

    test('a hit without a generic food keeps the order of the search, '
        'the typed name first', () {
      final order = _order(
        [
          _hit('White Tiger Garnelen'),
          _hit('Knoblauch', brand: 'Lidl'),
        ],
        query: 'Knoblauch',
      );

      expect(order, ['Knoblauch Lidl', 'White Tiger Garnelen']);
    });
  });

  group('productSearchWithoutOwnPacks (S33)', () {
    final crownfield = vorratFood(
      'Haferflocken',
      brand: 'Crownfield',
      barcode: '4056489123456',
    );
    final noBarcode = vorratFood('Haferflocken', brand: 'Crownfield');

    List<String> shown(
      List<OffProductSearchResult> hits,
      List<InventoryItem> vorrat,
    ) {
      final own = productSearchOwnRows(vorrat, 'Haferflocken');
      final brands = productSearchBrandRows(
        hits,
        query: 'Haferflocken',
        milliliterFoods: const {},
      );
      return [
        for (final row in productSearchWithoutOwnPacks(brands, own)) row.id,
      ];
    }

    test('a hit with the barcode of the own pack is not shown again', () {
      final hits = [
        _hit('Haferflocken', brand: 'Crownfield', code: '4056489123456'),
      ];

      expect(shown(hits, [crownfield]), isEmpty);
    });

    test('a hit with another barcode stays', () {
      final hits = [
        _hit('Haferflocken', brand: 'Kölln', code: '4000540000108'),
      ];

      expect(shown(hits, [crownfield]), hasLength(1));
    });

    test('an own pack without a barcode hides no hit', () {
      final hits = [
        _hit('Haferflocken', brand: 'Crownfield', code: '4056489123456'),
      ];

      expect(shown(hits, [noBarcode]), hasLength(1));
    });
  });

  group('ProductSearchRow.hasPlusValues (K19)', () {
    bool plus({double? kcal, double? fat, double? carbs, double? protein}) {
      final rows = productSearchBrandRows(
        [
          hit(
            'Skyr',
            nutrition: label(
              kcal: kcal,
              fat: fat,
              carbs: carbs,
              protein: protein,
            ),
          ),
        ],
        query: 'Skyr',
        milliliterFoods: const {},
      );
      return rows.single.hasPlusValues;
    }

    test('all four values known has a plus', () {
      expect(plus(kcal: 60, fat: 1, carbs: 2, protein: 3), isTrue);
    });

    test('fat 0 g with the rest known has a plus', () {
      expect(plus(kcal: 60, fat: 0, carbs: 2, protein: 3), isTrue);
    });

    for (final (name, kcal, fat, carbs, protein) in [
      ('no kcal', null, 1.0, 2.0, 3.0),
      ('no fat', 60.0, null, 2.0, 3.0),
      ('no carbs', 60.0, 1.0, null, 3.0),
      ('no protein', 60.0, 1.0, 2.0, null),
    ]) {
      test('$name has no plus', () {
        expect(
          plus(kcal: kcal, fat: fat, carbs: carbs, protein: protein),
          isFalse,
        );
      });
    }
  });
}
