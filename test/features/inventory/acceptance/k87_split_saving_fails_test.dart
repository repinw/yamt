import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/core/widgets/app_snack_bar_view.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_meal_actions_card.dart';
import 'package:yamt/features/inventory/presentation/widgets/prepared_meals/prepared_meal_weight_dialog.dart';

import 'split_harness.dart';

// Source: K87 in lib/features/inventory/CRITERIA.md, section "Anders teilen"
// (#321, Paket 2). The criterion names no wording for the error; the tests
// look for the error inside the sheet, by its key.

/// The sheet is open and says its error inside itself, behind no snack bar.
void _expectErrorInSheet() {
  expect(splitSheet, findsOneWidget, reason: 'the sheet stays open');
  final error = find.descendant(
    of: splitSheet,
    matching: find.byKey(splitErrorKey),
  );
  expect(error, findsOneWidget, reason: 'the error stands in the sheet');
  expect(
    textOf(error),
    'Wir konnten das nicht teilen. Versuch es noch einmal.',
    reason: 'the error says that we could not save',
  );
  expect(find.byType(SnackBar), findsNothing, reason: 'no hidden message');
  expect(find.byType(AppSnackBarView), findsNothing);
}

void main() {
  testWidgets('K87: the write is refused: the sheet stays open with its '
      'error, the meal keeps 4 portions', (tester) async {
    final world = await pumpSplit(tester, meals: [pfanne()]);
    await openMealPage(tester);
    await openSplitSheet(tester);
    await chooseNumber(tester, 2);
    world.meals.refuses = true;

    await tapSplitButton(tester, 2);

    _expectErrorInSheet();
    expect(world.meal(), pfanne(), reason: 'the meal is as it was');
  });

  testWidgets('K87: the write throws: the sheet stays open with its error, '
      'the meal keeps 4 portions', (tester) async {
    final world = await pumpSplit(tester, meals: [pfanne()]);
    await openMealPage(tester);
    await openSplitSheet(tester);
    await chooseNumber(tester, 2);
    world.meals.throwsOnWrite = true;

    await tapSplitButton(tester, 2);

    _expectErrorInSheet();
    expect(world.meal(), pfanne(), reason: 'the meal is as it was');
  });

  testWidgets('K87: no error before the first try', (tester) async {
    await pumpSplit(tester, meals: [pfanne()]);
    await openMealPage(tester);

    await openSplitSheet(tester);

    expect(find.byKey(splitErrorKey), findsNothing);
  });

  testWidgets('K87: a portion was eaten on another phone while the sheet '
      'was open: the split is refused with the error in the sheet, nothing '
      'changes', (tester) async {
    final world = await pumpSplit(tester, meals: [pfanne()]);
    await openMealPage(tester);
    await openSplitSheet(tester);
    await chooseNumber(tester, 2);

    await annaEats(tester, world, 1);
    expect(world.meal().remainingPortions, 3, reason: 'this phone knows');
    await tapSplitButton(tester, 2);

    _expectErrorInSheet();
    expect(world.meal().totalPortions, 4, reason: 'not split');
    expect(world.meal().remainingPortions, 3, reason: 'the eaten portion');
    expect(world.meal().totalKcal, 1952);
  });

  testWidgets('K87: after a failed try the cook can try again when saving '
      'works', (tester) async {
    final world = await pumpSplit(tester, meals: [pfanne()]);
    await openMealPage(tester);
    await openSplitSheet(tester);
    await chooseNumber(tester, 2);
    world.meals.refuses = true;
    await tapSplitButton(tester, 2);
    _expectErrorInSheet();

    world.meals.refuses = false;
    await tapSplitButton(tester, 2);

    expect(world.meal().totalPortions, 2);
    expect(splitSheet, findsNothing, reason: 'the sheet closes');
  });

  // A modal over a page that closes can trip a debug-only semantics assert
  // of the framework, so these cases run with semantics off. It also shows
  // with the dialog of "Gewicht ändern" (see the last test), which this
  // change does not touch.
  Future<void> expectGone(WidgetTester tester) async {
    expect(splitSheet, findsNothing, reason: 'the sheet closes');
    expect(mahlzeitCard, findsNothing, reason: 'the page closes');
    expect(find.text('Mahlzeit nicht mehr im Vorrat'), findsOneWidget);
    expect(tester.takeException(), isNull);
  }

  testWidgets(
    'K87: the meal is deleted on another phone while the sheet is open: '
    'sheet and page close, "Mahlzeit nicht mehr im Vorrat" shows',
    (tester) async {
      final world = await pumpSplit(tester, meals: [pfanne()]);
      await openMealPage(tester);
      await openSplitSheet(tester);

      await tester.runAsync(() => world.meals.deleteOutside('pfanne'));
      await splitBrief(tester);

      await expectGone(tester);
      expect(world.meals.meals, isEmpty, reason: 'nothing comes back');
    },
    semanticsEnabled: false,
  );

  testWidgets('K87: the meal is used up on another phone (stays stored with 0 '
      'portions) while the sheet is open: sheet and page close, "Mahlzeit '
      'nicht mehr im Vorrat" shows', (tester) async {
    final world = await pumpSplit(tester, meals: [pfanne()]);
    await openMealPage(tester);
    await openSplitSheet(tester);

    await tester.runAsync(
      () => world.meals.save(world.meal().copyWith(remainingPortions: 0)),
    );
    await splitBrief(tester);

    await expectGone(tester);
    expect(world.meal().totalPortions, 4, reason: 'not split');
    expect(world.meal().remainingPortions, 0);
  }, semanticsEnabled: false);

  testWidgets(
    'K87 (older than the split): the meal is deleted while the dialog of '
    '"Gewicht ändern" is open: the page closes with the message',
    (tester) async {
      final world = await pumpSplit(tester, meals: [pfanne()]);
      await openMealPage(tester);
      await splitTap(tester, find.byKey(EatMealActionsCard.weightKey));
      expect(find.byType(PreparedMealWeightDialog), findsOneWidget);

      await tester.runAsync(() => world.meals.deleteOutside('pfanne'));
      await splitBrief(tester);

      expect(find.byType(PreparedMealWeightDialog), findsNothing);
      expect(mahlzeitCard, findsNothing, reason: 'the page closes');
      expect(find.text('Mahlzeit nicht mehr im Vorrat'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
