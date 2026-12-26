import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/meal_type.dart';
import 'package:yamt/features/inventory/domain/inventory_item_eat_request.dart';
import 'package:yamt/features/inventory/domain/inventory_receipt_manual_product_models.dart';
import 'package:yamt/features/inventory/presentation/controllers/inventory_item_combine_controller.dart';

import 'combine_harness.dart';
import 'meal_edit_harness.dart';

// Source: K155 in the criteria of the inventory feature (#1062): a number the
// food cannot take shows a message under the row, and the row goes back to
// the amount it had when the field opened. Setup of the meal editor: "Mehl"
// 100 g and "Mehl" 50 g from one Vorrat item, 50 g left in it, so the 100 g
// one takes 150 g at most.

const _invalid = 'Bitte gültige Zahlen eingeben.';
const _only150 = 'Nur noch 150 g da.';
const _only250 = 'Nur noch 250 g da.';

Future<MealEditApp> _pump(WidgetTester tester) async {
  final app = await pumpMealEdit(
    tester,
    items: [flour('mehl', 200)],
    rows: [
      (name: 'Mehl', grams: 100, from: ['mehl']),
      (name: 'Mehl', grams: 50, from: ['mehl']),
    ],
  );
  await openEditor(tester);
  await openAmountField(tester, 0);
  return app;
}

typedef _Case = ({
  String name,
  List<String> states,
  String? message,
  String row,
});

void main() {
  final cases = <_Case>[
    (name: '120', states: digitByDigit('120'), message: null, row: '120 g'),
    (name: '0', states: ['0'], message: _invalid, row: '100 g'),
    (name: 'only ","', states: [','], message: _invalid, row: '100 g'),
    (name: '151', states: digitByDigit('151'), message: _only150, row: '100 g'),
    (
      name: '120, then 151 in one go',
      states: [...digitByDigit('120'), '151'],
      message: _only150,
      row: '100 g',
    ),
    (
      name: '120,4',
      states: ['1', '12', '120', '120,', '120,4'],
      message: null,
      row: '120 g',
    ),
    (
      name: '120, then deleted digit by digit',
      states: [...digitByDigit('120'), '12', '1', ''],
      message: null,
      row: '100 g',
    ),
    (
      name: '151 then 120 (the message goes)',
      states: [...digitByDigit('151'), '120'],
      message: null,
      row: '120 g',
    ),
  ];

  for (final c in cases) {
    testWidgets('K155: I type ${c.name}: ${c.message ?? 'no message'}, the '
        'row shows ${c.row}', (tester) async {
      final app = await _pump(tester);

      await typeStates(tester, 0, c.states);

      expect(messageUnderRow(tester, 0), c.message);
      expect(amountInRow(0, c.row), findsOneWidget);
      await saveEditor(tester);
      expect(storedIngredients(app).first, '${c.row} Mehl');
    });
  }

  testWidgets('K155: 120,4 stays "120,4" in the field', (tester) async {
    await _pump(tester);

    await typeStates(tester, 0, ['1', '12', '120', '120,', '120,4']);

    expect(amountFieldText(tester, 0), '120,4');
  });

  testWidgets('K155: 120, close the row, open it again, then 151: the '
      'message, the row keeps 120 g', (tester) async {
    final app = await _pump(tester);
    await typeStates(tester, 0, digitByDigit('120'));
    await closeRow(tester, 0);
    await openAmountField(tester, 0);

    await typeStates(tester, 0, digitByDigit('151'));

    expect(messageUnderRow(tester, 0), _only150);
    expect(amountInRow(0, '120 g'), findsOneWidget);
    await saveEditor(tester);
    expect(storedIngredients(app).first, '120 g Mehl');
  });

  testWidgets('K155: after the field was emptied, closing the row shows '
      '"100" again when it opens', (tester) async {
    await _pump(tester);
    await typeStates(tester, 0, [...digitByDigit('120'), '12', '1', '']);

    await closeRow(tester, 0);
    await openAmountField(tester, 0);

    expect(amountFieldText(tester, 0), '100');
  });

  testWidgets('K155: the app never changes the number I typed while I type '
      '(a wrong number stays in the field)', (tester) async {
    await _pump(tester);

    await typeStates(tester, 0, digitByDigit('151'));

    expect(amountFieldText(tester, 0), '151');
  });

  testWidgets('K155: 180 shows "Nur noch 150 g da."; the x of the other row '
      'clears the message, the field, and the limit grows', (tester) async {
    final app = await _pump(tester);
    await typeStates(tester, 0, digitByDigit('180'));
    expect(messageUnderRow(tester, 0), _only150);
    expect(amountInRow(0, '100 g'), findsOneWidget);

    await removeEditorRow(tester, 1);

    expect(editorRows, findsOneWidget);
    expect(messageUnderRow(tester, 0), isNull, reason: 'message gone');
    expect(amountFieldOfRow(0), findsNothing, reason: 'no field open');
    expect(amountInRow(0, '100 g'), findsOneWidget);
    await openAmountField(tester, 0);
    expect(amountFieldText(tester, 0), '100');
    await typeStates(tester, 0, digitByDigit('180'));
    expect(messageUnderRow(tester, 0), isNull, reason: '180 is taken now');
    expect(amountInRow(0, '180 g'), findsOneWidget);
    await saveEditor(tester);
    expect(storedIngredients(app), ['180 g Mehl']);
  });

  testWidgets('K155: a food made only for the cooking above its limit shows '
      '"Bitte gültige Zahlen eingeben."', (tester) async {
    final app = await pumpMealEdit(
      tester,
      items: [
        flour('pap', 6, name: 'Paprikapulver').copyWith(neverStocked: true),
      ],
      rows: [
        (name: 'Paprikapulver', grams: 6, from: ['pap']),
      ],
    );
    expect(app.meal.components, hasLength(1));
    await openEditor(tester);
    await openAmountField(tester, 0, name: 'Paprikapulver');

    await typeStates(tester, 0, digitByDigit('100000'));

    expect(messageUnderRow(tester, 0), _invalid);
    expect(amountInRow(0, '6 g'), findsOneWidget);
  });

  group('Kombinieren', () {
    Future<CombineApp> open(WidgetTester tester) => pumpCombine(tester);

    Future<void> type(WidgetTester tester, List<String> states) =>
        combineType(tester, 'reis', states);

    final refused = <(String, List<String>, String)>[
      ('300 digit by digit', ['3', '30', '300'], _only250),
      ('999', ['9', '99', '999'], _only250),
      ('0', ['0'], _invalid),
      ('only ","', [','], _invalid),
    ];

    for (final (name, states, message) in refused) {
      testWidgets('K155: $name: "$message" and the amount from opening', (
        tester,
      ) async {
        final app = await open(tester);

        await type(tester, states);

        expect(
          find.descendant(of: combineRow('reis'), matching: find.text(message)),
          findsOneWidget,
        );
        expect(app.amountOf('reis'), 125);
        expect(
          find.descendant(of: combineRow('reis'), matching: find.text('125 g')),
          findsOneWidget,
        );
      });
    }

    testWidgets('K155: a food found by search above its limit shows '
        '"$_invalid": nothing of it lies in the Vorrat', (tester) async {
      final app = await open(tester);
      final bread = app.picks.first.item.copyWith(id: 'brot', name: 'Brot');
      app.container
          .read(inventoryItemCombineControllerProvider('oats').notifier)
          .add(
            bread,
            InventoryItemEatRequest(
              inventoryAmount: 100,
              loggedAt: DateTime(2026, 10, 12, 12),
              mealType: MealType.lunch,
            ),
            searchResult: InventoryReceiptManualProductResult(
              item: bread,
              action: InventoryReceiptManualProductAction.eatNow,
            ),
          );
      await tester.pumpAndSettle();

      await combineType(tester, 'brot', ['1500']);

      expect(
        find.descendant(of: combineRow('brot'), matching: find.text(_invalid)),
        findsOneWidget,
      );
      expect(app.amountOf('brot'), 100);
    });

    testWidgets('K155: "250" deleted digit by digit leaves the food at its '
        'amount from opening, not at 2 g, with no text', (tester) async {
      final app = await open(tester);

      await type(tester, ['2', '25', '250', '25', '2', '']);

      expect(app.amountOf('reis'), 125);
      expect(find.text(_invalid), findsNothing);
    });
  });
}
