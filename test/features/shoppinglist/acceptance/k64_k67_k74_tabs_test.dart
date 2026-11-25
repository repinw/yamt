import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_catalog.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_shelf.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';

import 'acceptance_harness.dart';

const _favoriteNames = [
  'Reis',
  'Nudeln',
  'Mehl',
  'Zucker',
  'Salz',
  'Kaffee',
  'Tee',
  'Honig',
  'Öl',
];

void main() {
  testWidgets('K64: three tabs with counts stand above Artikel hinzufügen', (
    tester,
  ) async {
    useTallScreen(tester);
    await pumpShoppingPage(
      tester,
      items: [
        for (var i = 1; i <= 7; i++) entry('Artikel $i', isDone: i <= 2),
        for (final name in _favoriteNames)
          entry(name, isFavorite: true, isArchived: true),
      ],
      suggestions: const AsyncData([
        ShoppingSuggestion(name: 'Skyr', isOutOfStock: true),
        ShoppingSuggestion(name: 'Butter', isLowStock: true),
        ShoppingSuggestion(name: 'Haferflocken', isOutOfStock: true),
        ShoppingSuggestion(name: 'Eier', isOutOfStock: true),
      ]),
    );

    final list = textWords('Liste · 5');
    final suggestions = textWords('Vorschläge · 4');
    final favorites = textWords('Favoriten · 9');
    expect(list, findsOneWidget);
    expect(suggestions, findsOneWidget);
    expect(favorites, findsOneWidget);
    final addButton = find.byKey(ShoppingListPageKeys.addButton);
    for (final tab in [list, suggestions, favorites]) {
      expect(isAbove(tester, tab, addButton), isTrue);
    }
    final lefts = [
      for (final tab in [list, suggestions, favorites])
        tester.getTopLeft(tab).dx,
    ];
    expect(lefts[0] < lefts[1] && lefts[1] < lefts[2], isTrue);
    // "Liste" is picked: its tiles show, no suggestion and no favorite does.
    expect(tileOf('Artikel 3'), findsOneWidget);
    expect(find.text('Skyr'), findsNothing);
    expect(find.text('Reis'), findsNothing);
  });

  testWidgets('K65: Für deinen Plan comes first in Vorschläge', (tester) async {
    useTallScreen(tester);
    await pumpShoppingPage(
      tester,
      shelfChoices: {
        shoppingCatalogKey('Lachs'): ShoppingShelf.meatFish,
        shoppingCatalogKey('Bananen'): ShoppingShelf.produce,
        shoppingCatalogKey('Skyr'): ShoppingShelf.chilled,
      },
      suggestions: AsyncData([
        const ShoppingSuggestion(name: 'Skyr', isOutOfStock: true),
        const ShoppingSuggestion(name: 'Bananen', isOutOfStock: true),
        ShoppingSuggestion(
          name: 'Lachs',
          plannedFor: (day: DateTime(2026, 11, 18), mealType: MealType.dinner),
        ),
      ]),
    );
    await openTab(tester, 'Vorschläge · 3');

    final plan = textWords('Für deinen Plan');
    final produce = shelfHeading('Obst & Gemüse');
    final chilled = shelfHeading('Kühlregal');
    expect(plan, findsOneWidget);
    expect(produce, findsOneWidget);
    expect(chilled, findsOneWidget);
    expect(isAbove(tester, plan, produce), isTrue);
    expect(isAbove(tester, produce, chilled), isTrue);
    expect(isAbove(tester, plan, find.text('Lachs')), isTrue);
    expect(isAbove(tester, find.text('Lachs'), produce), isTrue);
    expect(isAbove(tester, produce, find.text('Bananen')), isTrue);
    expect(isAbove(tester, find.text('Bananen'), chilled), isTrue);
    expect(isAbove(tester, chilled, find.text('Skyr')), isTrue);
  });

  testWidgets('K66: a tap on a favorite tile puts 1 on the list', (
    tester,
  ) async {
    useTallScreen(tester);
    final app = await pumpShoppingPage(
      tester,
      items: [entry('Tomaten', isFavorite: true, isArchived: true)],
      shelfChoices: {shoppingCatalogKey('Tomaten'): ShoppingShelf.produce},
    );
    await openTab(tester, 'Favoriten · 1');

    expect(find.text('Tomaten'), findsOneWidget);
    expect(
      isAbove(tester, shelfHeading('Obst & Gemüse'), find.text('Tomaten')),
      isTrue,
    );

    await tapAndSettle(tester, find.text('Tomaten').hitTestable());

    final tomatoes = await app.storedNamed('Tomaten');
    expect(tomatoes, isNotNull);
    expect(tomatoes!.isOpen, isTrue);
    expect(tomatoes.quantity, 1);
    expect(tomatoes.isFavorite, isTrue);
    expect(sheetOrDialogOpen(), isFalse, reason: 'no step to pick a quantity');
    expect(find.text('Tomaten'), findsNothing, reason: 'the tile left the tab');
  });

  testWidgets('K66: with every favorite on the list the tab says so', (
    tester,
  ) async {
    useTallScreen(tester);
    await pumpShoppingPage(tester, items: [entry('Tomaten', isFavorite: true)]);

    await openTab(tester, 'Favoriten · 0');

    expect(find.text('Alle Favoriten stehen auf der Liste.'), findsOneWidget);
  });

  testWidgets('K67: Fertig shows only while something is in the cart', (
    tester,
  ) async {
    await pumpShoppingPage(
      tester,
      items: [for (var i = 1; i <= 5; i++) entry('Artikel $i')],
    );

    expect(find.byKey(ShoppingListPageKeys.finishButton), findsNothing);
    expect(find.text('Fertig'), findsNothing);

    await tapAndSettle(tester, tileOf('Artikel 1'));

    expect(find.byKey(ShoppingListPageKeys.finishButton), findsOneWidget);
    expect(find.text('Fertig'), findsOneWidget);
    expect(find.byKey(ShoppingListPageKeys.addButton), findsOneWidget);
  });

  testWidgets('K74: an empty list says Noch nichts auf der Liste.', (
    tester,
  ) async {
    await pumpShoppingPage(tester);

    expect(find.text('Noch nichts auf der Liste.'), findsOneWidget);
  });

  testWidgets('K74: a list with everything ticked says Alles im Wagen.', (
    tester,
  ) async {
    useTallScreen(tester);
    await pumpShoppingPage(
      tester,
      items: [
        entry('Brot', isDone: true),
        entry('Milch', isDone: true),
        entry('Eier', isDone: true),
      ],
    );

    expect(find.text('Alles im Wagen.'), findsOneWidget);
    expect(cartChipOf('Brot'), findsOneWidget);
    expect(cartChipOf('Milch'), findsOneWidget);
    expect(cartChipOf('Eier'), findsOneWidget);
    expect(find.text('3 von 3 im Wagen'), findsOneWidget);
    expect(find.text('Noch nichts auf der Liste.'), findsNothing);
  });
}
