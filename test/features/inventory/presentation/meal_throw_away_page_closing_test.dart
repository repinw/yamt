import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/presentation/controllers/'
    'thrown_away_meals_controller.dart';

import '../acceptance/discard_free_harness.dart';

// The page of a meal that is thrown away whole closes when the meal leaves
// the Vorrat, which can happen before the write returns (K76, K81).

const _mealError = 'Mahlzeit-Aktion fehlgeschlagen. Bitte versuche es erneut.';
const _gone = 'Mahlzeit nicht mehr im Vorrat';
const _thrownAway = 'Linsensuppe weggeworfen.';
const _fillMeal = Key('prepared_meal_portion_dialog_fill_button');

/// Throws away everything of "Linsensuppe", up to the deed button.
Future<void> _throwAwayAll(WidgetTester tester) async {
  await tapThrowAway(tester);
  await tapAndBrief(tester, find.byKey(_fillMeal));
  await tapPortionsConfirm(tester);
  await tapQuestionDeed(tester);
}

Future<void> _outsideDeletes(WidgetTester tester, DiscardWorld world) async {
  await tester.runAsync(() => world.meals.deleteOutside('suppe'));
  await brief(tester);
}

void main() {
  testWidgets('the page closes before the save returns: the message shows '
      'once, and "$_gone" does not', (tester) async {
    final world = await pumpDiscardFree(tester, meals: [linsensuppe()]);
    world.meals.holdAfterWrite = Completer<void>();

    await _throwAwayAll(tester);

    expect(mealPage, findsNothing, reason: 'the page closed');
    expect(find.text(_gone), findsNothing);
    expect(find.text(_mealError), findsNothing);

    world.meals.holdAfterWrite!.complete();
    await brief(tester);

    expect(find.text(_thrownAway), findsOneWidget);
    expect(find.text(_gone), findsNothing);
    expect(find.text(_mealError), findsNothing);
  });

  for (final thrown in [false, true]) {
    testWidgets('the page closes, then the save is '
        '${thrown ? 'thrown' : 'refused'}: only the error shows, and a '
        'later removal by someone else shows "$_gone" again', (tester) async {
      final world = await pumpDiscardFree(tester, meals: [linsensuppe()]);
      world.meals.holdBeforeWrite = Completer<void>();
      await _throwAwayAll(tester);
      expect(
        world.container.read(thrownAwayMealsControllerProvider),
        contains('suppe'),
        reason: 'marked while the write runs',
      );
      await _outsideDeletes(tester, world);
      expect(mealPage, findsNothing, reason: 'the page closed');

      if (thrown) {
        world.meals.throwsOnWrite = true;
      } else {
        world.meals.refuses = true;
      }
      world.meals.holdBeforeWrite!.complete();
      await brief(tester);

      expect(find.text(_mealError), findsOneWidget);
      expect(find.text(_thrownAway), findsNothing);
      expect(find.text(_gone), findsNothing);
      expect(
        world.container.read(thrownAwayMealsControllerProvider),
        isEmpty,
        reason: 'the mark is cleared after the failure',
      );

      // The meal is back, and someone else removes it while its page is open.
      world.meals
        ..holdBeforeWrite = null
        ..throwsOnWrite = false
        ..refuses = false;
      await tester.runAsync(() => world.meals.save(linsensuppe()));
      await brief(tester);
      await tapAndBrief(tester, find.byKey(openMealKey));
      expect(mealPage, findsOneWidget);
      await _outsideDeletes(tester, world);

      expect(mealPage, findsNothing);
      expect(find.text(_gone), findsOneWidget);
    });
  }

  testWidgets('K80: the save reports success, the page closes, later the '
      'meal is back: a removal by someone else shows "$_gone" again', (
    tester,
  ) async {
    final world = await pumpDiscardFree(tester, meals: [linsensuppe()]);
    await _throwAwayAll(tester);
    expect(mealPage, findsNothing, reason: 'the page closed');
    expect(find.text(_thrownAway), findsOneWidget);

    // The server rejected the deletion later: the meal is back in the Vorrat.
    await tester.runAsync(() => world.meals.save(linsensuppe()));
    await brief(tester);
    await tapAndBrief(tester, find.byKey(openMealKey));
    expect(mealPage, findsOneWidget);
    await _outsideDeletes(tester, world);

    expect(mealPage, findsNothing);
    expect(find.text(_gone), findsOneWidget);
  });
}
