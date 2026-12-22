import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'discard_free_harness.dart';

// Source: K77 in lib/features/inventory/CRITERIA.md, section "Aussortieren
// ohne Gründe" (issue #1041).

const _itemError = 'Aktion fehlgeschlagen. Bitte erneut versuchen.';
const _mealError = 'Mahlzeit-Aktion fehlgeschlagen. Bitte versuche es erneut.';
const _fillMeal = Key('prepared_meal_portion_dialog_fill_button');

void _expectNoSuccessMessage() {
  expect(find.text('Artikel aussortiert.'), findsNothing);
  expect(find.text('Artikel gelöscht.'), findsNothing);
  for (final text in [
    '100\u00A0g Skyr aussortiert.',
    'Skyr aussortiert.',
    '1\u00A0Portion Linsensuppe weggeworfen.',
    'Linsensuppe weggeworfen.',
  ]) {
    expect(find.text(text), findsNothing, reason: 'no "$text" after a failure');
  }
}

void main() {
  testWidgets('K77: "Skyr" (500 g): 100 g fails: 500 g stay, the page stays '
      'open, the error shows', (tester) async {
    final world = await pumpDiscardFree(tester, items: [skyr(500)]);
    await tapTrash(tester);
    await typeAmount(tester, '100');
    world.vorrat.saves = false;

    await tapAmountConfirm(tester);

    expect(world.itemsNamed('Skyr').single.currentAmount, 500);
    expect(itemPage, findsOneWidget, reason: 'the item page stays open');
    expect(find.text(_itemError), findsOneWidget);
    _expectNoSuccessMessage();
  });

  testWidgets('K77: "Skyr" (500 g): everything fails: 500 g stay, the page '
      'stays open, the error shows', (tester) async {
    final world = await pumpDiscardFree(tester, items: [skyr(500)]);
    await tapTrash(tester);
    await tapAmountFill(tester);
    await tapAmountConfirm(tester);
    world.vorrat.saves = false;

    await tapQuestionDeed(tester);

    expect(world.itemsNamed('Skyr').single.currentAmount, 500);
    expect(itemPage, findsOneWidget, reason: 'the item page stays open');
    expect(find.text(_itemError), findsOneWidget);
    _expectNoSuccessMessage();
  });

  testWidgets('K77: used-up "Skyr": the deed fails: it stays, the page '
      'stays open, the error shows', (tester) async {
    final world = await pumpDiscardFree(tester, items: [skyr(0)]);
    await tapTrash(tester);
    world.vorrat.saves = false;

    await tapQuestionDeed(tester);

    expect(world.itemsNamed('Skyr').single.currentAmount, 0);
    expect(itemPage, findsOneWidget, reason: 'the page stays open');
    expect(find.text(_itemError), findsOneWidget);
    _expectNoSuccessMessage();
  });

  testWidgets('K77: "Linsensuppe" (4): 1 portion fails: 4 stay, the page '
      'stays open, the error shows', (tester) async {
    final world = await pumpDiscardFree(tester, meals: [linsensuppe()]);
    await tapThrowAway(tester);
    await typePortions(tester, '1');
    world.meals.refuses = true;

    await tapPortionsConfirm(tester);

    expect(world.meals.meals.single.remainingPortions, 4);
    expect(mealPage, findsOneWidget, reason: 'the page stays open');
    expect(find.text(_mealError), findsOneWidget);
    _expectNoSuccessMessage();
  });

  testWidgets('K77: "Linsensuppe" (4): everything fails: 4 stay, the page '
      'stays open, the error shows', (tester) async {
    final world = await pumpDiscardFree(tester, meals: [linsensuppe()]);
    await tapThrowAway(tester);
    await tapAndBrief(tester, find.byKey(_fillMeal));
    await tapPortionsConfirm(tester);
    world.meals.refuses = true;

    await tapQuestionDeed(tester);

    expect(world.meals.meals.single.remainingPortions, 4);
    expect(mealPage, findsOneWidget, reason: 'the page stays open');
    expect(find.text(_mealError), findsOneWidget);
    _expectNoSuccessMessage();
  });
}
