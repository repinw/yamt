import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_catalog.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_shelf.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';

import 'acceptance_harness.dart';

void main() {
  testWidgets('K1: a tap on a tile ticks it off and moves it under Im Wagen', (
    tester,
  ) async {
    await pumpShoppingPage(
      tester,
      items: [entry('Bananen', quantity: 6), entry('Milch')],
    );
    expect(tileOf('Bananen'), findsOneWidget);
    expect(textWords('Im Wagen · antippen holt zurück'), findsNothing);

    await tapAndSettle(tester, tileOf('Bananen'));

    expect(tileOf('Bananen'), findsNothing);
    expect(textWords('Im Wagen · antippen holt zurück'), findsOneWidget);
    expect(cartChipOf('Bananen'), findsOneWidget);
    expect(
      isAbove(
        tester,
        textWords('Im Wagen · antippen holt zurück'),
        cartChipOf('Bananen'),
      ),
      true,
    );
    expect(tileOf('Milch'), findsOneWidget);
  });

  testWidgets('K2: ticking off keeps the quantity, also after taking it back', (
    tester,
  ) async {
    final app = await pumpShoppingPage(
      tester,
      items: [entry('Bananen', quantity: 6)],
    );

    await tapAndSettle(tester, tileOf('Bananen'));
    expect(textIn(cartChipOf('Bananen'), '6× Bananen'), findsOneWidget);
    expect((await app.storedNamed('Bananen'))!.quantity, 6);

    await tapAndSettle(tester, cartChipOf('Bananen'));
    expect(tileOf('Bananen'), findsOneWidget);
    expect(
      find.descendant(
        of: tileOf('Bananen'),
        matching: find.byKey(ShoppingListPageKeys.tileQuantity('Bananen')),
      ),
      findsOneWidget,
    );
    expect(
      tester
          .widget<Text>(
            find.byKey(ShoppingListPageKeys.tileQuantity('Bananen')),
          )
          .data,
      '6',
    );
    expect((await app.storedNamed('Bananen'))!.quantity, 6);
  });

  testWidgets('K3: a just-ticked tile shows a check mark instead of its icon', (
    tester,
  ) async {
    await pumpShoppingPage(tester, items: [entry('Gurke'), entry('Milch')]);
    final before = tester.getTopLeft(tileOf('Gurke'));

    await tester.tap(tileOf('Gurke'));
    await tester.pump(const Duration(milliseconds: 100));

    expect(tileOf('Gurke'), findsOneWidget);
    expect(tester.getTopLeft(tileOf('Gurke')), before);
    final icons = find.descendant(
      of: tileOf('Gurke'),
      matching: find.byType(Icon),
    );
    expect(
      icons,
      findsOneWidget,
      reason: 'the check mark stands in place of the icon, not beside it',
    );
    expect(tester.widget<Icon>(icons).icon, Icons.check_rounded);
    await settle(tester);
  });

  testWidgets('K4: a chip under Im Wagen takes the entry back', (tester) async {
    await pumpShoppingPage(
      tester,
      items: [
        entry('Spülmittel', isDone: true),
        entry('Brot', isDone: true),
        entry('Milch'),
      ],
    );
    expect(find.text('2 von 3 im Wagen'), findsOneWidget);
    expect(tileOf('Spülmittel'), findsNothing);

    await tapAndSettle(tester, cartChipOf('Spülmittel'));

    expect(tileOf('Spülmittel'), findsOneWidget);
    expect(cartChipOf('Spülmittel'), findsNothing);
    expect(find.text('1 von 3 im Wagen'), findsOneWidget);
  });

  testWidgets('K5: chip label under Im Wagen, quantity 6', (tester) async {
    await pumpShoppingPage(
      tester,
      items: [entry('Bananen', quantity: 6, isDone: true)],
    );
    expect(textIn(cartChipOf('Bananen'), '6× Bananen'), findsOneWidget);
  });

  testWidgets('K5: chip label under Im Wagen, quantity 1', (tester) async {
    await pumpShoppingPage(
      tester,
      items: [entry('Hackfleisch gemischt', isDone: true)],
    );
    expect(
      textIn(cartChipOf('Hackfleisch gemischt'), 'Hackfleisch gemischt'),
      findsOneWidget,
    );
  });

  testWidgets('K6: the head reads 3 von 21 im Wagen in every tab', (
    tester,
  ) async {
    useTallScreen(tester);
    await pumpShoppingPage(
      tester,
      items: [
        for (var i = 1; i <= 21; i++) entry('Artikel $i', isDone: i <= 3),
        entry('Reis', isFavorite: true, isArchived: true),
      ],
      suggestions: const AsyncData([
        ShoppingSuggestion(name: 'Skyr', isOutOfStock: true),
      ]),
    );

    void expectHead() {
      expect(find.text('3 von 21 im Wagen'), findsOneWidget);
      final bar = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(bar.value, closeTo(3 / 21, 0.001));
    }

    expectHead();
    await openTab(tester, 'Vorschläge · 1');
    expectHead();
    await openTab(tester, 'Favoriten · 1');
    expectHead();
    await openTab(tester, 'Liste · 18');
    expectHead();
  });

  const bananen = 'Bananen';
  testWidgets('K7: tile of Bananen shows the shelf icon, name and count 6', (
    tester,
  ) async {
    await pumpShoppingPage(
      tester,
      items: [entry(bananen, quantity: 6)],
      shelfChoices: {shoppingCatalogKey(bananen): ShoppingShelf.produce},
    );
    final tile = tileOf(bananen);
    expect(
      find.descendant(of: tile, matching: find.byType(Icon)),
      findsWidgets,
    );
    expect(textIn(tile, 'B'), findsNothing, reason: 'no first letter');
    expect(textIn(tile, bananen), findsOneWidget);
    expect(textIn(tile, '6'), findsOneWidget);
  });

  testWidgets('K7: tile of Gurke shows the shelf icon, name and no count', (
    tester,
  ) async {
    await pumpShoppingPage(
      tester,
      items: [entry('Gurke')],
      shelfChoices: {shoppingCatalogKey('Gurke'): ShoppingShelf.produce},
    );
    final tile = tileOf('Gurke');
    expect(
      find.descendant(of: tile, matching: find.byType(Icon)),
      findsWidgets,
    );
    expect(textIn(tile, 'G'), findsNothing, reason: 'no first letter');
    expect(textIn(tile, 'Gurke'), findsOneWidget);
    expect(
      find.byKey(ShoppingListPageKeys.tileQuantity('Gurke')),
      findsNothing,
    );
  });

  testWidgets(
    'K7: tile of a branded product shows shelf icon, name, brand, count',
    (tester) async {
      const name = 'Frische Bio-Alpenmilch 3,5 %';
      await pumpShoppingPage(
        tester,
        items: [entry(name, brand: 'Berchtesgadener Land', quantity: 2)],
        shelfChoices: {shoppingCatalogKey(name): ShoppingShelf.chilled},
      );
      final tile = tileOf(name);
      expect(
        find.descendant(of: tile, matching: find.byType(Icon)),
        findsWidgets,
      );
      expect(textIn(tile, 'F'), findsNothing, reason: 'no first letter');
      expect(textIn(tile, name), findsOneWidget);
      expect(textIn(tile, 'Berchtesgadener Land'), findsOneWidget);
      expect(textIn(tile, '2'), findsOneWidget);
    },
  );

  testWidgets('K8: while the cart is empty the head shows the hint', (
    tester,
  ) async {
    await pumpShoppingPage(
      tester,
      items: [for (var i = 1; i <= 7; i++) entry('Artikel $i')],
    );
    expect(
      find.text('Antippen hakt ab · gedrückt halten für Menge und mehr'),
      findsOneWidget,
    );
    expect(
      find.textContaining('im Wagen'),
      findsNothing,
      reason: 'the hint stands in place of the count',
    );

    await tapAndSettle(tester, tileOf('Artikel 1'));

    expect(
      find.text('Antippen hakt ab · gedrückt halten für Menge und mehr'),
      findsNothing,
    );
    expect(find.text('1 von 7 im Wagen'), findsOneWidget);
  });
}
