import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/rueckfrage_confirm_dialog_utils.dart';
import 'discard_free_harness.dart';

// Source: K75 and K76 in lib/features/inventory/CRITERIA.md, section
// "Aussortieren ohne Gründe" (issue #1041; diary RA1 to RA3).

void main() {
  testWidgets('K75: "Wegwerfen" opens the portions dialog at once', (
    tester,
  ) async {
    await pumpDiscardFree(tester, meals: [linsensuppe()]);

    await tapThrowAway(tester);

    expect(portionsDialog, findsOneWidget, reason: 'the portions dialog');
    final title = tester.widget<AlertDialog>(portionsDialog).title! as Text;
    expect(title.data, 'Portionen wegwerfen');
    expect(inPortionsDialog('Alles/Rest'), findsOneWidget);
    expect(inPortionsDialog('Wegwerfen'), findsOneWidget);
    expect(inPortionsDialog('Bestätigen'), findsNothing);
    expect(
      inPortionsDialog('Portionen'),
      findsOneWidget,
      reason: 'the field is labelled "Portionen"',
    );
    expect(
      inPortionsDialog('Portionen verwenden'),
      findsNothing,
      reason: 'not the old label',
    );
    expectNoReasons();
    expect(questionIsOpen(), isFalse);
  });

  testWidgets('K75: a meal counted in pieces ("Pizza", 8 Stück) labels its '
      'field "Stück"', (tester) async {
    await pumpDiscardFree(tester, meals: [pizza()]);

    await tapThrowAway(tester);

    expect(
      inPortionsDialog('Stück'),
      findsOneWidget,
      reason: 'the field is labelled "Stück"',
    );
    expect(inPortionsDialog('Portionen'), findsNothing);
    expect(inPortionsDialog('Portionen verwenden'), findsNothing);
  });

  final k75Rows = <(String, num, String)>[
    ('1', 3, '${withUnit('1', 'Portion')} Linsensuppe weggeworfen.'),
    ('3', 1, '${withUnit('3', 'Portionen')} Linsensuppe weggeworfen.'),
    ('0,5', 3.5, '${withUnit('0,5', 'Portionen')} Linsensuppe weggeworfen.'),
  ];
  for (final (chosen, left, message) in k75Rows) {
    testWidgets('K75: $chosen portion(s) go at once, $left left, no '
        '"Rückgängig"', (tester) async {
      final world = await pumpDiscardFree(tester, meals: [linsensuppe()]);
      await tapThrowAway(tester);

      await typePortions(tester, chosen);
      await tapPortionsConfirm(tester);

      expect(questionIsOpen(), isFalse, reason: 'no confirm dialog');
      expect(world.meals.meals.single.remainingPortions, left);
      expect(mealPage, findsOneWidget, reason: 'the page stays open');
      expect(find.text(message), findsOneWidget, reason: 'the message');
      expect(find.text('Rückgängig'), findsNothing);
    });
  }

  final pizzaRows = <(String, int, String)>[
    ('2', 6, '${withUnit('2', 'Stück')} Pizza weggeworfen.'),
    ('1', 7, '${withUnit('1', 'Stück')} Pizza weggeworfen.'),
  ];
  for (final (chosen, left, message) in pizzaRows) {
    testWidgets('K75: "Pizza": $chosen Stück go at once, $left left, '
        'message "$message"', (tester) async {
      final world = await pumpDiscardFree(tester, meals: [pizza()]);
      await tapThrowAway(tester);

      await typePortions(tester, chosen);
      await tapPortionsConfirm(tester);

      expect(questionIsOpen(), isFalse);
      expect(world.meals.meals.single.remainingPortions, left);
      expect(find.text(message), findsOneWidget, reason: 'the message');
      expect(find.text('Rückgängig'), findsNothing);
    });
  }

  testWidgets('K75: cancelling keeps 4 portions and the page open', (
    tester,
  ) async {
    final world = await pumpDiscardFree(tester, meals: [linsensuppe()]);
    await tapThrowAway(tester);

    await tapAndBrief(tester, inPortionsDialog('Abbrechen'));

    expect(portionsDialog, findsNothing, reason: 'the dialog is closed');
    expect(world.meals.meals.single.remainingPortions, 4);
    expect(mealPage, findsOneWidget, reason: 'the page stays open');
    expect(questionIsOpen(), isFalse);
  });

  // Both ways to "everything": the quick fill and typing 4.
  for (final byFill in [true, false]) {
    testWidgets('K76: all 4 portions (${byFill ? 'Alles/Rest' : 'typed'}) '
        'ask "Linsensuppe wegwerfen?"; the meal is still there', (
      tester,
    ) async {
      final world = await pumpDiscardFree(tester, meals: [linsensuppe()]);
      await tapThrowAway(tester);

      if (byFill) {
        await tapAndBrief(
          tester,
          find.byKey(const Key('prepared_meal_portion_dialog_fill_button')),
        );
      } else {
        await typePortions(tester, '4');
      }
      await tapPortionsConfirm(tester);

      expectMealQuestion(tester);
      expect(
        world.meals.meals.single.remainingPortions,
        4,
        reason: 'not gone before the deed button',
      );
    });
  }

  testWidgets('K76: tap "Wegwerfen": the meal is gone, the page closes, no '
      '"Rückgängig"', (tester) async {
    final world = await pumpDiscardFree(tester, meals: [linsensuppe()]);
    await tapThrowAway(tester);
    await tapAndBrief(
      tester,
      find.byKey(const Key('prepared_meal_portion_dialog_fill_button')),
    );
    await tapPortionsConfirm(tester);

    await tapQuestionDeed(tester);

    expect(world.meals.meals, isEmpty, reason: 'no meal with 0 portions');
    expect(mealPage, findsNothing, reason: 'the page closes');
    expect(find.text('Linsensuppe weggeworfen.'), findsOneWidget);
    expect(find.text('Mahlzeit nicht mehr im Vorrat'), findsNothing);
    expect(
      find.text('${withUnit('4', 'Portionen')} Linsensuppe weggeworfen.'),
      findsNothing,
      reason: 'no amount in the message of the whole',
    );
    expect(find.text('Rückgängig'), findsNothing);
  });

  for (final way in QuestionWayOut.values) {
    testWidgets('K76: ${way.name} keeps 4 portions, closes the portions '
        'dialog and leaves the page open', (tester) async {
      final world = await pumpDiscardFree(tester, meals: [linsensuppe()]);
      await tapThrowAway(tester);
      await tapAndBrief(
        tester,
        find.byKey(const Key('prepared_meal_portion_dialog_fill_button')),
      );
      await tapPortionsConfirm(tester);
      expect(questionIsOpen(), isTrue);

      await leaveQuestionBy(tester, way);

      expect(questionIsOpen(), isFalse);
      expect(portionsDialog, findsNothing);
      expect(world.meals.meals.single.remainingPortions, 4);
      expect(mealPage, findsOneWidget, reason: 'the page stays open');
    });
  }
}
