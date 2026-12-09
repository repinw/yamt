import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_add_hits.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_catalog.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion.dart';

ShoppingListItem _item(
  String name, {
  bool isFavorite = false,
  bool isArchived = false,
  bool isDone = false,
}) => ShoppingListItem(
  id: name,
  name: name,
  normalizedName: name.toLowerCase(),
  normalizedBrand: '',
  quantity: isArchived ? 0 : 1,
  estimatedUnitPrice: 0,
  isFavorite: isFavorite,
  isArchived: isArchived,
  isDone: isDone,
);

List<String> _names(List<ShoppingAddHit> hits) => [
  for (final hit in hits) hit.name,
];

void main() {
  test('an empty query offers the saved products that are not to buy and the '
      'suggestions', () {
    final hits = shoppingAddHits(
      '',
      items: [
        _item('Bread', isFavorite: true, isArchived: true),
        _item('Milk', isFavorite: true),
        _item('Eggs', isFavorite: true, isDone: true),
        _item('Salt'),
      ],
      suggestions: const [ShoppingSuggestion(name: 'Butter', purchaseCount: 3)],
    );

    expect(_names(hits), ['Bread', 'Eggs', 'Butter']);
    expect(hits.first.source, ShoppingAddHitSource.saved);
  });

  test('a suggestion keeps the Vorrat item it comes from', () {
    const link = (itemId: 'v1', imageUrl: 'https://x.test/m.jpg');
    final hits = shoppingAddHits(
      'pete',
      items: const [],
      suggestions: const [
        ShoppingSuggestion(name: 'Petersilie', stock: link),
        ShoppingSuggestion(name: 'Petersilienwurzel'),
      ],
    );

    expect(hits.first.stock, link);
    expect(hits.last.stock, isNull);
  });

  test('a suggestion keeps the planned meal it is for', () {
    final dinner = (day: DateTime(2026, 11, 17), mealType: MealType.dinner);
    final hits = shoppingAddHits(
      'pete',
      items: const [],
      suggestions: [ShoppingSuggestion(name: 'Petersilie', plannedFor: dinner)],
    );

    expect(hits.single.plannedFor, dinner);
  });

  test('a query matches at the start of a word, the name start first, '
      'shorter names first', () {
    final hits = shoppingAddHits(
      ' mi',
      items: [_item('Hafermilch', isFavorite: true, isArchived: true)],
      suggestions: const [
        ShoppingSuggestion(name: 'Mini Mix Nesquick', isOutOfStock: true),
        ShoppingSuggestion(name: 'Minze', isLowStock: true),
        ShoppingSuggestion(name: 'Miso', purchaseCount: 4),
        ShoppingSuggestion(name: 'Yunmi Nuggets', purchaseCount: 2),
        ShoppingSuggestion(name: 'Paprika mix', purchaseCount: 2),
      ],
    );

    expect(_names(hits), ['Miso', 'Minze', 'Mini Mix Nesquick', 'Paprika mix']);
    expect(hits.first.source, ShoppingAddHitSource.purchased);
    expect(hits.first.purchaseCount, 4);
  });

  test('from three letters a query also matches inside a word, saved '
      'products first', () {
    final hits = shoppingAddHits(
      'milch',
      items: [_item('Hafermilch', isFavorite: true, isArchived: true)],
      suggestions: const [
        ShoppingSuggestion(name: 'Vollmilch', isOutOfStock: true),
        ShoppingSuggestion(name: 'Milchreis', purchaseCount: 2),
      ],
    );

    expect(_names(hits), ['Milchreis', 'Hafermilch', 'Vollmilch']);
    expect(hits[1].source, ShoppingAddHitSource.saved);
  });

  test('a typo of four letters or more still finds the product, a short '
      'one finds nothing', () {
    List<String> hitsFor(String query) => _names(
      shoppingAddHits(
        query,
        items: const [],
        suggestions: const [],
        catalog: shoppingCatalogIn('de'),
      ),
    );

    expect(hitsFor('Mlich'), contains('Milch'));
    expect(hitsFor('Joghrut'), contains('Joghurt'));
    // A typo in the start of a longer name, while still typing.
    expect(hitsFor('Banna'), contains('Bananen'));
    expect(hitsFor('Mlc'), isEmpty);
    expect(hitsFor('Glühlampe'), isEmpty);
  });

  test('a product that is to buy is not offered, a saved one wins over its '
      'suggestion', () {
    final hits = shoppingAddHits(
      'm',
      items: [_item('Milk'), _item('Miso', isFavorite: true, isArchived: true)],
      suggestions: const [
        ShoppingSuggestion(name: 'milk', isOutOfStock: true),
        ShoppingSuggestion(name: 'Miso', isOutOfStock: true),
      ],
    );

    expect(_names(hits), ['Miso']);
    expect(hits.single.source, ShoppingAddHitSource.saved);
  });

  test('brands tell two products with one name apart', () {
    final hits = shoppingAddHits(
      'milk',
      items: const [],
      suggestions: const [
        ShoppingSuggestion(name: 'Milk', brand: 'Farm', isLowStock: true),
        ShoppingSuggestion(name: 'Milk', brand: 'Alp', isLowStock: true),
      ],
    );

    expect([for (final hit in hits) hit.brand], ['Farm', 'Alp']);
  });

  test('an entry to buy without a brand keeps every brand of its name out', () {
    final hits = shoppingAddHits(
      'milk',
      items: [_item('Milk')],
      suggestions: const [
        ShoppingSuggestion(name: 'Milk', brand: 'Farm', isLowStock: true),
      ],
    );

    expect(hits, isEmpty);
  });

  test('a saved product named as typed is offered beside the branded one', () {
    final hits = shoppingAddHits(
      'Milk ',
      items: [_item('milk', isFavorite: true, isArchived: true)],
      suggestions: const [
        ShoppingSuggestion(name: 'Milk', brand: 'Farm', isLowStock: true),
      ],
    );

    expect([for (final hit in hits) hit.brand], [null, 'Farm']);
  });

  group('catalog search rules (K27, K56)', () {
    List<String> hitsFor(
      String query, {
      List<ShoppingSuggestion> suggestions = const [],
    }) => _names(
      shoppingAddHits(
        query,
        items: const [],
        suggestions: suggestions,
        catalog: shoppingCatalogIn('de'),
      ),
    );

    test('two typed letters match word starts only, three also inside', () {
      expect(hitsFor('an'), isNot(contains('Bananen')));
      expect(hitsFor('ana'), contains('Bananen'));
    });

    test('a word start stands before an inside-word hit', () {
      final hits = hitsFor('ana');

      expect(hits.indexOf('Ananas'), lessThan(hits.indexOf('Bananen')));
    });

    test('the catalog hit leads branded products for "mi"', () {
      final hits = hitsFor(
        'mi',
        suggestions: const [
          ShoppingSuggestion(name: 'Nesquick Mix', isOutOfStock: true),
        ],
      );

      expect(hits.indexOf('Milch'), isNonNegative);
      expect(hits.indexOf('Milch'), lessThan(hits.indexOf('Nesquick Mix')));
    });

    test('an exact hit stands first, a typo hit after it', () {
      final hits = hitsFor('Salz');

      expect(hits.first, 'Salz');
      expect(hits, contains('Salat'));
      expect(hits.indexOf('Salz'), lessThan(hits.indexOf('Salat')));
    });

    test('exact hits come before typo hits', () {
      final hits = shoppingAddHits(
        'Mlich',
        items: const [],
        suggestions: const [],
        catalog: shoppingCatalogIn('de'),
      );

      expect(hits.first.name, 'Milch');
    });

    test('typos: one per word is forgiven, two are not', () {
      expect(hitsFor('Banna'), contains('Bananen'));
      expect(hitsFor('Bonone'), isNot(contains('Bananen')));
      expect(hitsFor('Gehakte Tomatn'), contains('Gehackte Tomaten'));
      expect(hitsFor('Mlich'), contains('Milch'));
    });

    test('a catalog name that a suggestion has too is offered once', () {
      final hits = hitsFor(
        'skyr',
        suggestions: const [
          ShoppingSuggestion(name: 'Skyr', isOutOfStock: true),
        ],
      );

      expect(hits.where((name) => name == 'Skyr'), hasLength(1));
    });

    test('at most six catalog products are offered for one query', () {
      final hits = shoppingAddHits(
        'e',
        items: const [],
        suggestions: const [],
        catalog: shoppingCatalogIn('de'),
      );

      expect(
        hits.where((hit) => hit.source == ShoppingAddHitSource.catalog),
        hasLength(shoppingAddCatalogHitLimit),
      );
    });
  });
}
