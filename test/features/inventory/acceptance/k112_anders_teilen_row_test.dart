import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/eat_meal_actions_card.dart';

import 'eat_dock_handles.dart';
import 'eat_dock_harness.dart';
import 'split_harness.dart'
    show
        StreamingMeals,
        chooseNumber,
        sheetText,
        splitBrief,
        splitCloseKey,
        splitSheet,
        splitTap,
        tapSplitButton;

// Source: K112 in lib/features/inventory/CRITERIA.md (#1062, #321): "Anders
// teilen" is the last row of a cooked meal's portion list. Chili sin Carne:
// 3 portions of 380 g, 1140 g, all there.
//
// Builder: the row is a row of the dock's portion list (key
// `eat_dock_portion_list`) with the text "Anders teilen"; it opens the
// sheet of K83 (`PreparedMealSplitSheet`).

const _row = 'Anders teilen';

void main() {
  testWidgets('K112: the last row of the list is "Anders teilen", under '
      '"Alles (1140 g)"', (tester) async {
    await openMealPage(tester, chili());
    await typeNumber(tester, '2');

    expect(await listOf(tester), [
      'Gramm',
      'Portion (380 g)',
      'Alles (1140 g)',
      _row,
    ]);
  });

  testWidgets('K112: a tap on the row opens the sheet "Anders teilen"', (
    tester,
  ) async {
    await openMealPage(tester, chili());
    await typeNumber(tester, '2');
    await openPortionList(tester);

    await pickPortion(tester, _row);
    await splitBrief(tester);

    expect(splitSheet, findsOneWidget, reason: 'the sheet opens');
    expect(sheetText, contains('Anders teilen'));
    expect(sheetText, contains('3 Portionen sind noch da.'));
  });

  testWidgets('K112: split into 2: the number "1" selected, "Portion '
      '(570 g)" in the field, also though 2 was typed before; the list is '
      'Gramm, Portion 570 g, Alles 1140 g, Anders teilen', (tester) async {
    final meals = StreamingMeals([chili()]);
    await openMealPage(tester, chili(), mealsStore: meals);
    await typeNumber(tester, '2');
    await openPortionList(tester);
    await pickPortion(tester, _row);
    await splitBrief(tester);

    await chooseNumber(tester, 2);
    await tapSplitButton(tester, 2);
    await dockSettle(tester);

    expect(splitSheet, findsNothing, reason: 'the sheet closes');
    expect(numberText(tester), '1');
    expect(numberSelected(tester), isTrue, reason: 'the number is selected');
    expect(portionFieldText(tester), 'Portion (570 g)');
    expect(await listOf(tester), [
      'Gramm',
      'Portion (570 g)',
      'Alles (1140 g)',
      _row,
    ]);
  });

  testWidgets('K112: the sheet closed without splitting: the page stays as '
      'it was, "Portion (380 g)" and 2', (tester) async {
    await openMealPage(tester, chili());
    await typeNumber(tester, '2');
    await openPortionList(tester);
    await pickPortion(tester, _row);
    await splitBrief(tester);

    await splitTap(tester, find.byKey(splitCloseKey));
    await dockSettle(tester);

    expect(splitSheet, findsNothing, reason: 'the sheet is closed');
    expect(numberText(tester), '2');
    expect(portionFieldText(tester), 'Portion (380 g)');
  });

  testWidgets('K112/K111: not in the card "Mahlzeit" any more', (tester) async {
    await openMealPage(tester, chili());

    expect(
      find.descendant(
        of: find.byType(EatMealActionsCard),
        matching: find.text(_row),
      ),
      findsNothing,
      reason: 'the row stands in the portion list only',
    );
  });
}
