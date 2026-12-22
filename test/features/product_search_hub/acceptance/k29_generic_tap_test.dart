// K29 for generic foods: a tap on a generic row, outside its plus, in the ways
// in Essen, Kombinieren and Vorrat. The page for that one food starts at what
// the plus would take (K23, K33, K36), and while collecting the food joins.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/domain/inventory_item.dart';
import 'package:yamt/features/inventory/presentation/'
    'inventory_stock_add_page.dart';

import 'collect_scenario.dart';
import 'generic_scenario.dart';
import 'search_hub_harness.dart';
import 'search_hub_scenario.dart';

const _amountFieldKey = Key('eat_page_amount_field');
const _diaryButtonKey = Key('eat_page_diary_button');
const _confirmKey = Key('inventory_item_amount_dialog_confirm_button');

/// Taps the button of the eat page that eats.
Future<void> confirmEatPage(WidgetTester tester) async {
  final button = find.byKey(_confirmKey).evaluate().isNotEmpty
      ? find.byKey(_confirmKey)
      : find.byKey(_diaryButtonKey);
  expect(button, findsOneWidget, reason: 'the eat page has its button');
  await tester.tap(button);
  await settle(tester);
}

/// Taps the row of [name], outside its plus, and lets the page open.
Future<void> tapRow(WidgetTester tester, String name) async {
  expect(rowOf(name), findsOneWidget, reason: 'the row $name stands there');
  await tester.tap(
    find.descendant(of: rowOf(name), matching: find.text(name)).first,
  );
  await settle(tester);
}

/// The number the amount field of the eat page holds.
double eatPageAmount(WidgetTester tester) {
  expect(find.byKey(_amountFieldKey), findsOneWidget, reason: 'the eat page');
  final inside = find.descendant(
    of: find.byKey(_amountFieldKey),
    matching: find.byType(EditableText),
  );
  final field = inside.evaluate().isNotEmpty
      ? inside.first
      : find.byKey(_amountFieldKey);
  final text = tester.widget<EditableText>(field).controller.text;
  return double.parse(text.replaceAll(',', '.'));
}

Future<CollectApp> _openEssen(WidgetTester tester) async =>
    await openCollecting(
      tester,
      essen,
      off: await serverWith(
        eaten: [serverApfel, serverReisGekocht, serverReisRoh, serverZimt],
        perWord: true,
      ),
    );

Future<CollectApp> _openVorrat(WidgetTester tester) async =>
    await openCollecting(
      tester,
      ways['Vorrat']!,
      off: await serverWith(raw: [serverApfel, serverMehl], perWord: true),
    );

void main() {
  group('K29 Essen: the page of one generic food', () {
    for (final (word, row, grams) in [
      ('Apfel', 'Apfel', 90.0),
      ('Reis', 'Reis, gekocht', 160.0),
      ('Zimt', 'Zimt', 8.0),
    ]) {
      searchTest('K29: Essen: a tap on $row opens the eat page at $grams g', (
        tester,
      ) async {
        await _openEssen(tester);
        await typeSearch(tester, word);
        await tapRow(tester, row);

        expect(eatPageAmount(tester), grams);
      });
    }

    searchTest('K29: Essen: eating Apfel from its page writes Apfel 90 g in '
        'the diary and closes the search', (tester) async {
      final app = await _openEssen(tester);
      await typeSearch(tester, 'Apfel');
      await tapRow(tester, 'Apfel');
      await confirmEatPage(tester);

      expect(app.diary.entries.map((e) => e.name), ['Apfel']);
      expect(app.diary.entries.single.consumedAmount, 90);
      expect(find.byKey(openPageButtonKey), findsOneWidget);
    });

    searchTest('K29: Essen, collecting: the page of Reis, gekocht starts at '
        '160 g and the food joins the collection', (tester) async {
      final app = await _openEssen(tester);
      await typeSearch(tester, 'Apfel');
      await collect(tester, 'Apfel');
      await typeSearch(tester, 'Reis');
      await tapRow(tester, 'Reis, gekocht');

      expect(eatPageAmount(tester), 160);
      await confirmEatPage(tester);

      expect(barOf(2), findsWidgets, reason: 'Apfel and Reis are collected');
      expect(find.text('Reis, gekocht, 160 g'), findsOneWidget);
      expect(app.diary.entries, isEmpty, reason: 'nothing is saved yet');
    });
  });

  group('K29 Kombinieren: the page of one generic food', () {
    searchTest('K29: Kombinieren: a tap on Apfel opens the eat page at 90 g', (
      tester,
    ) async {
      await openCollecting(
        tester,
        ways['Kombinieren']!,
        off: await serverWith(eaten: [serverApfel], perWord: true),
      );
      await typeSearch(tester, 'Apfel');
      await tapRow(tester, 'Apfel');

      expect(eatPageAmount(tester), 90);
    });
  });

  group('K29 Vorrat: the page of one generic food', () {
    searchTest('K29: Vorrat: a tap on Apfel opens the page with 1 Stück, '
        'and it goes into the Vorrat as one piece of 125 g', (tester) async {
      final app = await _openVorrat(tester);
      await typeSearch(tester, 'Apfel');
      await tapRow(tester, 'Apfel');

      expect(find.byKey(InventoryStockAddPage.confirmKey), findsOneWidget);
      await tester.tap(find.byKey(InventoryStockAddPage.confirmKey));
      await settle(tester);

      final apples = app.vorrat.items.single;
      expect(apples.name, 'Apfel');
      expect(apples.amountUnit, InventoryAmountUnit.piece);
      expect(apples.currentAmount / apples.amountScale, 1);
      expect(apples.servingQuantity, 125);
      expect(apples.genericFood, isNotNull, reason: 'still a generic food');
    });

    searchTest('K29: Vorrat: a tap on Mehl asks "Wie viel Mehl?" first; '
        '"1 kg" then opens the page, and 1000 g go into the Vorrat', (
      tester,
    ) async {
      final app = await _openVorrat(tester);
      await typeSearch(tester, 'Mehl');
      await tapRow(tester, 'Mehl');

      expect(find.text('Wie viel Mehl?'), findsOneWidget);
      expect(find.byKey(InventoryStockAddPage.confirmKey), findsNothing);
      await tester.tap(find.text('1 kg'));
      await settle(tester);
      await tester.tap(find.text('Dazunehmen'));
      await settle(tester);

      expect(find.byKey(InventoryStockAddPage.confirmKey), findsOneWidget);
      await tester.tap(find.byKey(InventoryStockAddPage.confirmKey));
      await settle(tester);
      final flour = app.vorrat.items.single;
      expect(flour.name, 'Mehl');
      expect(flour.amountUnit, InventoryAmountUnit.gram);
      expect(flour.currentAmount, 1000);
    });

    searchTest('K29: Vorrat: closing the question for Mehl opens no page', (
      tester,
    ) async {
      final app = await _openVorrat(tester);
      await typeSearch(tester, 'Mehl');
      await tapRow(tester, 'Mehl');
      await phoneBack(tester);

      expect(find.text('Wie viel Mehl?'), findsNothing);
      expect(find.byKey(InventoryStockAddPage.confirmKey), findsNothing);
      expect(app.vorrat.items, isEmpty);
    });
  });
}
