import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_pot_weighing.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'prepared_meal_eat_sheet_body.dart';

import 'eat_dock_handles.dart' show dockEnterNumber;
import 'split_harness.dart';

// Source: K84 in lib/features/inventory/CRITERIA.md, section "Anders teilen"
// (#321, Paket 2). Phone only: the second member's phone.
// The header of the table breaks at the dot on two lines (K136): the two
// lines read "1 Portion" and "631 g"; the text of the table joins them.

/// The text of the nutrition table of the eat page.
String _table() =>
    textOf(find.byKey(PreparedMealEatSheetBody.nutritionTableKey));

void main() {
  testWidgets('K84: 4 into 3: the sheet closes, the meal has 3 portions and '
      'its whole food as before', (tester) async {
    final world = await pumpSplit(tester, meals: [pfanne()]);
    await openMealPage(tester);

    await splitInto(tester, 3);

    expect(splitSheet, findsNothing, reason: 'the sheet closes');
    final meal = world.meal();
    expect(meal.totalPortions, 3);
    expect(meal.remainingPortions, 3);
    expect(meal.totalKcal, 1952, reason: 'splitting adds and takes nothing');
    expect(meal.totalFat, 64);
    expect(meal.totalCarbs, 208);
    expect(meal.totalProtein, 136);
    expect(meal.remainingNetWeight, 1892);
  });

  testWidgets('K84: afterwards one portion is 631 g and 651 kcal', (
    tester,
  ) async {
    await pumpSplit(tester, meals: [pfanne()]);
    await openMealPage(tester);

    await splitInto(tester, 3);

    expect(_table(), contains('1 Portion 631 g'));
    expect(_table(), contains('651 kcal'));
  });

  testWidgets('K84: afterwards the amount is 1 portion, also when I had '
      'typed another amount before', (tester) async {
    await pumpSplit(tester, meals: [pfanne()]);
    await openMealPage(tester);
    await dockEnterNumber(tester, '2');
    expect(_table(), contains('2 Portionen'), reason: 'the typed amount');

    await splitInto(tester, 3);

    expect(amountFieldText(tester), '1', reason: 'the amount is 1 portion');
    expect(_table(), contains('1 Portion 631 g'));
    expect(_table(), isNot(contains('2 Portionen')));
  });

  testWidgets('K84: eating 1 portion afterwards: a diary entry of 1 portion '
      'of 3 with 651 kcal, 21 g fat, 69 g carbs, 45 g protein; 2 portions '
      'left', (tester) async {
    final world = await pumpSplit(tester, meals: [pfanne()]);
    await openMealPage(tester);
    await splitInto(tester, 3);

    await eatOnPage(tester);

    final entry = world.diary.entries.single;
    expect(entry.bundleConsumedPortions, 1);
    expect(entry.bundleTotalPortions, 3);
    expect(entry.totalKcal.round(), 651);
    expect(entry.totalFat.round(), 21);
    expect(entry.totalCarbs.round(), 69);
    expect(entry.totalProtein.round(), 45);
    expect(world.meal().remainingPortions, 2);
  });

  testWidgets('K84: "Anders teilen" is there again right after the split, '
      'while all 3 portions are there', (tester) async {
    await pumpSplit(tester, meals: [pfanne()]);
    await openMealPage(tester);

    await splitInto(tester, 3);

    await expectSplitRow(tester, shown: true, reason: 'the row is there again');
  });

  testWidgets('K84: splitting again: 4 into 3, then 3 into 2', (tester) async {
    final world = await pumpSplit(tester, meals: [pfanne()]);
    await openMealPage(tester);
    await splitInto(tester, 3);

    await openSplitSheet(tester);

    expect(sheetText, contains('3 Portionen sind noch da.'));
    expect(sheetText, contains('je 946 g · 976 kcal'), reason: 'first: 2');
    await tapSplitButton(tester, 2);
    expect(world.meal().totalPortions, 2);
    expect(world.meal().remainingNetWeight, 1892);
    expect(world.meal().totalKcal, 1952);
  });

  testWidgets('K84: after the pot was weighed again ("Gewicht ändern") at '
      '1800 g, the split keeps 1800 g and 1952 kcal', (tester) async {
    final world = await pumpSplit(tester, meals: [pfanne()]);
    await openMealPage(tester);
    await weighAgain(tester, 1800);
    expect(world.meal().remainingNetWeight, 1800);

    await splitInto(tester, 3);

    final meal = world.meal();
    expect(meal.totalPortions, 3);
    expect(meal.remainingNetWeight, 1800, reason: 'the weighing is kept');
    expect(meal.totalKcal, 1952);
    expect(_table(), contains('1 Portion 600 g'));
  });

  // Today's editor throws a weighing of the eat page away when the number of
  // portions changes: the weight then falls back to the 1892 g of "Gekocht".
  testWidgets('K84: the pot weighed on the eat page at 1800 g (1892 g when '
      'cooked): the split keeps 1800 g', (tester) async {
    final world = await pumpSplit(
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
    expect(world.meal().remainingNetWeight, 1800);

    await splitInto(tester, 3);

    final meal = world.meal();
    expect(meal.totalPortions, 3);
    expect(meal.remainingNetWeight, 1800, reason: 'not back to 1892 g');
    expect(meal.totalKcal, 1952);
    expect(_table(), contains('1 Portion 600 g'));
  });

  testWidgets('K84: another member of the household sees the new portions '
      'on the stream of the meals', (tester) async {
    final world = await pumpSplit(tester, meals: [pfanne()]);
    await openMealPage(tester);

    await splitInto(tester, 3);

    final seen = await tester.runAsync(world.meals.readAll);
    expect(seen!.single.totalPortions, 3);
    expect(seen.single.remainingPortions, 3);
  });
}
