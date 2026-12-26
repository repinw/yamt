import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/application/recipe_last_cook_lines.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

import '../../../helpers/prepared_meal_edit_harness.dart';
import '../../kochmodus/kochmodus_fixtures.dart';
import '../../recipes/cook_run_fixtures.dart';

// P28 (user 2026-12-26, "abziehen"): a "nicht gewogen" line that kept a real
// food of mine takes from it, so the last cooking names that food; the
// estimated food of a "nicht gewogen" line is nothing the cook took.

void main() {
  RecipeLastCookLine lineOf({required bool estimate}) {
    final jar = gramItem(
      'jar',
      'Paprikapulver',
      grams: 94,
    ).copyWith(aiEstimated: estimate, neverStocked: estimate);
    final run = buildCookRun(
      lines: [
        textLine(
          'a',
          '2 TL Paprikapulver',
          settlement: assigned({'jar': 6}),
          addedItemIds: estimate ? const ['jar'] : const [],
        ),
      ],
    ).withEstimateNotWeighed('a');

    return recipeLastCookLines(run, [
      mealOf([componentOf(jar, 6)]),
    ]).single;
  }

  test('P28: "nicht gewogen" with my own jar: the last cooking names the '
      'jar and says "nicht gewogen"', () {
    final line = lineOf(estimate: false);

    expect(line.food, 'Paprikapulver');
    expect(line.state, RecipeLastCookLineState.notWeighed);
  });

  test('P28: "nicht gewogen" with an estimated food: no food is named '
      '(the estimate is nothing the cook took)', () {
    final line = lineOf(estimate: true);

    expect(line.food, isNull);
    expect(line.state, RecipeLastCookLineState.notWeighed);
  });
}
