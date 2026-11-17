import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_list_item.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_entry_tile.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';

import 'acceptance_harness.dart';

final List<ShoppingListItem> _shared = [
  for (var i = 1; i <= 5; i++) entry('Haus $i'),
  entry('Milch'),
  for (var i = 1; i <= 2; i++) entry('Privat $i', isPrivate: true),
  entry('Deo', isPrivate: true),
];

Finder _scope(String name) => find.byKey(ShoppingListPageKeys.scope(name));

Future<ShoppingAcceptance> _pumpShared(WidgetTester tester) {
  useTallScreen(tester);
  return pumpShoppingPage(tester, items: _shared, members: 2);
}

Finder get _addButton => find.byKey(ShoppingListPageKeys.addButton);

void main() {
  testWidgets('K47: the switch shows Haushalt, Privat and Beide with counts', (
    tester,
  ) async {
    await _pumpShared(tester);

    expect(find.text('Haushalt · 6'), findsOneWidget);
    expect(find.text('Privat · 3'), findsOneWidget);
    expect(find.text('Beide · 9'), findsOneWidget);
  });

  testWidgets(
    'K48: Haushalt shows household entries, its hint and add button',
    (tester) async {
      await _pumpShared(tester);
      await tapAndSettle(tester, _scope('household'));

      expect(tileOf('Milch'), findsOneWidget);
      expect(tileOf('Deo'), findsNothing);
      expect(
        find.text('Geteilt mit allen in deinem Haushalt.'),
        findsOneWidget,
      );
      expect(textIn(_addButton, 'Zum Haushalt hinzufügen'), findsOneWidget);
    },
  );

  testWidgets('K48: Privat shows private entries, its hint and add button', (
    tester,
  ) async {
    await _pumpShared(tester);
    await tapAndSettle(tester, _scope('private'));

    expect(tileOf('Deo'), findsOneWidget);
    expect(tileOf('Milch'), findsNothing);
    expect(find.text('Nur du siehst diese Liste.'), findsOneWidget);
    expect(textIn(_addButton, 'Privat hinzufügen'), findsOneWidget);
  });

  testWidgets('K48: Beide shows both lists, its hint and add button', (
    tester,
  ) async {
    await _pumpShared(tester);
    await tapAndSettle(tester, _scope('both'));

    expect(tileOf('Deo'), findsOneWidget);
    expect(tileOf('Milch'), findsOneWidget);
    expect(
      find.text('Beide Listen zusammen, für einen Gang durch den Laden.'),
      findsOneWidget,
    );
    expect(textIn(_addButton, 'Artikel hinzufügen'), findsOneWidget);
  });

  testWidgets('K49: private entries carry a lock in Beide', (tester) async {
    await _pumpShared(tester);
    await tapAndSettle(tester, _scope('both'));

    final lock = find.byIcon(Icons.lock_outline_rounded);
    expect(find.descendant(of: tileOf('Deo'), matching: lock), findsOneWidget);
    expect(find.descendant(of: tileOf('Milch'), matching: lock), findsNothing);
  });

  testWidgets('K50: a private entry lands only on the private list', (
    tester,
  ) async {
    await _pumpShared(tester);
    await tapAndSettle(tester, _scope('private'));

    await openAddSheet(tester);
    await typeAndSubmit(tester, 'Proteinriegel');
    await tapAndSettle(
      tester,
      find.byKey(ShoppingListPageKeys.addSheetDoneButton),
    );

    expect(find.text('Privat · 4'), findsOneWidget);
    expect(find.text('Haushalt · 6'), findsOneWidget);
    await tapAndSettle(tester, _scope('household'));
    expect(find.text('Proteinriegel'), findsNothing);
  });

  testWidgets('K51: alone in the household there is no switch and all show', (
    tester,
  ) async {
    useTallScreen(tester);
    await pumpShoppingPage(tester, items: _shared);

    expect(find.byKey(ShoppingListPageKeys.scopeBar), findsNothing);
    expect(find.textContaining('Haushalt ·'), findsNothing);
    expect(find.textContaining('Privat ·'), findsNothing);
    expect(find.textContaining('Beide ·'), findsNothing);
    expect(tileOf('Milch'), findsOneWidget);
    expect(tileOf('Deo'), findsOneWidget);
  });

  testWidgets('K54: in Beide a new item goes to the household list', (
    tester,
  ) async {
    await _pumpShared(tester);
    await tapAndSettle(tester, _scope('both'));

    await openAddSheet(tester);
    await typeAndSubmit(tester, 'Joghurt');
    await tapAndSettle(
      tester,
      find.byKey(ShoppingListPageKeys.addSheetDoneButton),
    );

    expect(find.text('Haushalt · 7'), findsOneWidget);
    expect(find.text('Privat · 3'), findsOneWidget);
    final tile = find.ancestor(
      of: find.text('Joghurt'),
      matching: find.byType(ShoppingListEntryTile),
    );
    expect(tile, findsOneWidget);
    expect(
      find.descendant(
        of: tile,
        matching: find.byIcon(Icons.lock_outline_rounded),
      ),
      findsNothing,
    );
  });

  testWidgets('K55: a button switches between Nach Regal and A–Z', (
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
    final button = find.byKey(ShoppingListPageKeys.orderButton);
    expect(button, findsOneWidget);

    await tapAndSettle(tester, button);

    expect(shelfHeadingsInOrder(tester), isEmpty);
    expect(tilesInReadingOrder(tester, ['Milch', 'Bananen', 'Brot']), [
      'Bananen',
      'Brot',
      'Milch',
    ]);

    await tapAndSettle(tester, button);

    expect(shelfHeadingsInOrder(tester), [
      'obst & gemüse',
      'brot & backwaren',
      'kühlregal',
    ]);
    expect(isAbove(tester, tileOf('Bananen'), tileOf('Brot')), true);
    expect(isAbove(tester, tileOf('Brot'), tileOf('Milch')), true);
  });
}
