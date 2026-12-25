import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/prepared_meal_pot_weighing.dart';

import '../../../support/prepared_meal_test_data.dart';
import 'discard_free_harness.dart' show throwAwayKey;
import 'discard_free_steps.dart'
    show portionsDialog, tapPortionsConfirm, typePortions;
import 'eat_dock_handles.dart' show dockSettle, eatDockKey;
import 'split_harness.dart';

// Source: K82 in lib/features/inventory/CRITERIA.md, section "Anders teilen"
// (#321, Paket 2). The row is the last row of the portion list of the eat
// page (K112).

const _reason = 'the row "Anders teilen" in the portion list';

void main() {
  // Every way a meal in portions comes into the Vorrat, once "Gekocht".
  final yes = <String, PreparedMeal>{
    'cooked in the Kochmodus from a recipe': pfanne().copyWith(
      recipeUrl: 'https://example.org/pfanne',
      recipeIngredients: const ['500 g Hack', '300 g Spitzkohl', '200 g Reis'],
      recipeInstructions: const ['Anbraten.', 'Kochen.'],
    ),
    'free cooking in the Kochmodus': pfanne(),
    'a Vorlage put in the pot, then "Gekocht"': pfanne().copyWith(
      inPot: false,
      potTareWeight: 900,
    ),
    'foods combined and kept as a meal, then "Gekocht"': preparedMealTestData(
      id: 'pfanne',
      totalPortions: 4,
      remainingPortions: 4,
    ).copyWith(inPot: false, finalNetWeight: 1892),
    'a meal without a known weight': pfanne(weight: null),
  };
  for (final MapEntry(key: way, value: meal) in yes.entries) {
    testWidgets('K82: $way: "Anders teilen" is there', (tester) async {
      await pumpSplit(tester, meals: [meal]);

      await openMealPage(tester);

      await expectSplitRow(tester, shown: true, reason: _reason);
    });
  }

  testWidgets('K82: two pots, two meals: "Anders teilen" on each meal for '
      'itself', (tester) async {
    await pumpSplit(
      tester,
      meals: [
        pfanne(),
        pfanne(id: 'reis').copyWith(name: 'Reispfanne'),
      ],
    );

    await openMealPage(tester);
    await expectSplitRow(
      tester,
      shown: true,
      reason: '$_reason of the first meal',
    );
    // The first back only closes the keyboard (K104), the second leaves.
    await tester.binding.handlePopRoute();
    await dockSettle(tester);
    if (find.byKey(eatDockKey).evaluate().isNotEmpty) {
      await tester.binding.handlePopRoute();
    }
    await splitBrief(tester);
    await openMealPage(tester, 'reis');

    await expectSplitRow(
      tester,
      shown: true,
      reason: '$_reason of the second meal',
    );
  });

  // Still in the pot, served in pieces, nothing left: no row. These rows
  // have no state before them, so they are green as long as the row does not
  // exist; the card "Mahlzeit" must be on the page.
  testWidgets('K82: still in the pot (before "Gekocht"): no row', (
    tester,
  ) async {
    await pumpSplit(tester, meals: [pfanne().copyWith(inPot: true)]);

    await openMealPage(tester);

    await expectSplitRow(tester, shown: false, reason: _reason);
  });

  testWidgets('K82: served in pieces ("6 Stück"): no row', (tester) async {
    await pumpSplit(
      tester,
      meals: [pfanne(total: 6, remaining: 6).copyWith(servedInPieces: true)],
    );

    await openMealPage(tester);

    await expectSplitRow(tester, shown: false, reason: _reason);
  });

  testWidgets('K82: nothing left: no row', (tester) async {
    await pumpSplit(tester, meals: [pfanne(remaining: 0)]);

    await openMealPage(tester);

    await expectSplitRow(tester, shown: false, reason: _reason);
  });

  // By what is still there. Each test starts with all 4 portions and its
  // row, so a missing row fails it, then takes a part away.
  testWidgets('K82: 1 portion eaten from the eat page: no row', (tester) async {
    final world = await pumpSplit(tester, meals: [pfanne()]);
    await openMealPage(tester);
    await expectSplitRow(
      tester,
      shown: true,
      reason: '$_reason with all 4 there',
    );

    await eatOnPage(tester);
    await openMealPage(tester);

    expect(world.meal().remainingPortions, 3);
    await expectSplitRow(tester, shown: false, reason: _reason);
  });

  testWidgets('K82: half a portion eaten: no row', (tester) async {
    final world = await pumpSplit(tester, meals: [pfanne()]);
    await openMealPage(tester);
    await expectSplitRow(
      tester,
      shown: true,
      reason: '$_reason with all 4 there',
    );

    await eatOnPage(tester, amount: '0,5');
    await openMealPage(tester);

    expect(world.meal().remainingPortions, 3.5);
    await expectSplitRow(tester, shown: false, reason: _reason);
  });

  testWidgets('K82: 1 portion thrown away ("Wegwerfen"): no row', (
    tester,
  ) async {
    final world = await pumpSplit(tester, meals: [pfanne()]);
    await openMealPage(tester);
    await expectSplitRow(
      tester,
      shown: true,
      reason: '$_reason with all 4 there',
    );

    await splitTap(tester, find.byKey(throwAwayKey));
    expect(portionsDialog, findsOneWidget);
    await typePortions(tester, '1');
    await tapPortionsConfirm(tester);

    expect(world.meal().remainingPortions, 3);
    await expectSplitRow(tester, shown: false, reason: _reason);
  });

  testWidgets('K82: 1 portion eaten by another member of the household: '
      'no row, also while the page is open', (tester) async {
    final world = await pumpSplit(tester, meals: [pfanne()]);
    await openMealPage(tester);
    await expectSplitRow(
      tester,
      shown: true,
      reason: '$_reason with all 4 there',
    );

    await annaEats(tester, world, 1);

    expect(world.meal().remainingPortions, 3);
    await expectSplitRow(tester, shown: false, reason: _reason);
  });

  testWidgets('K82: 1 portion eaten, then its entry deleted, so all 4 are '
      'back: the row is there again', (tester) async {
    final world = await pumpSplit(tester, meals: [pfanne()]);
    await openMealPage(tester);
    await expectSplitRow(
      tester,
      shown: true,
      reason: '$_reason with all 4 there',
    );
    await eatOnPage(tester);
    await openMealPage(tester);
    await expectSplitRow(tester, shown: false, reason: '$_reason with 3 there');

    await deleteEntry(tester, world, world.diary.entries.single);

    expect(world.meal().remainingPortions, 4);
    await expectSplitRow(
      tester,
      shown: true,
      reason: '$_reason with all 4 back',
    );
  });

  testWidgets('K82: a plan of 1 portion (plans take nothing): the row is '
      'there', (tester) async {
    final world = await pumpSplit(tester, meals: [pfanne()]);
    await planForTomorrow(tester, world);

    await openMealPage(tester);

    expect(world.meal().remainingPortions, 4);
    await expectSplitRow(tester, shown: true, reason: _reason);
  });

  testWidgets('K82: the plan is accepted into the diary: no row', (
    tester,
  ) async {
    final world = await pumpSplit(tester, meals: [pfanne()]);
    final plan = await planForTomorrow(tester, world);
    await openMealPage(tester);
    await expectSplitRow(
      tester,
      shown: true,
      reason: '$_reason with all 4 there',
    );

    await acceptPlan(tester, world, plan);

    expect(world.meal().remainingPortions, 3);
    await expectSplitRow(tester, shown: false, reason: _reason);
  });

  testWidgets('K82: the pot weighed again ("Gewicht ändern"), all 4 '
      'there: the row is there', (tester) async {
    final world = await pumpSplit(tester, meals: [pfanne()]);
    await openMealPage(tester);

    await weighAgain(tester, 1800);

    expect(world.meal().remainingNetWeight, 1800);
    expect(world.meal().remainingPortions, 4);
    await expectSplitRow(tester, shown: true, reason: _reason);
  });

  testWidgets('K82: the pot weighed on the eat page earlier, all 4 there: '
      'the row is there', (tester) async {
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

    await expectSplitRow(tester, shown: true, reason: _reason);
  });

  // Open ingredient rows: its nutrition is not known yet, so no row; once
  // every row is filled or left out, the row is there.
  PreparedMeal withOpenRow() => pfanne().copyWith(
    recipeIngredients: const ['Salz'],
    pendingRecipeIngredients: const ['Salz'],
  );

  testWidgets('K82: with an open ingredient row: no row', (tester) async {
    await pumpSplit(tester, meals: [withOpenRow()]);

    await openMealPage(tester);

    await expectSplitRow(tester, shown: false, reason: _reason);
  });

  testWidgets('K82: the open row is filled while the page is open: the row '
      'comes', (tester) async {
    final world = await pumpSplit(tester, meals: [withOpenRow()]);
    await openMealPage(tester);
    await expectSplitRow(
      tester,
      shown: false,
      reason: '$_reason with a row open',
    );

    await tester.runAsync(
      () => world.meals.save(
        world.meal().copyWith(pendingRecipeIngredients: const []),
      ),
    );
    await splitBrief(tester);

    await expectSplitRow(tester, shown: true, reason: _reason);
  });

  testWidgets('K82: the open row is left out while the page is open: the '
      'row comes', (tester) async {
    final world = await pumpSplit(tester, meals: [withOpenRow()]);
    await openMealPage(tester);
    await expectSplitRow(
      tester,
      shown: false,
      reason: '$_reason with a row open',
    );

    await tester.runAsync(
      () => world.meals.save(
        world.meal().copyWith(
          pendingRecipeIngredients: const [],
          ignoredPendingRecipeIngredients: const ['Salz'],
        ),
      ),
    );
    await splitBrief(tester);

    await expectSplitRow(tester, shown: true, reason: _reason);
  });

  testWidgets('K82: a row left out earlier: the row is there', (tester) async {
    await pumpSplit(
      tester,
      meals: [
        pfanne().copyWith(
          recipeIngredients: const ['Salz'],
          ignoredPendingRecipeIngredients: const ['Salz'],
        ),
      ],
    );

    await openMealPage(tester);

    await expectSplitRow(tester, shown: true, reason: _reason);
  });
}
