// K152 of lib/features/inventory/CRITERIA.md (#1062): the diary entry of a
// cooked meal carries every value its eat page showed, minimums with "mind.".
// The expected numbers are the K152 table.
import 'package:flutter_test/flutter_test.dart';

import 'k152_harness.dart';

Future<void> _check(
  WidgetTester tester,
  MealAmount amount,
  Map<String, String> expected,
) async {
  final eaten = await eatSkyrMitHafer(tester, amount);
  expectTable(eaten.page, expected, 'eat page');
  expectTable(
    await entryPageValues(tester, eaten.entry),
    expected,
    'entry page',
  );
}

void main() {
  testWidgets('K152: 1 "Portion (150 g)" of Skyr mit Hafer: the entry shows '
      'every value of the eat page, Ballaststoffe "mind. 5 g"', (tester) async {
    await _check(tester, MealAmount.onePortion, onePortion);
  });

  testWidgets('K152: 2 "Portion (150 g)": the entry shows every value, '
      'Ballaststoffe "mind. 10 g"', (tester) async {
    await _check(tester, MealAmount.twoPortions, twoPortions);
  });

  testWidgets('K152: "Gramm", 60: the entry shows every value for 60 g, '
      'Ballaststoffe "mind. 2 g"', (tester) async {
    await _check(tester, MealAmount.sixtyGrams, sixtyGrams);
  });
}
