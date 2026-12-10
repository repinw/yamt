import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/shoppinglist/application/'
    'shopping_list_operations.dart';
import 'package:yamt/features/shoppinglist/application/shopping_suggestions.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_add_hits.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_addition.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_match.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion.dart';

ShoppingProduct _p(String brand) => (name: 'milch', brand: brand);

ShoppingListItem _entry(String? brand) => ShoppingListItem(
  id: 'e-${brand ?? 'none'}',
  name: 'Milch',
  brand: brand,
  normalizedName: 'milch',
  normalizedBrand: brand?.toLowerCase() ?? '',
  quantity: 1,
  estimatedUnitPrice: 0,
);

void main() {
  group('shoppingProductOf', () {
    test('null brand is empty', () {
      expect(shoppingProductOf('Milch', null), (name: 'milch', brand: ''));
    });

    test('whitespace brand is empty', () {
      expect(shoppingProductOf('Milch', '  \t '), (name: 'milch', brand: ''));
    });

    test('trims and lowercases name and brand', () {
      expect(shoppingProductOf('  MILCH ', ' Weihenstephan\n'), (
        name: 'milch',
        brand: 'weihenstephan',
      ));
    });
  });

  group('shoppingEntryMatches', () {
    test('a different name never matches, in every mode', () {
      for (final mode in ShoppingBrandMatch.values) {
        expect(
          shoppingEntryMatches(
            (name: 'brot', brand: 'a'),
            (name: 'milch', brand: 'a'),
            mode,
          ),
          isFalse,
          reason: '$mode',
        );
      }
    });

    // Rows: entry brand, product brand; then exact, eitherBlank,
    // blankEntryCoversAll, anyBrand.
    const table = <(String, String, bool, bool, bool, bool)>[
      ('', '', true, true, true, true),
      ('', 'a', false, true, true, true),
      ('a', '', false, true, false, true),
      ('a', 'a', true, true, true, true),
      ('a', 'b', false, false, false, true),
    ];
    for (final (entry, product, exact, either, covers, any) in table) {
      test('entry "$entry", product "$product"', () {
        bool run(ShoppingBrandMatch m) =>
            shoppingEntryMatches(_p(entry), _p(product), m);
        expect(run(ShoppingBrandMatch.exact), exact, reason: 'exact');
        expect(run(ShoppingBrandMatch.eitherBlank), either, reason: 'either');
        expect(
          run(ShoppingBrandMatch.blankEntryCoversAll),
          covers,
          reason: 'covers',
        );
        expect(run(ShoppingBrandMatch.anyBrand), any, reason: 'any');
      });
    }

    test('blankEntryCoversAll is not symmetric', () {
      const mode = ShoppingBrandMatch.blankEntryCoversAll;
      expect(shoppingEntryMatches(_p(''), _p('a'), mode), isTrue);
      expect(shoppingEntryMatches(_p('a'), _p(''), mode), isFalse);
    });

    test('spelling variants meet after shoppingProductOf', () {
      for (final mode in ShoppingBrandMatch.values) {
        expect(
          shoppingEntryMatches(
            shoppingProductOf(' MILCH', ' Weihenstephan '),
            shoppingProductOf('milch ', 'WEIHENSTEPHAN'),
            mode,
          ),
          isTrue,
          reason: '$mode',
        );
      }
    });

    test('a whitespace brand counts as no brand', () {
      expect(
        shoppingEntryMatches(
          shoppingProductOf('Milch', '  '),
          shoppingProductOf('Milch', null),
          ShoppingBrandMatch.exact,
        ),
        isTrue,
      );
    });
  });

  // Characterization: these pin the results of TODAY. The callers treat a
  // product without a brand and the same product with a brand differently.
  // A later product decision will unify them and change these tests on
  // purpose.
  group('callers today: Vorrat "Milch"/"Weihenstephan" vs list "Milch"', () {
    const branded = (
      name: 'Milch',
      brand: 'Weihenstephan',
      initialQuantity: 1,
      unitPrice: 1.0,
    );
    const brandless = (
      name: 'Milch',
      brand: null,
      initialQuantity: 1,
      unitPrice: 1.0,
    );
    const keyBrandless = {(normalizedName: 'milch', normalizedBrand: '')};
    const keyBranded = {
      (normalizedName: 'milch', normalizedBrand: 'weihenstephan'),
    };
    const suggestionBranded = ShoppingSuggestion(
      name: 'Milch',
      brand: 'Weihenstephan',
      isLowStock: true,
    );
    const suggestionBrandless = ShoppingSuggestion(
      name: 'Milch',
      isLowStock: true,
    );

    test('source item (exact): a brandless entry does not cover a brand', () {
      expect(
        isSourceItemInActiveShoppingList(
          item: branded,
          activeItemKeys: keyBrandless,
        ),
        isFalse,
      );
    });

    test('source item (exact): a branded entry does not cover no brand', () {
      expect(
        isSourceItemInActiveShoppingList(
          item: brandless,
          activeItemKeys: keyBranded,
        ),
        isFalse,
      );
    });

    test('suggestion (eitherBlank): a brandless entry lists a branded one', () {
      expect(
        isSuggestionAlreadyListed([_entry(null)], suggestionBranded),
        isTrue,
      );
    });

    test('suggestion (eitherBlank): a branded entry lists a brandless one', () {
      expect(
        isSuggestionAlreadyListed([
          _entry('Weihenstephan'),
        ], suggestionBrandless),
        isTrue,
      );
    });

    test('add hits (blankEntryCoversAll): a branded entry keeps a brandless '
        'suggestion on offer', () {
      final hits = shoppingAddHits(
        'milch',
        items: [_entry('Weihenstephan')],
        suggestions: const [suggestionBrandless],
      );

      expect([for (final hit in hits) hit.brand], [null]);
    });

    test('add hits (blankEntryCoversAll): a brandless entry hides a branded '
        'suggestion', () {
      final hits = shoppingAddHits(
        'milch',
        items: [_entry(null)],
        suggestions: const [suggestionBranded],
      );

      expect(hits, isEmpty);
    });

    test('adding keeps a branded and a brandless entry as two', () {
      const addition = ShoppingListAddition();
      final brandedInput = addition.parseAddItemInput(
        name: 'Milch',
        brand: 'Weihenstephan',
        quantity: 1,
        estimatedUnitPrice: 0,
      )!;
      final brandlessInput = addition.parseAddItemInput(
        name: 'Milch',
        quantity: 1,
        estimatedUnitPrice: 0,
      )!;

      final brandlessThenBranded = addition.mergeAddedItem(
        previousItems: [_entry(null)],
        input: brandedInput,
        generatedId: 'new',
      );
      final brandedThenBrandless = addition.mergeAddedItem(
        previousItems: [_entry('Weihenstephan')],
        input: brandlessInput,
        generatedId: 'new',
      );

      expect(brandlessThenBranded, hasLength(2));
      expect(brandedThenBrandless, hasLength(2));
    });
  });
}
