import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';

import 'acceptance_harness.dart';

Finder get _sheet => find.byType(BottomSheet);

Finder get _plus => find.descendant(
  of: _sheet,
  matching: find.byWidgetPredicate(
    (widget) => widget is Icon && plusIcons.contains(widget.icon),
  ),
);

Finder get _sheetClose => closeIconIn(_sheet);

Future<void> _closeSheet(WidgetTester tester) async {
  expect(_sheetClose, findsOneWidget, reason: 'the sheet has an x at the top');
  await tapAndSettle(tester, _sheetClose);
}

Future<void> _plusTwice(WidgetTester tester) async {
  await tester.tap(_plus);
  await settle(tester);
  await tester.tap(_plus);
  await settle(tester);
}

Future<void> _closeBesideTheSheet(WidgetTester tester) async {
  await tester.tapAt(const Offset(5, 5));
  await settle(tester);
}

void main() {
  testWidgets('K72: plus applies at once, x closes the sheet', (tester) async {
    await pumpShoppingPage(tester, items: [entry('Milch', quantity: 2)]);
    await longPressAndSettle(tester, tileOf('Milch'));

    await tester.tap(_plus);
    await settle(tester);
    await _closeSheet(tester);

    expect(_sheet, findsNothing);
    expect(
      tester
          .widget<Text>(find.byKey(ShoppingListPageKeys.tileQuantity('Milch')))
          .data,
      '3',
    );
  });

  testWidgets('K72: a tap beside the sheet closes it with the count kept', (
    tester,
  ) async {
    await pumpShoppingPage(tester, items: [entry('Milch', quantity: 2)]);
    await longPressAndSettle(tester, tileOf('Milch'));

    await tester.tap(_plus);
    await settle(tester);
    await _closeBesideTheSheet(tester);

    expect(_sheet, findsNothing);
    expect(
      tester
          .widget<Text>(find.byKey(ShoppingListPageKeys.tileQuantity('Milch')))
          .data,
      '3',
    );
  });

  testWidgets('K72: the sheet has no Speichern and no Fertig', (tester) async {
    await pumpShoppingPage(tester, items: [entry('Milch', quantity: 2)]);
    await longPressAndSettle(tester, tileOf('Milch'));

    expect(_sheet, findsOneWidget);
    expect(textIn(_sheet, 'Speichern'), findsNothing);
    expect(textIn(_sheet, 'Fertig'), findsNothing);
  });

  testWidgets('K72: a suggestion gets on the list only with Auf die Liste', (
    tester,
  ) async {
    useTallScreen(tester);
    final app = await pumpShoppingPage(
      tester,
      suggestions: const AsyncData([
        ShoppingSuggestion(name: 'Skyr', isOutOfStock: true),
      ]),
    );
    await openTab(tester, 'Vorschläge · 1');

    await longPressAndSettle(tester, find.text('Skyr').hitTestable());
    await _plusTwice(tester);
    await _closeSheet(tester);

    expect(_sheet, findsNothing);
    expect(await app.storedNamed('Skyr'), isNull);

    await longPressAndSettle(tester, find.text('Skyr').hitTestable());
    await _plusTwice(tester);
    await tapAndSettle(tester, find.text('Auf die Liste'));

    expect(_sheet, findsNothing);
    final skyr = await app.storedNamed('Skyr');
    expect(skyr, isNotNull);
    expect(skyr!.isOpen, isTrue);
    expect(skyr.quantity, 3);
  });

  testWidgets('K72: a favorite gets on the list only with Auf die Liste', (
    tester,
  ) async {
    useTallScreen(tester);
    final app = await pumpShoppingPage(
      tester,
      items: [entry('Tomaten', isFavorite: true, isArchived: true)],
    );
    await openTab(tester, 'Favoriten · 1');

    await longPressAndSettle(tester, find.text('Tomaten').hitTestable());
    await _plusTwice(tester);
    await _closeSheet(tester);

    expect((await app.storedNamed('Tomaten'))!.isOpen, isFalse);

    await longPressAndSettle(tester, find.text('Tomaten').hitTestable());
    await _plusTwice(tester);
    await tapAndSettle(tester, find.text('Auf die Liste'));

    final tomatoes = await app.storedNamed('Tomaten');
    expect(tomatoes!.isOpen, isTrue);
    expect(tomatoes.quantity, 3);
  });

  testWidgets('K73: Als Favorit speichern keeps the sheet open', (
    tester,
  ) async {
    useTallScreen(tester);
    final app = await pumpShoppingPage(
      tester,
      items: [entry('Reis'), entry('Brot', isDone: true)],
    );
    await longPressAndSettle(tester, tileOf('Reis'));

    expect(
      textIn(_sheet, 'Als Favorit speichern'),
      findsOneWidget,
      reason: 'the sheet has the button',
    );
    await tapAndSettle(tester, find.text('Als Favorit speichern'));

    expect(_sheet, findsOneWidget);
    expect(textIn(_sheet, 'Favorit entfernen'), findsOneWidget);
    expect(textIn(_sheet, 'Als Favorit speichern'), findsNothing);

    await tester.tap(_plus);
    await settle(tester);
    await _closeSheet(tester);

    expect(_sheet, findsNothing);
    final rice = await app.storedNamed('Reis');
    expect(rice!.quantity, 2);
    expect(rice.isFavorite, isTrue);

    // Once it is off the list, it stands in the tab Favoriten.
    await tapAndSettle(tester, tileOf('Reis'));
    await tapAndSettle(tester, find.byKey(ShoppingListPageKeys.finishButton));
    await tapAndSettle(
      tester,
      find.byKey(ShoppingListPageKeys.finishConfirmButton),
    );
    await openTab(tester, 'Favoriten · 1');
    expect(find.text('Reis'), findsOneWidget);
  });
}
