import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_catalog.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_shelf.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';

import 'acceptance_harness.dart';

// A product that neither the catalog nor any household choice knows.
const _unknown = 'Zaubertrank';

final Finder _picker = find.ancestor(
  of: find.text('Wo steht $_unknown?'),
  matching: find.byType(BottomSheet),
);

Future<void> _openShelfPicker(WidgetTester tester) async {
  await longPressAndSettle(tester, tileOf(_unknown));
  await tapAndSettle(tester, find.text('Regal'));
}

void main() {
  testWidgets('K15: open entries stand under shelf headings in shop order', (
    tester,
  ) async {
    useTallScreen(tester);
    await pumpShoppingPage(
      tester,
      items: [entry('Milch'), entry('Bananen'), entry('Brot')],
    );

    expect(shelfHeadingsInOrder(tester), [
      'obst & gemüse',
      'brot & backwaren',
      'kühlregal',
    ]);
    // Each entry stands below its own heading and above the next one.
    expect(
      isAbove(tester, shelfHeading('Obst & Gemüse'), tileOf('Bananen')),
      true,
    );
    expect(
      isAbove(tester, tileOf('Bananen'), shelfHeading('Brot & Backwaren')),
      true,
    );
    expect(
      isAbove(tester, shelfHeading('Brot & Backwaren'), tileOf('Brot')),
      true,
    );
    expect(isAbove(tester, tileOf('Brot'), shelfHeading('Kühlregal')), true);
    expect(isAbove(tester, shelfHeading('Kühlregal'), tileOf('Milch')), true);
  });

  testWidgets('K16: a shelf without open entries has no heading', (
    tester,
  ) async {
    useTallScreen(tester);
    await pumpShoppingPage(
      tester,
      items: [
        entry('Mineralwasser', isDone: true),
        entry('Cola', isDone: true),
        entry('Milch'),
      ],
      shelfChoices: {
        shoppingCatalogKey('Mineralwasser'): ShoppingShelf.drinks,
        shoppingCatalogKey('Cola'): ShoppingShelf.drinks,
      },
    );

    expect(shelfHeading('Getränke'), findsNothing);
    expect(shelfHeading('Kühlregal'), findsOneWidget);
  });

  testWidgets('K17: the shelves stand in the order of the shop', (
    tester,
  ) async {
    useTallScreen(tester);
    final choices = {
      shoppingCatalogKey('Ware Obst'): ShoppingShelf.produce,
      shoppingCatalogKey('Ware Kühl'): ShoppingShelf.chilled,
      shoppingCatalogKey('Ware Fleisch'): ShoppingShelf.meatFish,
      shoppingCatalogKey('Ware Brot'): ShoppingShelf.bakery,
      shoppingCatalogKey('Ware Trocken'): ShoppingShelf.pantry,
      shoppingCatalogKey('Ware Getränk'): ShoppingShelf.drinks,
      shoppingCatalogKey('Ware Tiefkühl'): ShoppingShelf.frozen,
      shoppingCatalogKey('Ware Süß'): ShoppingShelf.sweets,
      shoppingCatalogKey('Ware Drogerie'): ShoppingShelf.drugstore,
      shoppingCatalogKey('Ware Haushalt'): ShoppingShelf.household,
    };
    await pumpShoppingPage(
      tester,
      items: [
        entry(_unknown),
        entry('Ware Haushalt'),
        entry('Ware Süß'),
        entry('Ware Drogerie'),
        entry('Ware Tiefkühl'),
        entry('Ware Getränk'),
        entry('Ware Trocken'),
        entry('Ware Brot'),
        entry('Ware Fleisch'),
        entry('Ware Kühl'),
        entry('Ware Obst'),
      ],
      shelfChoices: choices,
    );

    final order = shelfHeadingsInOrder(tester);
    expect(order, hasLength(11));
    expect(order.first, 'obst & gemüse');
    expect(order[1], 'brot & backwaren');
    expect(order.last, 'sonstiges');
    int at(String shelf) => order.indexOf(shelf);
    // After "Brot & Backwaren" these five follow each other in this order.
    final run = [
      'fleisch & fisch',
      'trockenware',
      'getränke',
      'tiefkühl',
      'süßes & snacks',
    ];
    for (var i = 0; i < run.length - 1; i++) {
      expect(at(run[i]), lessThan(at(run[i + 1])), reason: run[i]);
    }
    expect(at('brot & backwaren'), lessThan(at('fleisch & fisch')));
    // "Drogerie" and "Haushalt" come after "Süßes & Snacks".
    expect(at('drogerie'), greaterThan(at('süßes & snacks')));
    expect(at('haushalt'), greaterThan(at('süßes & snacks')));
    // "Kühlregal" comes after "Brot & Backwaren"; its exact place is open.
    expect(at('kühlregal'), greaterThan(at('brot & backwaren')));
  });

  testWidgets('K18: an unknown product goes under Sonstiges', (tester) async {
    final app = await pumpShoppingPage(tester);

    await openAddSheet(tester);
    await typeInAddField(tester, _unknown);
    await tapAndSettle(
      tester,
      find.byKey(ShoppingListPageKeys.addSheetNewEntry),
    );
    await tapAndSettle(
      tester,
      find.byKey(ShoppingListPageKeys.addSheetDoneButton),
    );

    expect(await app.storedNamed(_unknown), isNotNull);
    expect(shelfHeading('Sonstiges'), findsOneWidget);
    expect(find.text(_unknown), findsOneWidget);
    expect(
      isAbove(tester, shelfHeading('Sonstiges'), find.text(_unknown)),
      true,
    );
  });

  testWidgets('K19: the shelf picker asks where the product stands', (
    tester,
  ) async {
    useTallScreen(tester);
    await pumpShoppingPage(tester, items: [entry(_unknown)]);

    await _openShelfPicker(tester);

    expect(find.text('Wo steht $_unknown?'), findsOneWidget);
    for (final shelf in [
      'Obst & Gemüse',
      'Kühlregal',
      'Fleisch & Fisch',
      'Brot & Backwaren',
      'Trockenware',
      'Getränke',
      'Tiefkühl',
      'Süßes & Snacks',
      'Drogerie',
      'Haushalt',
      'Sonstiges',
    ]) {
      expect(textIn(_picker, shelf), findsOneWidget, reason: shelf);
    }
  });

  testWidgets('K19: the shelf picker says the choice holds for the household', (
    tester,
  ) async {
    useTallScreen(tester);
    await pumpShoppingPage(tester, items: [entry(_unknown)]);

    await _openShelfPicker(tester);

    expect(
      find.text(
        'Die Wahl gilt ab jetzt für jeden $_unknown-Eintrag '
        'in deinem Haushalt.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('K20: a chosen shelf moves the tile', (tester) async {
    useTallScreen(tester);
    final app = await pumpShoppingPage(tester, items: [entry(_unknown)]);
    await _openShelfPicker(tester);

    await tapAndSettle(tester, textIn(_picker, 'Trockenware'));
    await tapAndSettle(tester, find.text('Für $_unknown merken'));

    expect(shelfHeading('Trockenware'), findsOneWidget);
    expect(shelfHeading('Sonstiges'), findsNothing);
    expect(
      isAbove(tester, shelfHeading('Trockenware'), tileOf(_unknown)),
      true,
    );
    expect(app.shelves.choices.values, contains(ShoppingShelf.pantry));
  });

  testWidgets('K21: a remembered shelf is used when the name comes again', (
    tester,
  ) async {
    useTallScreen(tester);
    await pumpShoppingPage(
      tester,
      shelfChoices: {shoppingCatalogKey(_unknown): ShoppingShelf.pantry},
    );

    await openAddSheet(tester);
    await typeInAddField(tester, _unknown);
    await tapAndSettle(
      tester,
      find.byKey(ShoppingListPageKeys.addSheetNewEntry),
    );
    await tapAndSettle(
      tester,
      find.byKey(ShoppingListPageKeys.addSheetDoneButton),
    );

    expect(shelfHeading('Trockenware'), findsOneWidget);
    expect(shelfHeading('Sonstiges'), findsNothing);
  });
}
