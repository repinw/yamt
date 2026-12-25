import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yamt/features/inventory/presentation/widgets/eat_sheet/'
    'eat_ruler.dart';

import '../../../helpers/rueckfrage_confirm_dialog_utils.dart';
import 'acceptance_harness.dart' show settle;
import 'k60_cooked_meal_harness.dart';
import 'meal_edit_harness.dart';

// Source: K60 in lib/features/inventory/CRITERIA.md, the table "Meal
// 'Gulasch' made of ...": only foods that were real stock come back into the
// Vorrat from a meal; a food made only for the cooking vanishes with it
// (phone test 2026-12-25).

const _unbundleKey = Key('eat_meal_action_unbundle');

Future<void> _unbundle(WidgetTester tester) async {
  await openMeal(tester);
  final unbundle = find.byKey(_unbundleKey);
  await tester.ensureVisible(unbundle);
  await tester.tap(unbundle);
  await settle(tester);
  await tapDeed(tester);
  await settle(tester);
}

void main() {
  testWidgets('K60: "Auflösen": Zwiebeln come back with their rest, no '
      'Hackfleisch, no Paprikapulver', (tester) async {
    final app = await pumpGulasch(tester);

    await _unbundle(tester);

    expect(app.meals.meals, isEmpty);
    expect(app.stock('zwiebeln'), 500);
    expectNoMadeUpFoods(app);
  });

  testWidgets('K60: take Hackfleisch out of the meal: no Hackfleisch in the '
      'Vorrat, its row opens again', (tester) async {
    final app = await pumpGulasch(tester);
    await openMeal(tester);

    await unassignOnDetailPage(tester, 0, itemId: 'hack');

    expect(app.meal.pendingRecipeIngredients, contains('400 g Hackfleisch'));
    expect(
      app.meal.components.map((c) => c.name),
      isNot(contains('Hackfleisch')),
    );
    expectNoMadeUpFoods(app);
    expect(app.stock('zwiebeln'), 300, reason: 'Zwiebeln stay in the meal');
  });

  testWidgets('K60: take Zwiebeln out of the meal: Zwiebeln back, as today, '
      'and still no Hackfleisch or Paprikapulver', (tester) async {
    final app = await pumpGulasch(tester);
    await openMeal(tester);

    await unassignOnDetailPage(tester, 0, itemId: 'zwiebeln');

    expect(app.stock('zwiebeln'), 500);
    expectNoMadeUpFoods(app);
  });

  testWidgets('K60: "Bearbeiten", Paprikapulver removed and saved: nothing '
      'of Paprikapulver comes into the Vorrat', (tester) async {
    final app = await pumpGulasch(tester);
    await openEditor(tester);

    await removeEditorRow(tester, 2, itemId: 'paprika');
    await saveEditor(tester);

    expect(inVorrat(app, 'Paprikapulver'), isEmpty);
    expectNoMadeUpFoods(app);
    expect(app.stock('zwiebeln'), 300);
  });

  testWidgets('K60: "Bearbeiten", Paprikapulver set lower and saved: '
      'nothing of Paprikapulver comes into the Vorrat', (tester) async {
    // The ruler moves in steps of 5 g, so a pinch of 3 g could only go to 0.
    final app = await pumpGulasch(tester, paprikaGrams: 12);
    await openEditor(tester);
    await tester.tap(
      find.descendant(of: editorRow(2), matching: find.text('Paprikapulver')),
    );
    await settle(tester);
    tester.widget<Slider>(find.byKey(EatRuler.sliderKey)).onChanged!(5);
    await settle(tester);

    await saveEditor(tester);

    expect(app.meal.components.last.name, 'Paprikapulver');
    expect(app.meal.components.last.usedAmount, 5);
    expect(inVorrat(app, 'Paprikapulver'), isEmpty);
    expectNoMadeUpFoods(app);
  });

  // Only "Rückgängig" after an edit exists for a meal (K25; the messages of
  // throwing a meal away carry none, K76). It must give the meal back as it
  // was without making the made-up foods stand in the Vorrat.
  testWidgets('K60: "Rückgängig" after "Bearbeiten": the meal is back as it '
      'was, with its ingredients; no made-up food in the Vorrat', (
    tester,
  ) async {
    final app = await pumpGulasch(tester);
    await openEditor(tester);
    await removeEditorRow(tester, 2, itemId: 'paprika');
    await saveEditor(tester);

    await tapUndo(tester);

    expect(storedIngredients(app), [
      '200 g Zwiebeln',
      '400 g Hackfleisch',
      '3 g Paprikapulver',
    ]);
    expectNoMadeUpFoods(app);
    expect(app.stock('zwiebeln'), 300);
  });

  group('real stock that is empty by now still comes back', () {
    testWidgets('K60: the used-up pack still stands in the Vorrat at 0: '
        '"Auflösen" gives its 200 g back', (tester) async {
      final app = await pumpGulasch(tester, zwiebelnLeft: 0);
      expect(app.stock('zwiebeln'), 0);

      await _unbundle(tester);

      expect(app.stock('zwiebeln'), 200);
      expectNoMadeUpFoods(app);
    });

    testWidgets('K60: the used-up pack is gone from the Vorrat: "Auflösen" '
        'puts Zwiebeln back, 200 g', (tester) async {
      final app = await pumpGulasch(
        tester,
        zwiebelnLeft: 0,
        zwiebelnRowStays: false,
      );
      expect(inVorrat(app, 'Zwiebeln'), isEmpty);

      await _unbundle(tester);

      expect(inVorrat(app, 'Zwiebeln'), hasLength(1));
      expect(app.stock('zwiebeln'), 200);
      expectNoMadeUpFoods(app);
    });

    testWidgets('K60: the used-up pack is gone: taking Zwiebeln out of the '
        'meal puts them back, 200 g', (tester) async {
      final app = await pumpGulasch(
        tester,
        zwiebelnLeft: 0,
        zwiebelnRowStays: false,
      );
      await openMeal(tester);

      await unassignOnDetailPage(tester, 0, itemId: 'zwiebeln');

      expect(app.stock('zwiebeln'), 200);
      expectNoMadeUpFoods(app);
    });
  });
}
