import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/shoppinglist/application/'
    'shopping_list_operations.dart';
import 'package:yamt/features/shoppinglist/application/shopping_suggestions.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_add_hits.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_addition.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_match.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion.dart';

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

  // K79: only the name decides "already on the list". Every caller answers
  // every row the same way (the per-page tests are in acceptance/).
  group('K79: all callers agree on each brand pair', () {
    const brands = <String?>[null, 'Weihenstephan', 'Alpro'];
    for (final entryBrand in brands) {
      for (final askBrand in brands) {
        test('entry "${entryBrand ?? ''}", asked "${askBrand ?? ''}": on the '
            'list', () {
          final items = [_entry(entryBrand)];
          final suggestion = ShoppingSuggestion(
            name: 'Milch',
            brand: askBrand,
            isLowStock: true,
          );

          expect(
            isSourceItemInActiveShoppingList(
              item: (
                name: 'Milch',
                brand: askBrand,
                initialQuantity: 1,
                unitPrice: 0,
              ),
              activeItemKeys: computeActiveShoppingListItemKeys(items),
            ),
            isTrue,
            reason: 'source item',
          );
          expect(
            isSuggestionAlreadyListed(items, suggestion),
            isTrue,
            reason: 'suggestion',
          );
          expect(
            shoppingAddHits('milch', items: items, suggestions: [suggestion]),
            isEmpty,
            reason: 'add hits',
          );
          const addition = ShoppingListAddition();
          expect(
            addition
                .mergeAddedItem(
                  previousItems: items,
                  input: addition.parseAddItemInput(
                    name: 'Milch',
                    brand: askBrand,
                    quantity: 1,
                    estimatedUnitPrice: 0,
                  )!,
                  generatedId: 'new',
                )
                .map((item) => item.quantity),
            [2],
            reason: 'adding raises the entry (K87)',
          );
        });
      }
    }
  });
}
