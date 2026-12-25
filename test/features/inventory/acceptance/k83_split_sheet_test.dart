import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/macro_grams.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_pot_weighing.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_pot_weighing_section.dart';

import 'split_harness.dart';

// Source: K83 in lib/features/inventory/CRITERIA.md, section "Anders teilen"
// (#321, Paket 2). The order of kcal, fat, carbs, protein: user 2026-12-23.

/// What the sheet shows for a number: the line under it, the macros in the
/// order fat, carbs, protein, and the button.
typedef _Row = ({
  int number,
  String line,
  String fat,
  String carbs,
  String protein,
  String button,
  bool off,
});

void _expectSheet(_Row row, {String? remainingText}) {
  final text = sheetText;
  expect(shownNumber(), row.number, reason: 'the number');
  expect(text, contains(row.line), reason: 'the line under the number');
  final fat = text.indexOf(row.fat);
  final carbs = text.indexOf(row.carbs);
  final protein = text.indexOf(row.protein);
  expect(fat, isNonNegative, reason: 'the macro "${row.fat}"');
  expect(carbs, isNonNegative, reason: 'the macro "${row.carbs}"');
  expect(protein, isNonNegative, reason: 'the macro "${row.protein}"');
  expect(
    fat < carbs && carbs < protein,
    isTrue,
    reason: 'the order is fat, carbs, protein (user 2026-12-23): $text',
  );
  expect(
    text.indexOf(row.line) < fat,
    isTrue,
    reason: 'kcal come before the macros: $text',
  );
  expect(
    splitButton(row.number),
    findsOneWidget,
    reason: 'the button "${row.button}"',
  );
  if (remainingText != null) {
    expect(text, contains(remainingText));
  }
}

const _rows = <_Row>[
  (
    number: 3,
    line: 'je 631 g · 651 kcal',
    fat: '21 g Fett',
    carbs: '69 g Kohlenh.',
    protein: '45 g Eiweiß',
    button: 'In 3 Portionen teilen',
    off: false,
  ),
  (
    number: 2,
    line: 'je 946 g · 976 kcal',
    fat: '32 g Fett',
    carbs: '104 g Kohlenh.',
    protein: '68 g Eiweiß',
    button: 'In 2 Portionen teilen',
    off: false,
  ),
  (
    number: 6,
    line: 'je 315 g · 325 kcal',
    fat: '11 g Fett',
    carbs: '35 g Kohlenh.',
    protein: '23 g Eiweiß',
    button: 'In 6 Portionen teilen',
    off: false,
  ),
  (
    number: 1,
    line: 'je 1.892 g · 1.952 kcal',
    fat: '64 g Fett',
    carbs: '208 g Kohlenh.',
    protein: '136 g Eiweiß',
    button: 'In 1 Portion teilen',
    off: false,
  ),
  (
    number: 4,
    line: 'je 473 g · 488 kcal',
    fat: '16 g Fett',
    carbs: '52 g Kohlenh.',
    protein: '34 g Eiweiß',
    button: 'In 4 Portionen teilen',
    off: true,
  ),
];

void main() {
  testWidgets('K83: the sheet opens with its title, "4 Portionen sind noch '
      'da.", a close button, "3" and the first line', (tester) async {
    final world = await pumpSplit(tester, meals: [pfanne()]);
    await openMealPage(tester);

    await openSplitSheet(tester);

    final text = sheetText;
    expect(text, contains('Anders teilen'), reason: 'the title');
    expect(text, contains('4 Portionen sind noch da.'));
    expect(
      find.descendant(of: splitSheet, matching: find.byKey(splitCloseKey)),
      findsOneWidget,
      reason: 'the close button',
    );
    expect(
      find.descendant(of: splitSheet, matching: find.byKey(splitLessKey)),
      findsOneWidget,
      reason: '"−"',
    );
    expect(
      find.descendant(of: splitSheet, matching: find.byKey(splitMoreKey)),
      findsOneWidget,
      reason: '"+"',
    );
    _expectSheet(_rows.first);
    expect(text, contains('3 Portionen'), reason: '"Portionen" under "3"');
    expect(world.meal().totalPortions, 4, reason: 'opening changes nothing');
  });

  for (final row in _rows) {
    testWidgets('K83: 4 portions, 1892 g: ${row.number} reads "${row.line}", '
        '"${row.button}"${row.off ? ', off' : ''}', (tester) async {
      final world = await pumpSplit(tester, meals: [pfanne()]);
      await openMealPage(tester);
      await openSplitSheet(tester);

      await chooseNumber(tester, row.number);

      _expectSheet(row);
      if (row.off) {
        await splitTap(tester, splitButton(row.number));
        expect(
          splitSheet,
          findsOneWidget,
          reason: 'an off button does nothing',
        );
        expect(world.meal().totalPortions, 4);
        expect(world.meal().remainingPortions, 4);
      }
    });
  }

  testWidgets('K83: 4 portions, no weight known: 3 reads "je 651 kcal" with '
      'no grams', (tester) async {
    await pumpSplit(tester, meals: [pfanne(weight: null)]);
    await openMealPage(tester);
    await openSplitSheet(tester);

    await chooseNumber(tester, 3);

    _expectSheet((
      number: 3,
      line: 'je 651 kcal',
      fat: '21 g Fett',
      carbs: '69 g Kohlenh.',
      protein: '45 g Eiweiß',
      button: 'In 3 Portionen teilen',
      off: false,
    ));
    expect(sheetText, isNot(contains('je 631')));
    expect(sheetText, isNot(contains(' g · ')), reason: 'no grams');
  });

  testWidgets('K83: a meal cooked as 1 portion: the first number is 1, '
      '"1 Portion ist noch da.", the button is off', (tester) async {
    final world = await pumpSplit(
      tester,
      meals: [pfanne(total: 1, remaining: 1)],
    );
    await openMealPage(tester);

    await openSplitSheet(tester);

    _expectSheet((
      number: 1,
      line: 'je 1.892 g · 1.952 kcal',
      fat: '64 g Fett',
      carbs: '208 g Kohlenh.',
      protein: '136 g Eiweiß',
      button: 'In 1 Portion teilen',
      off: true,
    ), remainingText: '1 Portion ist noch da.');
    await splitTap(tester, splitButton(1));
    expect(splitSheet, findsOneWidget, reason: 'an off button does nothing');
    expect(world.meal().totalPortions, 1);
  });

  testWidgets('K83: a meal cooked as 1 portion: 2 reads "je 946 g · 976 '
      'kcal", "In 2 Portionen teilen"', (tester) async {
    await pumpSplit(tester, meals: [pfanne(total: 1, remaining: 1)]);
    await openMealPage(tester);
    await openSplitSheet(tester);

    await chooseNumber(tester, 2);

    _expectSheet(_rows[1]);
  });

  testWidgets('K83: the first number is one less than the portions there, '
      'at least 1', (tester) async {
    await pumpSplit(tester, meals: [pfanne(total: 6, remaining: 6)]);
    await openMealPage(tester);

    await openSplitSheet(tester);

    expect(shownNumber(), 5);
    expect(sheetText, contains('6 Portionen sind noch da.'));
  });

  testWidgets('K83: "−" is off at 1: the number stays 1', (tester) async {
    await pumpSplit(tester, meals: [pfanne()]);
    await openMealPage(tester);
    await openSplitSheet(tester);
    await chooseNumber(tester, 1);

    await splitTap(
      tester,
      find.descendant(of: splitSheet, matching: find.byKey(splitLessKey)),
    );

    expect(shownNumber(), 1);
  });

  testWidgets('K83: the pot weighed again at 1800 g ("Gewicht ändern"), all '
      '4 there: 3 reads "je 600 g · 651 kcal"', (tester) async {
    final world = await pumpSplit(tester, meals: [pfanne()]);
    await openMealPage(tester);
    await weighAgain(tester, 1800);
    expect(world.meal().remainingNetWeight, 1800);

    await openSplitSheet(tester);
    await chooseNumber(tester, 3);

    expect(sheetText, contains('je 600 g · 651 kcal'));
  });

  testWidgets('K83: the pot weighed on the eat page at 1800 g (the meal '
      'weighed 1892 g when cooked), all 4 there: 3 reads "je 600 g · 651 '
      'kcal"', (tester) async {
    await pumpSplit(
      tester,
      meals: [
        pfanne().copyWith(
          potWeighing: PreparedMealPotWeighing(
            netWeight: 1800,
            weighedAt: DateTime(2026, 11, 25, 11),
            remainingPortions: 4,
          ),
        ),
      ],
    );
    await openMealPage(tester);
    await openSplitSheet(tester);

    await chooseNumber(tester, 3);

    expect(sheetText, contains('je 600 g · 651 kcal'));
  });

  testWidgets('K83: a pot weight typed on the eat page but not saved does '
      'not count: the sheet counts from the stored meal', (tester) async {
    final world = await pumpSplit(
      tester,
      meals: [pfanne().copyWith(potTareWeight: 900)],
    );
    await openMealPage(tester);
    await tester.enterText(find.byKey(EatPotWeighingSection.grossKey), '2700');
    await tester.pump();

    await openSplitSheet(tester);
    await chooseNumber(tester, 3);

    expect(sheetText, contains('4 Portionen sind noch da.'));
    expect(sheetText, contains('je 631 g · 651 kcal'), reason: 'not 600 g');
    await tapSplitButton(tester, 3);
    expect(world.meal().remainingNetWeight, 1892, reason: 'weight kept');
    expect(world.meal().totalPortions, 3);
  });

  testWidgets('K83: grams, kcal and macros are whole numbers', (tester) async {
    await pumpSplit(tester, meals: [pfanne()]);
    await openMealPage(tester);
    await openSplitSheet(tester);

    expect(sheetText, isNot(matches(RegExp(r'\d[.,]\d+ (g|kcal)'))));
  });

  testWidgets('K83: the macro numbers are in the fixed macro colours', (
    tester,
  ) async {
    await pumpSplit(tester, meals: [pfanne()]);
    await openMealPage(tester);
    await openSplitSheet(tester);

    // The colours as everywhere else, darkened on light paper.
    final colors = MacroGrams.textColors(tester.element(splitSheet));
    expect(_colorOf('21'), colors.fat, reason: 'fat');
    expect(_colorOf('69'), colors.carbs, reason: 'carbs');
    expect(_colorOf('45'), colors.protein, reason: 'protein');
  });

  testWidgets('K83: closing the sheet changes nothing', (tester) async {
    final world = await pumpSplit(tester, meals: [pfanne()]);
    await openMealPage(tester);
    await openSplitSheet(tester);
    await chooseNumber(tester, 2);

    await splitTap(
      tester,
      find.descendant(of: splitSheet, matching: find.byKey(splitCloseKey)),
    );

    expect(splitSheet, findsNothing, reason: 'the sheet is closed');
    expect(world.meal(), pfanne(), reason: 'the meal is as it was');
    await expectSplitRow(tester, shown: true, reason: 'the row is still there');
  });
}

/// The colour of the text that holds [number] in the sheet.
Color? _colorOf(String number) {
  for (final element
      in find
          .descendant(of: splitSheet, matching: find.byType(RichText))
          .evaluate()) {
    Color? found;
    (element.widget as RichText).text.visitChildren((span) {
      if (found == null &&
          span is TextSpan &&
          (span.text ?? '').contains(number) &&
          span.style?.color != null) {
        found = span.style!.color;
      }
      return true;
    });
    if (found != null) return found;
  }
  return null;
}
