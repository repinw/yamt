import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/domain/cooking_difference.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_difference.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';

import '../acceptance/shown_fixtures.dart';
import '../acceptance/version_fixtures.dart';

// F16: what a cooking changes against what it started with, in the order of
// F4. What the recipe ignores from the start is no change.
PreparedMeal _counts() =>
    originalRecipe().copyWith(ignoredRecipeIngredients: const <String>[]);

CookRun _with(
  CookRun run,
  int index,
  CookRunLine Function(CookRunLine line) change,
) => run.copyWith(
  lines: [
    for (final (i, line) in run.lines.indexed)
      if (i == index) change(line) else line,
  ],
);

void main() {
  test('nothing changed: no difference', () {
    final difference = cookingDifference(_counts(), runOf(originalLines));

    expect(difference.portions, isNull);
    expect(difference.parts, isEmpty);
  });

  test('other portions: the difference names them, and no amount counts as '
      'changed because it grows with them', () {
    final difference = cookingDifference(
      _counts(),
      runOf(originalLines, portions: 6),
    );

    expect(difference.portions, 6);
    expect(difference.parts, isEmpty);
  });

  test('an own amount is an amount change of that food', () {
    final run = _with(
      runOf(originalLines),
      0,
      (line) => line.copyWith(amount: () => 400, amountPortions: () => 4),
    );

    final parts = cookingDifference(_counts(), run).parts;

    final changed = parts.single as RecipeAmountChanged;
    expect(changed.food, 'Rinderhack');
    expect(changed.originalAmount, contains('500'));
  });

  test(
    'the rest of a line on the shopping list is no change of its amount',
    () {
      final run = runOf(originalLines).copyWith(
        lines: [
          ...runOf(originalLines).lines.map(
            (line) => line.id == 'line-0'
                ? line.copyWith(amount: () => 400, amountPortions: () => 4)
                : line,
          ),
          addedLine(cookRestLineId('line-0'), '100 g Rinderhack'),
        ],
      );

      expect(cookingDifference(_counts(), run).parts, isEmpty);
    },
  );

  test("a swap names the new food and the Original's", () {
    final run = runOf(originalLines, swaps: {1: 'Chinakohl'});

    final swapped =
        cookingDifference(_counts(), run).parts.single as RecipeFoodSwapped;

    expect(swapped.food, 'Chinakohl');
    expect(swapped.originalFood, 'Spitzkohl');
  });

  test('a line left out is removed; one that does not count is not', () {
    final left = runOf(originalLines, settle: {4: const LineIgnored()});
    final notCounted = left.copyWith(notWeighed: {'line-4'});

    expect(
      cookingDifference(_counts(), left).parts.single,
      isA<RecipeFoodRemoved>().having((part) => part.food, 'food', 'Kümmel'),
    );
    expect(cookingDifference(_counts(), notCounted).parts, isEmpty);
  });

  test('what the recipe ignores from the start is no change when left out', () {
    final run = runOf(originalLines, settle: {4: const LineIgnored()});

    expect(cookingDifference(originalRecipe(), run).parts, isEmpty);
  });

  test('an added line is a new food, at the end', () {
    final run = runOf(
      originalLines,
      swaps: {1: 'Chinakohl'},
      extra: [addedLine('a1', '50 g Sahne')],
    );

    final parts = cookingDifference(_counts(), run).parts;

    expect(parts, hasLength(2));
    expect(parts.last, isA<RecipeFoodAdded>());
    expect((parts.last as RecipeFoodAdded).food, 'Sahne');
  });
}
