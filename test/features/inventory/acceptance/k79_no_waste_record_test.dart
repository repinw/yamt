import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'discard_free_harness.dart';

// Source: K79 in lib/features/inventory/CRITERIA.md, section "Aussortieren
// ohne Gründe" (issue #1041).
//
// The waste records are watched in the fake Firestore (collection
// households/household-1/inventory_discard_events), with one old record
// stored before; the tests name no repository of them.

const _fillMeal = Key('prepared_meal_portion_dialog_fill_button');

void main() {
  testWidgets('K79: 100 g of "Skyr", then "Rückgängig": no waste record '
      'written, changed or deleted', (tester) async {
    final world = await pumpDiscardFree(tester, items: [skyr(500)]);
    await tapTrash(tester);
    await typeAmount(tester, '100');
    await tapAmountConfirm(tester);
    expect(world.itemsNamed('Skyr').single.currentAmount, 400);
    await world.expectWasteUntouched(tester);

    await tapUndo(tester);

    expect(world.itemsNamed('Skyr').single.currentAmount, 500);
    await world.expectWasteUntouched(tester);
  });

  testWidgets('K79: everything of "Skyr", then "Rückgängig": no waste '
      'record written, changed or deleted', (tester) async {
    final world = await pumpDiscardFree(tester, items: [skyr(500)]);
    await tapTrash(tester);
    await tapAmountFill(tester);
    await tapAmountConfirm(tester);
    await tapQuestionDeed(tester);
    expect(world.vorrat.items, isEmpty);
    await world.expectWasteUntouched(tester);

    await tapUndo(tester);

    expect(world.itemsNamed('Skyr').single.currentAmount, 500);
    await world.expectWasteUntouched(tester);
  });

  testWidgets('K79: a used-up "Skyr", then "Rückgängig": no waste record '
      'written, changed or deleted', (tester) async {
    final world = await pumpDiscardFree(tester, items: [skyr(0)]);
    await tapTrash(tester);
    await tapQuestionDeed(tester);
    expect(world.vorrat.items, isEmpty);
    await world.expectWasteUntouched(tester);

    await tapUndo(tester);

    expect(world.itemsNamed('Skyr'), hasLength(1));
    await world.expectWasteUntouched(tester);
  });

  testWidgets('K79: 1 portion of "Linsensuppe": no waste record written, '
      'changed or deleted', (tester) async {
    final world = await pumpDiscardFree(tester, meals: [linsensuppe()]);
    await tapThrowAway(tester);
    await typePortions(tester, '1');
    await tapPortionsConfirm(tester);
    expect(world.meals.meals.single.remainingPortions, 3);

    await world.expectWasteUntouched(tester);
  });

  testWidgets('K79: all portions of "Linsensuppe": no waste record '
      'written, changed or deleted', (tester) async {
    final world = await pumpDiscardFree(tester, meals: [linsensuppe()]);
    await tapThrowAway(tester);
    await tapAndBrief(tester, find.byKey(_fillMeal));
    await tapPortionsConfirm(tester);
    await tapQuestionDeed(tester);
    expect(world.meals.meals, isEmpty);

    await world.expectWasteUntouched(tester);
  });
}
