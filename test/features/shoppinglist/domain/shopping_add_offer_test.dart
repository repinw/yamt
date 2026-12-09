import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_add_offer.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_catalog.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_shelf.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_shelf_placement.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion.dart';

ShoppingListItem _favorite(String name) => ShoppingListItem(
  id: name,
  name: name,
  normalizedName: name.toLowerCase(),
  normalizedBrand: '',
  quantity: 0,
  estimatedUnitPrice: 0,
  isFavorite: true,
  isArchived: true,
);

ShoppingAddOffer _offer(
  String text, {
  List<ShoppingListItem> items = const [],
  List<ShoppingSuggestion> suggestions = const [],
  ShoppingShelfChoices choices = const {},
}) => shoppingAddOffer(
  text,
  items: items,
  suggestions: suggestions,
  catalog: shoppingCatalogIn('de'),
  choices: choices,
);

List<String> _names(ShoppingAddOffer offer) => [
  for (final (:hit, placement: _) in offer.hits) hit.name,
];

void main() {
  group('isTypedKnown', () {
    test('is true for a name the catalog knows', () {
      expect(_offer('Milch').isTypedKnown, isTrue);
      expect(_offer('milch').isTypedKnown, isTrue);
    });

    test('is true for a name known from a suggestion alone', () {
      final offer = _offer(
        'Xyzzy',
        suggestions: const [
          ShoppingSuggestion(name: 'xyzzy', purchaseCount: 2),
        ],
      );

      expect(offer.isTypedKnown, isTrue);
    });

    test('is true for a name known from the list alone', () {
      expect(_offer('Xyzzy', items: [_favorite('xyzzy')]).isTypedKnown, isTrue);
    });

    test('is false for the start of a name and for an unknown name', () {
      expect(_offer('mi').isTypedKnown, isFalse);
      expect(_offer('Zaubertrank').isTypedKnown, isFalse);
    });

    test('is false for empty text', () {
      expect(_offer('').isTypedKnown, isFalse);
      expect(_offer('   ').isTypedKnown, isFalse);
    });
  });

  group('hits and places', () {
    test('a word start offers hits, and the typed text is placed too', () {
      final offer = _offer('mi');

      expect(offer.hits, isNotEmpty);
      expect(offer.typed.isAssigned, isFalse);
    });

    test('a catalog name places the typed text on its shelf', () {
      final offer = _offer('Milch');

      expect(offer.typed.isAssigned, isTrue);
      expect(offer.typed.shelf, lookUpShoppingCatalog('Milch')!.shelf);
    });

    test('empty text offers the favorites with their places', () {
      final offer = _offer('', items: [_favorite('Milch'), _favorite('Brot')]);

      expect(_names(offer), ['Milch', 'Brot']);
      expect(
        offer.hits.first.placement.shelf,
        lookUpShoppingCatalog('Milch')!.shelf,
      );
    });

    test('a shelf the household chose changes the places', () {
      const chosen = ShoppingShelf.drinks;
      expect(lookUpShoppingCatalog('Milch')!.shelf, isNot(chosen));
      final choices = {shoppingCatalogKey('Milch'): chosen};

      final typed = _offer('Milch', choices: choices);
      final favorites = _offer(
        '',
        items: [_favorite('Milch')],
        choices: choices,
      );

      expect(typed.typed.shelf, chosen);
      expect(favorites.hits.single.placement.shelf, chosen);
    });
  });

  group('shoppingAddPick', () {
    test('a known typed name is added as typed, not as the first hit', () {
      final offer = _offer('Milch');

      expect(_names(offer).first, isNotEmpty);
      final pick = shoppingAddPick('Milch', offer)!;
      expect((pick.name, pick.brand), ('Milch', null));
    });

    test('the typed text is trimmed', () {
      final pick = shoppingAddPick('  Milch ', _offer('  Milch '))!;

      expect(pick.name, 'Milch');
    });

    test('a word the search finds takes the first hit (K69)', () {
      final offer = _offer('Banane');

      expect(offer.isTypedKnown, isFalse);
      final pick = shoppingAddPick('Banane', offer)!;
      expect(pick.name, 'Bananen');
    });

    test('a name no hit matches is added as typed', () {
      final offer = _offer('Zaubertrank');

      expect(offer.hits, isEmpty);
      final pick = shoppingAddPick('Zaubertrank', offer)!;
      expect(
        (pick.name, pick.brand, pick.plannedFor),
        ('Zaubertrank', null, null),
      );
    });

    test('a pick carries the Vorrat item of the hit, none for typed text', () {
      const link = (itemId: 'v1', imageUrl: 'https://x.test/q.jpg');
      final offer = _offer(
        'Qwer',
        suggestions: const [
          ShoppingSuggestion(name: 'Qwertz', isOutOfStock: true, stock: link),
        ],
      );

      expect(shoppingAddPick('Qwer', offer)!.stock, link);
      expect(shoppingAddPick('Milch', _offer('Milch'))!.stock, isNull);
      expect(
        shoppingAddPick('Zaubertrank', _offer('Zaubertrank'))!.stock,
        isNull,
      );
    });

    test('the first hit keeps its brand and its planned meal', () {
      final offer = _offer(
        'Qwer',
        suggestions: const [
          ShoppingSuggestion(name: 'Qwertz', brand: 'Arla', isOutOfStock: true),
        ],
      );

      final pick = shoppingAddPick('Qwer', offer)!;
      expect((pick.name, pick.brand), ('Qwertz', 'Arla'));
    });

    test(
      'another form of a product that is on the list picks that product',
      () {
        final offer = _offer(
          'Banane',
          items: [
            const ShoppingListItem(
              id: 'b',
              name: 'Bananen',
              normalizedName: 'bananen',
              normalizedBrand: '',
              quantity: 1,
              estimatedUnitPrice: 0,
            ),
          ],
        );

        expect(_names(offer), isNot(contains('Bananen')));
        expect(shoppingAddPick('Banane', offer)!.name, 'Bananen');
      },
    );

    test('empty text picks nothing', () {
      expect(shoppingAddPick('', _offer('')), isNull);
      expect(shoppingAddPick('  ', _offer('  ')), isNull);
    });
  });
}
