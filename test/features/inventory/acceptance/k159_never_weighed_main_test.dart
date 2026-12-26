import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_meal_actions_card.dart';

import 'eat_dock_handles.dart';
import 'k159_harness.dart';
import 'meal_edit_harness.dart';

// Source: K159 in lib/features/inventory/CRITERIA.md (#1062): a combined meal
// that was never weighed keeps the sum of its ingredients as its weight.
// The main case and the "Rückgängig" row, through the screens.

void main() {
  testWidgets('K159: "Butter" 60 g to 90 g: the editor says 270 g and 365 kcal '
      'per 100 g, the saved meal says the same everywhere', (tester) async {
    final app = await pumpCombinedMeal(tester);
    await openEditor(tester);
    await butterTo(tester, 90);

    expect(tableHeader(tester), 'gesamt 270 g', reason: 'the editor');
    expect(per100Kcal(tester), contains('365 kcal'), reason: 'the editor');

    await saveEditor(tester);

    expect(app.meal.finalNetWeight, 270);
    await expectVorratRowGrams(tester, app, 270);
  });

  testWidgets('K159: the same, on the meal page: "Portion (270 g)" and 365 '
      'kcal per 100 g', (tester) async {
    final app = await pumpCombinedMeal(tester);
    await openEditor(tester);
    await butterTo(tester, 90);
    await saveEditor(tester);
    expect(app.meal.finalNetWeight, 270);

    await reopenMeal(tester);

    expect(portionFieldText(tester), 'Portion (270 g)');
    expect(per100Kcal(tester), contains('365 kcal'));
    expect(per100Kcal(tester), isNot(contains('411')));
  });

  testWidgets('K159: "Butter" to 90 g, then "Rückgängig" right after the '
      'save: 240 g', (tester) async {
    final app = await pumpCombinedMeal(tester);
    await openEditor(tester);
    await butterTo(tester, 90);
    await saveEditor(tester);

    await tapUndo(tester);

    expect(app.meal.finalNetWeight, 240);
    await expectVorratRowGrams(tester, app, 240);
  });

  testWidgets('K159: after "Rückgängig" the meal page says "Portion (240 g)" '
      'and 323 kcal per 100 g', (tester) async {
    await pumpCombinedMeal(tester);
    await openEditor(tester);
    await butterTo(tester, 90);
    await saveEditor(tester);
    await tapUndo(tester);

    await reopenMeal(tester);

    expect(portionFieldText(tester), 'Portion (240 g)');
    expect(per100Kcal(tester), contains('323 kcal'));
    expect(
      find.byKey(EatMealActionsCard.weightKey),
      findsOneWidget,
      reason: 'a meal with a weight offers "Gewicht ändern"',
    );
  });
}
