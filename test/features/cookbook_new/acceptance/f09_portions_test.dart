// F9: "Portionen" makes every amount grow or shrink with it, computed from
// the Original; an amount changed before and a line added scale by the same
// factor. Only the portions changed: the values per portion stay, the AI is
// not asked. A line the text scaling leaves alone still grows by the factor:
// "1,250 kg Mehl" reads about 1,875 kg, "2-3 Eier" reads "3-4,5 Eier" (both
// numbers scale), "1 Prise Salz" stays as it is (decision 2026-12-24).
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';

import 'edit_harness.dart';

void main() {
  /// A recipe whose lines the text scaling does not understand.
  PreparedMeal odd() {
    const lines = ['1,250 kg Mehl', '2-3 Eier', '1 Prise Salz', '500 g Hack'];
    return originalRecipe().copyWith(
      recipeIngredients: lines,
      ignoredRecipeIngredients: const <String>[],
      recipeIngredientAmountConversions: const {},
      recipeLineWeights: const {},
      recipeEstimate: estimateOf(
        lines,
        4,
        values: const [400.0, 400.0, 400.0, 400.0],
      ),
      recipeAiAssignment: null,
    );
  }

  testWidgets('F9: "Portionen" from 4 to 6: 750 g Rinderhack, 1,2 kg '
      'Spitzkohl; every amount x 1,5', (tester) async {
    final edit = await openEditor(tester);

    await edit.setPortions(6);

    expect(edit.rowText(0), contains('750 g'));
    expect(edit.rowText(0), contains('Rinderhack'));
    expect(edit.rowText(1), contains('1,2 kg'));
    expect(edit.rowText(1), contains('Spitzkohl'));
    expect(edit.rowText(2), contains('300 g'));
  });

  testWidgets('F9: Rinderhack set to 400 g, then 6 portions: "600 g" and '
      '"statt 750 g"', (tester) async {
    final edit = await openEditor(tester);

    await edit.setAmount(0, '400');
    await edit.setPortions(6);

    expect(edit.rowText(0), contains('600 g'));
    expect(edit.rowText(0), contains('statt 750 g'));
  });

  testWidgets('F9: "50 g Sahne" added, then 6 portions: "75 g" Sahne', (
    tester,
  ) async {
    final edit = await openEditor(tester);

    await edit.addLine('50 g Sahne');
    await edit.setPortions(6);

    expect(edit.rowText(5), contains('75 g'));
    expect(edit.rowText(5), contains('Sahne'));
  });

  testWidgets('F9: 6 portions and back to 4: every amount as at the start, '
      'and nothing counts as changed', (tester) async {
    final edit = await openEditor(tester);
    final start = [for (var i = 0; i < 5; i++) edit.rowText(i)];

    await edit.setPortions(6);
    await edit.setPortions(4);

    expect([for (var i = 0; i < 5; i++) edit.rowText(i)], start);
    await edit.next();
    expect(edit.saveSheet, findsNothing);
    expect(edit.open, findsNothing);
    expect(await edit.stored(), isEmpty);
  });

  testWidgets('F9: only the portions changed: the sheet says "Für 6", the '
      'saved Fassung keeps the values per portion, no AI call', (tester) async {
    final edit = await openEditor(tester);
    await edit.setPortions(6);

    await edit.next();

    expect(
      txt('Für 6', within: find.byKey(key('recipe-save-difference'))),
      findsOneWidget,
    );
    await edit.tapLabel('Als neue Fassung');
    final saved = (await edit.stored()).single;
    expect(saved.portions, 6);
    expect(saved.ingredients.first, contains('750 g'));
    expect(saved.originals, originalLines);
    expect(saved.estimate!.kcal, 400);
    expect(saved.estimate!.portions, 6);
    expect(saved.estimate!.isFor(saved.ingredients, 6), isTrue);
    expect(edit.app.estimates.calls, 0);
    expect(edit.app.assignments.calls, 0);
    expect(edit.original.totalPortions, 4);
    expect(edit.original.recipeIngredients, originalLines);
  });

  testWidgets('F9: lines the text scaling leaves alone still grow: the Mehl '
      'shows no old amount and the values per portion stay', (tester) async {
    final edit = await openEditor(tester, recipes: [odd()]);

    await edit.setPortions(6);

    expect(edit.rowText(0), contains('Mehl'));
    expect(edit.rowText(0), isNot(contains('1,250')));
    expect(edit.rowText(0), isNot(contains('1,25 kg')));
    expect(edit.rowText(0), matches(RegExp('1[.,]?875|1[.,]88')));
    expect(edit.rowText(1), contains('3-4,5'));
    expect(edit.rowText(1), contains('Eier'));
    expect(edit.rowText(2), contains('1 Prise'));
    expect(edit.rowText(2), isNot(contains('1,5')));
    expect(edit.rowText(3), contains('750 g'));
    await edit.next();
    await edit.tapLabel('Als neue Fassung');
    final saved = (await edit.stored()).single;
    expect(saved.estimate!.kcal, 400);
    expect(saved.estimate!.lines, hasLength(4));
    for (final line in saved.estimate!.lines!) {
      expect(line.kcal, 600, reason: 'Every line grows by 1,5.');
    }
    expect(edit.app.estimates.calls, 0);
  });
}
