import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_meal_actions_card.dart';

import 'eat_dock_handles.dart';
import 'k159_harness.dart';
import 'meal_edit_harness.dart';
import 'rueckfrage_harness.dart' show typeMealName;

// Source: K159 in lib/features/inventory/CRITERIA.md (#1062), the rows of the
// first table: what I do in the meal editor, and the weight after saving.
// The row "one Ei in Stück added" has no test: the editor's "+ Lebensmittel
// hinzufügen" offers only g and ml (K156).

void main() {
  testWidgets('K159: "Butter" to 90 g with 2 portions: 270 g, "Portion (135 '
      'g)"', (tester) async {
    final app = await pumpCombinedMeal(tester);
    await openEditor(tester);
    await butterTo(tester, 90);
    await portionsTo(tester, 2);
    expect(tableHeader(tester), 'Portion 135 g', reason: 'the editor');

    await saveEditor(tester);

    expect(app.meal.finalNetWeight, 270);
    expect(await portionFieldAfterReopen(tester), 'Portion (135 g)');
  });

  testWidgets('K159: "Zwiebel" removed, 50 g "Käse" added: 190 g', (
    tester,
  ) async {
    final app = await pumpCombinedMeal(tester);
    await openEditor(tester);
    await removeEditorRow(tester, 2, itemId: 'zwiebel');
    await addFoodsInEditor(tester, ['kaese']);
    await openAmountField(tester, 2, name: 'Käse');
    await typeAmount(tester, 2, '50');
    await closeRow(tester, 2, name: 'Käse');
    expect(tableHeader(tester), 'gesamt 190 g', reason: 'the editor');

    await saveEditor(tester);

    expect(app.meal.finalNetWeight, 190);
    expect(await portionFieldAfterReopen(tester), 'Portion (190 g)');
  });

  testWidgets('K159: 200 ml "Milch" added: no weight in grams', (tester) async {
    final app = await pumpCombinedMeal(tester);
    await openEditor(tester);
    await addFoodsInEditor(tester, ['milch']);
    await openAmountField(tester, 3, name: 'Milch');
    await typeAmount(tester, 3, '200');
    await closeRow(tester, 3, name: 'Milch');

    await saveEditor(tester);

    expect(app.meal.finalNetWeight, isNull);
    await expectVorratRowPortions(tester, app);
  });

  testWidgets('K159: with "Milch" added, the meal page has "Portion", no '
      '"Gramm", and no "Gewicht ändern"', (tester) async {
    await pumpCombinedMeal(tester);
    await openEditor(tester);
    await addFoodsInEditor(tester, ['milch']);
    await openAmountField(tester, 3, name: 'Milch');
    await typeAmount(tester, 3, '200');
    await closeRow(tester, 3, name: 'Milch');
    await saveEditor(tester);

    await reopenMeal(tester);

    expect(portionFieldText(tester), 'Portion');
    expect(await listOf(tester), isNot(contains('Gramm')));
    expect(find.byKey(EatMealActionsCard.weightKey), findsNothing);
  });

  testWidgets('K159: "Milch" added, then in a second edit "Milch" removed: '
      '240 g again', (tester) async {
    final app = await pumpCombinedMeal(tester);
    await openEditor(tester);
    await addFoodsInEditor(tester, ['milch']);
    await openAmountField(tester, 3, name: 'Milch');
    await typeAmount(tester, 3, '200');
    await closeRow(tester, 3, name: 'Milch');
    await saveEditor(tester);
    await backToVorrat(tester);

    await openEditor(tester);
    await removeEditorRow(tester, 3, itemId: 'milch');
    await saveEditor(tester);

    expect(app.meal.finalNetWeight, 240);
    expect(await portionFieldAfterReopen(tester), 'Portion (240 g)');
  });

  testWidgets('K159: only the name changed: 240 g', (tester) async {
    final app = await pumpCombinedMeal(tester);
    await openEditor(tester);
    await typeMealName(tester, 'Butterreis');

    await saveEditor(tester);

    expect(app.meal.name, 'Butterreis');
    expect(app.meal.finalNetWeight, 240);
    expect(await portionFieldAfterReopen(tester), 'Portion (240 g)');
  });

  testWidgets('K159: only the portions changed to 2: 240 g, "Portion (120 '
      'g)"', (tester) async {
    final app = await pumpCombinedMeal(tester);
    await openEditor(tester);
    await portionsTo(tester, 2);

    await saveEditor(tester);

    expect(app.meal.finalNetWeight, 240);
    expect(await portionFieldAfterReopen(tester), 'Portion (120 g)');
  });
}
