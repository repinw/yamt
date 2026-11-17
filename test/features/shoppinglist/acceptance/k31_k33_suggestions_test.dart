import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_catalog.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_shelf.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_entry_tile.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_suggestion_card.dart';

import 'acceptance_harness.dart';

Finder _card(String name) => find.widgetWithText(ShoppingSuggestionCard, name);

Finder _cross(String name) => find.descendant(
  of: _card(name),
  matching: find.byIcon(Icons.close_rounded),
);

List<String> _cardOrder(WidgetTester tester, List<String> names) {
  final lefts = {
    for (final name in names)
      if (_card(name).evaluate().isNotEmpty)
        name: tester.getTopLeft(_card(name)).dx,
  };
  return lefts.keys.toList()..sort((a, b) => lefts[a]!.compareTo(lefts[b]!));
}

void main() {
  testWidgets('K31: the Vorrat suggests used up and almost empty products', (
    tester,
  ) async {
    useTallScreen(tester, width: 1400, height: 1200);
    await pumpShoppingPage(
      tester,
      suggestions: const AsyncData([
        ShoppingSuggestion(name: 'Skyr', isOutOfStock: true),
        ShoppingSuggestion(name: 'Butter', isLowStock: true),
      ]),
    );

    expect(textIn(_card('Skyr'), 'Aufgebraucht'), findsOneWidget);
    expect(textIn(_card('Butter'), 'Fast leer'), findsOneWidget);
  });

  testWidgets('K32: the cross sends a suggestion to the end of the queue', (
    tester,
  ) async {
    useTallScreen(tester, width: 1400, height: 1200);
    await pumpShoppingPage(
      tester,
      suggestions: const AsyncData([
        ShoppingSuggestion(name: 'Skyr', isOutOfStock: true),
        ShoppingSuggestion(name: 'Haferflocken', isOutOfStock: true),
        ShoppingSuggestion(name: 'Butter', isLowStock: true),
      ]),
    );
    const names = ['Skyr', 'Haferflocken', 'Butter'];
    expect(_cardOrder(tester, names), ['Skyr', 'Haferflocken', 'Butter']);

    await tapAndSettle(tester, _cross('Skyr'));

    expect(_cardOrder(tester, names), ['Haferflocken', 'Butter', 'Skyr']);
  });

  testWidgets('K33: a tap on a suggestion puts it on the list', (tester) async {
    useTallScreen(tester, width: 1400, height: 1200);
    final app = await pumpShoppingPage(
      tester,
      suggestions: const AsyncData([
        ShoppingSuggestion(name: 'Skyr', isOutOfStock: true),
      ]),
    );

    await tapAndSettle(tester, _card('Skyr'));

    final skyr = await app.storedNamed('Skyr');
    expect(skyr, isNotNull);
    expect(skyr!.quantity, 1);
    expect(skyr.isOpen, isTrue);
    expect(_card('Skyr'), findsNothing);
    expect(find.text('Skyr'), findsOneWidget, reason: 'only the tile is left');
    expect(shelfHeading('Kühlregal'), findsOneWidget);
    expect(isAbove(tester, shelfHeading('Kühlregal'), find.text('Skyr')), true);
  });

  testWidgets('K60: without suggestions there is no suggestion strip', (
    tester,
  ) async {
    await pumpShoppingPage(tester, items: [entry('Milch')]);

    expect(find.byKey(ShoppingListPageKeys.suggestionStrip), findsNothing);
    expect(find.byType(ShoppingSuggestionCard), findsNothing);
    expect(textWords('Vorschläge'), findsNothing);
    expect(textWords('Fehlt bald im Vorrat'), findsNothing);
  });

  testWidgets('K60: with suggestions the strip is titled Vorschläge', (
    tester,
  ) async {
    useTallScreen(tester, width: 1400, height: 1200);
    await pumpShoppingPage(
      tester,
      suggestions: const AsyncData([
        ShoppingSuggestion(name: 'Skyr', isOutOfStock: true),
      ]),
    );

    expect(find.byKey(ShoppingListPageKeys.suggestionStrip), findsOneWidget);
    expect(textWords('Vorschläge'), findsOneWidget);
    expect(textWords('Fehlt bald im Vorrat'), findsNothing);
  });

  testWidgets('K61: the app never puts a suggestion on the list itself', (
    tester,
  ) async {
    useTallScreen(tester, width: 1400, height: 1200);
    final app = await pumpShoppingPage(
      tester,
      items: [entry('Milch')],
      suggestions: const AsyncData([
        ShoppingSuggestion(name: 'Skyr', isOutOfStock: true),
      ]),
    );
    await settle(tester);

    expect(_card('Skyr'), findsOneWidget);
    expect(await app.storedNamed('Skyr'), isNull);
    expect(tileOf('Skyr'), findsNothing);
  });

  testWidgets('K62: a suggestion from the plan keeps its note on the list', (
    tester,
  ) async {
    useTallScreen(tester, width: 1400, height: 1200);
    await pumpShoppingPage(
      tester,
      suggestions: AsyncData([
        ShoppingSuggestion(
          name: 'Eier',
          plannedFor: (
            day: DateTime(2026, 11, 19),
            mealType: MealType.breakfast,
          ),
        ),
      ]),
    );

    await tapAndSettle(tester, _card('Eier'));

    final tile = find.widgetWithText(ShoppingListEntryTile, 'Eier');
    expect(tile, findsOneWidget);
    expect(textIn(tile, 'Für Do · Frühstück'), findsOneWidget);
  });

  testWidgets('K63: tiles sit in three columns on a phone of 390 px', (
    tester,
  ) async {
    useTallScreen(tester, width: 390, height: 1600);
    await pumpShoppingPage(
      tester,
      items: [for (var i = 1; i <= 6; i++) entry('Banane $i')],
      shelfChoices: {
        for (var i = 1; i <= 6; i++)
          shoppingCatalogKey('Banane $i'): ShoppingShelf.produce,
      },
    );

    final corners = [
      for (var i = 1; i <= 6; i++) tester.getTopLeft(tileOf('Banane $i')),
    ];
    final rows = {for (final corner in corners) corner.dy};
    final columns = {for (final corner in corners) corner.dx};
    expect(rows, hasLength(2), reason: 'six tiles in two rows of three');
    expect(columns, hasLength(3));
  });
}
