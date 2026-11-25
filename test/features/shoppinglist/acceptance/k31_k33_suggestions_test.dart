import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_catalog.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_shelf.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_entry_tile.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';

import 'acceptance_harness.dart';

/// The tile of a suggestion in the tab "Vorschläge": the nearest widget
/// around its name that holds the x of K32.
Finder _tile(String name) => find
    .ancestor(
      of: find.text(name),
      matching: find.byWidgetPredicate(
        (widget) => closeIconIn(find.byWidget(widget)).evaluate().isNotEmpty,
        description: 'a widget with an x',
      ),
    )
    .first;

Finder _cross(String name) => closeIconIn(_tile(name)).first;

/// The suggestions in reading order: rows from top to bottom, inside a row
/// from left to right, by the position of their names.
List<String> _tileOrder(WidgetTester tester, List<String> names) {
  final corners = {
    for (final name in names)
      if (find.text(name).evaluate().isNotEmpty)
        name: tester.getTopLeft(find.text(name)),
  };
  return corners.keys.toList()..sort((a, b) {
    final byRow = corners[a]!.dy.compareTo(corners[b]!.dy);
    return byRow != 0 ? byRow : corners[a]!.dx.compareTo(corners[b]!.dx);
  });
}

void main() {
  testWidgets('K31: the Vorrat suggests used up and almost empty products', (
    tester,
  ) async {
    useTallScreen(tester);
    await pumpShoppingPage(
      tester,
      suggestions: const AsyncData([
        ShoppingSuggestion(name: 'Skyr', isOutOfStock: true),
        ShoppingSuggestion(name: 'Butter', isLowStock: true),
      ]),
    );

    await openTab(tester, 'Vorschläge · 2');

    expect(find.text('Skyr'), findsOneWidget);
    expect(find.text('Butter'), findsOneWidget);
    expect(textIn(_tile('Skyr'), 'Aufgebraucht'), findsOneWidget);
    expect(textIn(_tile('Butter'), 'Fast leer'), findsOneWidget);
  });

  testWidgets('K32: the cross sends a suggestion to the end of the queue', (
    tester,
  ) async {
    useTallScreen(tester);
    // All three stand on one shelf, so that the order of the queue is the
    // order on screen.
    await pumpShoppingPage(
      tester,
      shelfChoices: {
        shoppingCatalogKey('Skyr'): ShoppingShelf.chilled,
        shoppingCatalogKey('Haferflocken'): ShoppingShelf.chilled,
        shoppingCatalogKey('Butter'): ShoppingShelf.chilled,
      },
      suggestions: const AsyncData([
        ShoppingSuggestion(name: 'Skyr', isOutOfStock: true),
        ShoppingSuggestion(name: 'Haferflocken', isOutOfStock: true),
        ShoppingSuggestion(name: 'Butter', isLowStock: true),
      ]),
    );
    await openTab(tester, 'Vorschläge · 3');
    const names = ['Skyr', 'Haferflocken', 'Butter'];
    expect(_tileOrder(tester, names), ['Skyr', 'Haferflocken', 'Butter']);

    await tapAndSettle(tester, _cross('Skyr'));

    expect(_tileOrder(tester, names), ['Haferflocken', 'Butter', 'Skyr']);
  });

  testWidgets('K33: a tap on a suggestion puts it on the list', (tester) async {
    useTallScreen(tester);
    final app = await pumpShoppingPage(
      tester,
      suggestions: const AsyncData([
        ShoppingSuggestion(name: 'Skyr', isOutOfStock: true),
      ]),
    );
    await openTab(tester, 'Vorschläge · 1');

    await tapAndSettle(tester, find.text('Skyr').hitTestable());

    final skyr = await app.storedNamed('Skyr');
    expect(skyr, isNotNull);
    expect(skyr!.quantity, 1);
    expect(skyr.isOpen, isTrue);
    expect(sheetOrDialogOpen(), isFalse, reason: 'no step to pick a quantity');
    expect(find.text('Skyr'), findsNothing, reason: 'the tile left the tab');
    expect(textWords('Vorschläge · 0'), findsOneWidget);
    expect(textWords('Liste · 1'), findsOneWidget);

    await openTab(tester, 'Liste · 1');
    expect(tileOf('Skyr'), findsOneWidget);
    expect(shelfHeading('Kühlregal'), findsOneWidget);
    expect(isAbove(tester, shelfHeading('Kühlregal'), tileOf('Skyr')), true);
  });

  testWidgets('K60: the list has no suggestion strip, Vorschläge has its tab', (
    tester,
  ) async {
    useTallScreen(tester);
    await pumpShoppingPage(
      tester,
      items: [entry('Milch')],
      suggestions: const AsyncData([
        ShoppingSuggestion(name: 'Skyr', isOutOfStock: true),
      ]),
    );

    expect(find.byKey(ShoppingListPageKeys.suggestionStrip), findsNothing);
    expect(find.text('Skyr'), findsNothing);
    expect(tileOf('Skyr'), findsNothing);
    expect(textWords('Fehlt bald im Vorrat'), findsNothing);

    await openTab(tester, 'Vorschläge · 1');

    expect(find.text('Skyr'), findsOneWidget);
    expect(textWords('Fehlt bald im Vorrat'), findsNothing);
  });

  testWidgets('K60: with every suggestion on the list the tab says so', (
    tester,
  ) async {
    useTallScreen(tester);
    await pumpShoppingPage(
      tester,
      items: [entry('Skyr')],
      suggestions: const AsyncData([
        ShoppingSuggestion(name: 'Skyr', isOutOfStock: true),
      ]),
    );

    await openTab(tester, 'Vorschläge · 0');

    expect(
      find.text('Keine Vorschläge mehr. Alles steht auf der Liste.'),
      findsOneWidget,
    );
  });

  testWidgets('K61: the app never puts a suggestion on the list itself', (
    tester,
  ) async {
    useTallScreen(tester);
    final app = await pumpShoppingPage(
      tester,
      items: [entry('Milch')],
      suggestions: const AsyncData([
        ShoppingSuggestion(name: 'Skyr', isOutOfStock: true),
      ]),
    );
    await settle(tester);

    expect(await app.storedNamed('Skyr'), isNull);
    expect(tileOf('Skyr'), findsNothing);

    await openTab(tester, 'Vorschläge · 1');

    expect(find.text('Skyr'), findsOneWidget);
    expect(await app.storedNamed('Skyr'), isNull);
  });

  testWidgets('K62: a suggestion from the plan keeps its note on the list', (
    tester,
  ) async {
    useTallScreen(tester);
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
    await openTab(tester, 'Vorschläge · 1');

    await tapAndSettle(tester, find.text('Eier').hitTestable());
    await openTab(tester, 'Liste · 1');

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
