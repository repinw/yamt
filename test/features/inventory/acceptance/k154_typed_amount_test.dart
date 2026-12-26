import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_meal_table.dart';

import 'acceptance_harness.dart' show settle;
import 'combine_harness.dart';
import 'eat_head_handles.dart';
import 'meal_edit_harness.dart';

// Source: K154 in the criteria of the inventory feature (#1062, issue #903):
// a typed amount changes the row and the totals at once; the limits stay.
// Common setup of the meal editor: "Mehl" 100 g and "Mehl" 50 g from one
// Vorrat item, 50 g left in it. The Vorrat food has 67 kcal per 100 g.

Future<MealEditApp> _pump(WidgetTester tester) => pumpMealEdit(
  tester,
  items: [flour('mehl', 200)],
  rows: [
    (name: 'Mehl', grams: 100, from: ['mehl']),
    (name: 'Mehl', grams: 50, from: ['mehl']),
  ],
);

/// The texts of the nutrition table of the meal.
List<String> _tableTexts(WidgetTester tester) => [
  for (final text in tester.widgetList<Text>(
    find.descendant(
      of: find.byKey(EatMealTable.tableKey),
      matching: find.byType(Text),
    ),
  ))
    text.data ?? text.textSpan?.toPlainText() ?? '',
];

void main() {
  group('the meal editor', () {
    testWidgets('K154: 120 into the 100 g one: at once, before the field '
        'closes, the row shows 120 g with its kcal and the totals count '
        '120 g; the 50 g one stays', (tester) async {
      await _pump(tester);
      await openEditor(tester);
      final tableBefore = _tableTexts(tester);
      await openAmountField(tester, 0);

      await typeStates(tester, 0, digitByDigit('120'));

      expect(amountInRow(0, '120 g'), findsOneWidget);
      expect(amountInRow(0, '80 kcal'), findsOneWidget, reason: '67 x 1,2');
      expect(amountInRow(1, '50 g'), findsOneWidget, reason: 'unchanged');
      final tableTyping = _tableTexts(tester);
      expect(tableTyping, isNot(tableBefore), reason: 'the totals count 120 g');
      await closeRow(tester, 0);
      expect(_tableTexts(tester), tableTyping, reason: 'no change on close');
    });

    testWidgets('K154: 150 into the 100 g one: 150 g is taken', (tester) async {
      final app = await _pump(tester);
      await openEditor(tester);
      await openAmountField(tester, 0);

      await typeStates(tester, 0, digitByDigit('150'));

      expect(amountInRow(0, '150 g'), findsOneWidget);
      await saveEditor(tester);
      expect(storedIngredients(app), ['150 g Mehl', '50 g Mehl']);
    });

    testWidgets('K154: 130 into the 100 g one, then 70 into the 50 g one: '
        '70 g is taken', (tester) async {
      final app = await _pump(tester);
      await openEditor(tester);
      await openAmountField(tester, 0);
      await typeStates(tester, 0, digitByDigit('130'));
      await openAmountField(tester, 1);

      await typeStates(tester, 1, digitByDigit('70'));

      expect(amountInRow(0, '130 g'), findsOneWidget);
      expect(amountInRow(1, '70 g'), findsOneWidget);
      await saveEditor(tester);
      expect(storedIngredients(app), ['130 g Mehl', '70 g Mehl']);
      expect(app.stock('mehl'), 0);
    });

    testWidgets('K154: 130 into the 100 g one, then 71 into the 50 g one: '
        '71 is too much', (tester) async {
      await _pump(tester);
      await openEditor(tester);
      await openAmountField(tester, 0);
      await typeStates(tester, 0, digitByDigit('130'));
      await openAmountField(tester, 1);

      await typeStates(tester, 1, digitByDigit('71'));

      expect(amountInRow(1, '50 g'), findsOneWidget, reason: 'stays');
      expect(messageUnderRow(tester, 1), 'Nur noch 70 g da.');
      expect(amountInRow(0, '130 g'), findsOneWidget);
    });
  });

  group('Kombinieren', () {
    Future<int> mealKcal(WidgetTester tester) async =>
        int.parse(stripText(tester, eatHeadStrip).split(' ').first);

    testWidgets('K154: a typed amount changes the second line, the head and '
        'the table at once', (tester) async {
      await pumpCombine(tester);
      final kcalBefore = await mealKcal(tester);
      await combineType(tester, 'reis', ['1', '13', '137']);

      expect(
        find.descendant(of: combineRow('reis'), matching: find.text('137 g')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: combineRow('reis'),
          matching: find.text('274 kcal'),
        ),
        findsOneWidget,
      );
      expect(await mealKcal(tester), kcalBefore + 24, reason: '12 g more');
      expect(find.byKey(EatMealTable.tableKey), findsOneWidget);
    });

    testWidgets('K154: the largest amount stays the stock: 250 g go, 251 does '
        'not', (tester) async {
      final app = await pumpCombine(tester);
      await combineType(tester, 'reis', ['2', '25', '250']);
      expect(app.amountOf('reis'), 250);
      tester.testTextInput.enterText('251');
      await tester.pump();

      expect(app.amountOf('reis'), 125, reason: 'back to the opening amount');
    });

    testWidgets('K154: a typed "37,5" stays in the field while the food takes '
        '38 g with the values of 38 g', (tester) async {
      final app = await pumpCombine(tester);
      await combineType(tester, 'reis', ['3', '37', '37,', '37,5']);
      await settle(tester);

      expect(
        tester.widget<TextField>(combineField('reis')).controller!.text,
        '37,5',
      );
      expect(app.amountOf('reis'), 38);
      expect(
        find.descendant(of: combineRow('reis'), matching: find.text('38 g')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: combineRow('reis'), matching: find.text('76 kcal')),
        findsOneWidget,
      );
    });
  });
}
