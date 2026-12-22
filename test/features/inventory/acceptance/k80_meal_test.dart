import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/rueckfrage_confirm_dialog_utils.dart';
import 'discard_free_harness.dart';
import 'k80_outside_change_steps.dart';

// Source: K80 in lib/features/inventory/CRITERIA.md, section "Aussortieren
// ohne Gründe" (issue #1041), the rows about a meal.

const _fillMeal = Key('prepared_meal_portion_dialog_fill_button');
const _mealError = 'Mahlzeit-Aktion fehlgeschlagen. Bitte versuche es erneut.';

void main() {
  for (final way in ['3', 'Alles/Rest']) {
    testWidgets('K80: Anna ate 1 portion, I choose $way: the question '
        '"Linsensuppe wegwerfen?", the deed removes the meal, no error', (
      tester,
    ) async {
      final world = await pumpDiscardFree(tester, meals: [linsensuppe()]);
      await tapThrowAway(tester);
      await annaSetsMeal(tester, world, linsensuppe(portions: 3));

      if (way == '3') {
        await typePortions(tester, '3');
      } else {
        await tapAndBrief(tester, find.byKey(_fillMeal));
      }
      await tapPortionsConfirm(tester);

      expectMealQuestion(tester);
      expect(world.meals.meals.single.remainingPortions, 3);

      await tapQuestionDeed(tester);

      expect(world.meals.meals, isEmpty, reason: 'no meal with 0 portions');
      expect(mealPage, findsNothing, reason: 'the page closes');
      expect(find.text(_mealError), findsNothing);
      expect(find.text('Linsensuppe weggeworfen.'), findsOneWidget);
      expect(
        find.text('${withUnit('3', 'Portionen')} Linsensuppe weggeworfen.'),
        findsNothing,
        reason: 'no amount: what I chose turned into everything',
      );
      expect(find.text('Mahlzeit nicht mehr im Vorrat'), findsNothing);
    });
  }

  testWidgets('K80: "Behalten" keeps "Linsensuppe" with the 3 portions left '
      'at that moment', (tester) async {
    final world = await pumpDiscardFree(tester, meals: [linsensuppe()]);
    await tapThrowAway(tester);
    await annaSetsMeal(tester, world, linsensuppe(portions: 3));
    await typePortions(tester, '3');
    await tapPortionsConfirm(tester);
    expectMealQuestion(tester);

    await leaveQuestionBy(tester, QuestionWayOut.safeButton);

    expect(world.meals.meals.single.remainingPortions, 3);
    expect(portionsDialog, findsNothing);
    expect(mealPage, findsOneWidget, reason: 'the page stays open');
  });

  testWidgets('K80: Anna ate 1 portion, I choose 1: it goes at once, 2 '
      'portions are left', (tester) async {
    final world = await pumpDiscardFree(tester, meals: [linsensuppe()]);
    await tapThrowAway(tester);
    await annaSetsMeal(tester, world, linsensuppe(portions: 3));

    await typePortions(tester, '1');
    await tapPortionsConfirm(tester);

    expect(questionIsOpen(), isFalse, reason: 'no question');
    expect(world.meals.meals.single.remainingPortions, 2);
    expect(find.text(_mealError), findsNothing);
    expect(
      find.text('${withUnit('1', 'Portion')} Linsensuppe weggeworfen.'),
      findsOneWidget,
    );
  });

  testWidgets('K80: the meal is gone while the dialog is open: the page '
      'closes with it, "Mahlzeit nicht mehr im Vorrat" shows, nothing '
      'comes back', (tester) async {
    final world = await pumpDiscardFree(tester, meals: [linsensuppe()]);
    await tapThrowAway(tester);

    await annaSetsMeal(tester, world, null);

    expect(portionsDialog, findsNothing, reason: 'the dialog closes too');
    expect(mealPage, findsNothing, reason: 'the page closes');
    expect(find.text('Mahlzeit nicht mehr im Vorrat'), findsOneWidget);
    expect(find.text('Linsensuppe weggeworfen.'), findsNothing);
    expect(world.meals.meals, isEmpty, reason: 'nothing comes back');
    expect(tester.takeException(), isNull);
  });
}
