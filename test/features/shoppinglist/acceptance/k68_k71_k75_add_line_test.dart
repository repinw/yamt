import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_suggestion.dart';
import 'package:yamt/features/shoppinglist/presentation/widgets/shopping_list_page_keys.dart';

import 'acceptance_harness.dart';

Finder get _addButton => find.byKey(ShoppingListPageKeys.addButton);

void main() {
  testWidgets('K68: Artikel hinzufügen grows into the add line', (
    tester,
  ) async {
    useTallScreen(tester);
    await pumpShoppingPage(
      tester,
      items: [entry('Brot', isDone: true), entry('Milch'), entry('Eier')],
      suggestions: const AsyncData([
        ShoppingSuggestion(name: 'Skyr', isOutOfStock: true),
      ]),
    );
    final buttonCenter = tester.getCenter(_addButton);
    expect(textWords('Liste · 2'), findsOneWidget);
    expect(textWords('Nach Regal'), findsOneWidget);

    await openAddLine(tester);

    expect(addLine, findsOneWidget);
    expect(addInput, findsOneWidget);
    expect(_addButton, findsNothing, reason: 'the button became the line');
    expect(
      (tester.getCenter(addInput).dy - buttonCenter.dy).abs(),
      lessThan(40),
      reason: 'the line stands where the button stood',
    );
    expect(tester.testTextInput.isVisible, isTrue, reason: 'keyboard opens');
    expect(textWords('Liste · 2'), findsNothing, reason: 'tabs are hidden');
    expect(textWords('Vorschläge · 1'), findsNothing);
    expect(find.byKey(ShoppingListPageKeys.finishButton), findsOneWidget);
    // K70 (user decision 2026-12-04): "Import" replaces "Nach Regal".
    expect(textWords('Import'), findsOneWidget);
    expect(textWords('Nach Regal'), findsNothing);
    expect(sheetOrDialogOpen(), isFalse);

    await typeInAddField(tester, 'ban');
    expect(addLineRow('Bananen'), findsOneWidget);
    expect(
      isAbove(tester, addLineRow('Bananen'), addInput),
      isTrue,
      reason: 'the hits stand above the input',
    );

    await closeAddLine(tester);
    expect(textWords('Liste · 2'), findsOneWidget);
    expect(textWords('Vorschläge · 1'), findsOneWidget);
    expect(textWords('Nach Regal'), findsOneWidget);
    expect(textWords('Import'), findsNothing);
  });

  group('K69: comma and Enter add the first hit', () {
    testWidgets('K69: "Banane," adds Bananen at once', (tester) async {
      final app = await pumpShoppingPage(tester);
      await openAddLine(tester);

      await typeInAddField(tester, 'Banane,');

      final bananas = await app.storedNamed('Bananen');
      expect(bananas, isNotNull);
      expect(bananas!.quantity, 1);
      expect(await app.storedNamed('Banane'), isNull);
      expect(addedLabel('Bananen'), findsOneWidget);
      expect(addInputText(tester), isEmpty);
    });

    testWidgets('K69: "Banane, Gurke", then Enter adds both', (tester) async {
      final app = await pumpShoppingPage(tester);
      await openAddLine(tester);

      await typeAndSubmit(tester, 'Banane, Gurke');

      expect(await app.storedNamed('Bananen'), isNotNull);
      expect(await app.storedNamed('Gurke'), isNotNull);
      expect(await app.storedNamed('Banane'), isNull);
      expect(addedLabel('Bananen'), findsOneWidget);
      expect(addedLabel('Gurke'), findsOneWidget);
    });

    testWidgets('K69: "Banane", then Enter adds Bananen, not Banane', (
      tester,
    ) async {
      final app = await pumpShoppingPage(tester);
      await openAddLine(tester);

      await typeAndSubmit(tester, 'Banane');

      expect(await app.storedNamed('Bananen'), isNotNull);
      expect(await app.storedNamed('Banane'), isNull);
    });

    testWidgets('K69: "Zaubertrank", then Enter adds an own entry', (
      tester,
    ) async {
      useTallScreen(tester);
      final app = await pumpShoppingPage(tester);
      await openAddLine(tester);

      await typeAndSubmit(tester, 'Zaubertrank');

      expect(await app.storedNamed('Zaubertrank'), isNotNull);
      expect(shelfHeading('Sonstiges'), findsOneWidget);
      expect(
        isAbove(tester, shelfHeading('Sonstiges'), tileOf('Zaubertrank')),
        isTrue,
      );
    });

    testWidgets('K69: Enter with an empty input adds nothing', (tester) async {
      final app = await pumpShoppingPage(tester);
      await openAddLine(tester);

      await tester.testTextInput.receiveAction(TextInputAction.done);
      await settle(tester);

      expect(await app.stored(), isEmpty);
    });
  });

  group('K70: Import takes the place of the sort button in the head', () {
    final order = find.byKey(ShoppingListPageKeys.orderButton);
    final import = find.byKey(ShoppingListPageKeys.importButton);

    // "Import" stands where the sort button stood: the same row of the head,
    // not in the bottom row with the input line and "Fertig".
    void expectInPlaceOf(WidgetTester tester, Offset sortCenter) {
      expect(import, findsOneWidget);
      expect(
        (tester.getCenter(import).dy - sortCenter.dy).abs(),
        lessThan(8),
        reason: 'Import stands in the row of the sort button',
      );
      expect(
        isAbove(tester, import, addLine),
        isTrue,
        reason: 'Import is not in the bottom row',
      );
    }

    testWidgets('K70: Import replaces Nach Regal while the line is open, '
        'nothing ticked', (tester) async {
      useTallScreen(tester);
      await pumpShoppingPage(
        tester,
        items: [for (var i = 1; i <= 3; i++) entry('Artikel $i')],
      );
      expect(textWords('Nach Regal'), findsOneWidget);
      expect(import, findsNothing);
      expect(textWords('Import'), findsNothing);
      final sortCenter = tester.getCenter(order);

      await openAddLine(tester);

      expect(order, findsNothing);
      expect(textWords('Nach Regal'), findsNothing);
      expect(textWords('Import'), findsOneWidget);
      expectInPlaceOf(tester, sortCenter);
      expect(find.byKey(ShoppingListPageKeys.finishButton), findsNothing);

      await tapAndSettle(tester, textWords('Import'));
      expect(textWords('Liste importieren'), findsWidgets);
    });

    testWidgets('K70: with one entry ticked Import is in the head and the '
        'bottom row holds the line and Fertig', (tester) async {
      useTallScreen(tester);
      await pumpShoppingPage(
        tester,
        items: [entry('Brot', isDone: true), entry('Milch')],
      );
      final sortCenter = tester.getCenter(order);

      await openAddLine(tester);

      expectInPlaceOf(tester, sortCenter);
      expect(find.text('Fertig'), findsOneWidget);
      expect(
        (tester.getCenter(find.text('Fertig')).dy -
                tester.getCenter(addInput).dy)
            .abs(),
        lessThan(60),
        reason: 'Fertig stands beside the line',
      );
      expect(
        (tester.getCenter(import).dy - tester.getCenter(find.text('Fertig')).dy)
            .abs(),
        greaterThan(100),
        reason: 'Import is not beside or above Fertig in the bottom row',
      );
    });

    testWidgets('K70: closing the line brings Nach Regal back and Import '
        'goes', (tester) async {
      useTallScreen(tester);
      await pumpShoppingPage(
        tester,
        items: [for (var i = 1; i <= 3; i++) entry('Artikel $i')],
      );
      await openAddLine(tester);

      await closeAddLine(tester);

      expect(textWords('Nach Regal'), findsOneWidget);
      expect(order, findsOneWidget);
      expect(import, findsNothing);
      expect(textWords('Import'), findsNothing);
    });

    testWidgets('K70: sorted A-Z Import replaces the sort button too '
        '(session decision 2026-12-04)', (tester) async {
      useTallScreen(tester);
      await pumpShoppingPage(
        tester,
        items: [for (var i = 1; i <= 3; i++) entry('Artikel $i')],
      );
      await tapAndSettle(tester, order);
      expect(textWords('A–Z'), findsOneWidget);
      final sortCenter = tester.getCenter(order);

      await openAddLine(tester);

      expect(order, findsNothing);
      expect(textWords('A–Z'), findsNothing);
      expectInPlaceOf(tester, sortCenter);

      await closeAddLine(tester);

      expect(textWords('A–Z'), findsOneWidget);
      expect(import, findsNothing);
    });
  });

  testWidgets('K71: adding from the tab Favoriten goes to Liste first', (
    tester,
  ) async {
    useTallScreen(tester);
    final app = await pumpShoppingPage(
      tester,
      items: [
        entry('Tomaten', isFavorite: true, isArchived: true),
        entry('Milch'),
      ],
    );
    await openTab(tester, 'Favoriten · 1');

    await openAddLine(tester);

    expect(addInput, findsOneWidget);
    expect(tileOf('Milch'), findsOneWidget, reason: 'the tab Liste is picked');
    expect(
      tileOf('Tomaten'),
      findsNothing,
      reason: 'no favorite tile on the tab Liste',
    );

    await typeAndSubmit(tester, 'Zaubertrank');

    final potion = await app.storedNamed('Zaubertrank');
    expect(potion, isNotNull);
    expect(potion!.isOpen, isTrue);
    expect(potion.isFavorite, isFalse);
    expect(tileOf('Zaubertrank'), findsOneWidget);
  });

  testWidgets('K75: typing an item already on the list raises its quantity', (
    tester,
  ) async {
    final app = await pumpShoppingPage(
      tester,
      items: [entry('Milch', quantity: 2)],
    );
    await openAddLine(tester);

    await typeAndSubmit(tester, 'Milch');

    final milk = (await app.stored()).where((item) => item.name == 'Milch');
    expect(milk, hasLength(1));
    expect(milk.single.quantity, 3);
    expect(await app.storedNamed('Milchreis'), isNull);
  });
}
