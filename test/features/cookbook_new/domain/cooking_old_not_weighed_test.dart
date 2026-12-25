// P43, F16: a cooking that app 3.11.1 started, whose RECIPE itself marks Salz
// as left out: Salz is stored ignored and in `not_weighed` (the old "zählt
// nicht mit"). When the cook changed nothing, the changes of the recipe page
// do not list "+ Salz".
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/domain/cooking_difference.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_difference.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';

import '../acceptance/recipe_page_fixtures.dart';
import '../acceptance/shown_fixtures.dart';
import '../acceptance/version_fixtures.dart' show originalLines;

const _salz = 'Salz';

void main() {
  final lines = [...originalLines, _salz];
  final recipe = pageOriginal().copyWith(
    recipeIngredients: lines,
    ignoredRecipeIngredients: const [_salz],
  );
  final place = lines.length - 1;

  test('P43: Salz left out by the recipe, stored ignored and not weighed: '
      'the cook changed nothing, no "+ Salz"', () {
    final run = runOf(
      lines,
      ignored: const [_salz],
    ).withNotWeighed('line-$place');

    final difference = cookingDifference(recipe, run);

    expect(
      [
        for (final part in difference.parts)
          if (part is RecipeFoodAdded) part.food,
      ],
      isNot(contains(_salz)),
      reason: 'a line the recipe left out and the cook did not touch',
    );
    expect(difference.isEmpty, isTrue);
  });
}
