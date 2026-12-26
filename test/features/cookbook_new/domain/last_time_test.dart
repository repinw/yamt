// F5, F15, F22 at the domain: "Wie letztes Mal" of a recipe and its last
// cooking, for the cooked portions and for others.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/domain/last_time.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

import '../acceptance/f_last_time_harness.dart';
import '../acceptance/recipe_page_harness.dart';

void main() {
  final original = pageOriginal();

  test('F5: at the cooked portions: 6 portions, 850 g Rinderhack, Kümmel '
      'left out, no question', () {
    final last = lastTimeRecipe(original, sixCook());

    expect(last.version.id, lastCookId);
    expect(last.version.portions, 6);
    expect(last.cookedPortions, 6);
    expect(last.version.ingredients, contains('850 g Rinderhack'));
    expect(last.omitted, {4});
    expect(last.questions, isEmpty);
    expect(last.cookingId, 'cook-1');
  });

  test('F15: at 4 portions only Rinderhack asks, the others are the '
      "Original's", () {
    final last = lastTimeRecipe(
      original,
      sixCook(swap: 'Chinakohl'),
      portions: 4,
    );

    expect(last.version.portions, 4);
    expect(last.questions.keys, [0]);
    expect(last.questions[0]!.amount, contains('850'));
    expect(last.questions[0]!.originalAmount, contains('500'));
    expect(last.version.ingredients[0], '850 g Rinderhack');
    expect(last.version.ingredients[2], '200 g Möhren');
  });

  test('F15: "Bei 850 g bleiben" ends the question, "Original: 500 g" '
      'takes 500 g', () {
    final kept = lastTimeRecipe(
      original,
      sixCook(),
      portions: 4,
      answers: (kept: {0}, original: <int>{}),
    );
    final asOriginal = lastTimeRecipe(
      original,
      sixCook(),
      portions: 4,
      answers: (kept: <int>{}, original: {0}),
    );

    expect(kept.questions, isEmpty);
    expect(kept.version.ingredients[0], '850 g Rinderhack');
    expect(asOriginal.questions, isEmpty);
    expect(asOriginal.version.ingredients[0], '500 g Rinderhack');
  });

  test('F15: back at the cooked portions nothing asks', () {
    final last = lastTimeRecipe(original, sixCook(), portions: 6);

    expect(last.questions, isEmpty);
    expect(last.version.ingredients[0], '850 g Rinderhack');
  });

  test("F4: 800 g (under 10 % off 750 g) is the Original's amount", () {
    final last = lastTimeRecipe(original, sixCook(hack: 800), portions: 4);

    expect(last.questions, isEmpty);
    expect(last.version.ingredients[0], '500 g Rinderhack');
  });

  test('F7: a record without lines of a recipe reads as the Original', () {
    final last = lastTimeRecipe(
      original,
      lastCook(lines: <RecipeLastCookLine>[]),
    );

    expect(last.version.ingredients, original.recipeIngredients);
    expect(last.difference.isEmpty, isTrue);
    expect(last.omitted, isEmpty);
  });

  test('F4: "Nicht wiegen" on the Kümmel is no change, left out is', () {
    final notWeighed = lastTimeRecipe(original, lastCook());
    final omitted = lastTimeRecipe(original, lastCook(lines: cookedLines()));

    expect(notWeighed.omitted, isEmpty);
    expect(notWeighed.difference.isEmpty, isTrue);
    expect(omitted.omitted, {4});
    expect(omitted.difference.isEmpty, isFalse);
  });
}
