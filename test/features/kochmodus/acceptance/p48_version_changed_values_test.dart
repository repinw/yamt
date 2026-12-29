// P48 to P50, "Values of a row": another member saves the Fassung that is
// being cooked. The new estimate is for other lines, so no row shows it.
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/recipe_estimate.dart';
import 'package:yamt/features/inventory/domain/recipe_version.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';

import '../presentation/controllers/kochmodus_controller_harness.dart';
import 'version_cooking_harness.dart';

const _lines = ['1 Zwiebel', '500 g Hähnchenhack', '200 g Reis'];
const _kcal = [28.0, 600.0, 700.0];

const _target = KochmodusTarget.recipe(
  recipeId: versionCookingRecipeId,
  versionId: 'v-1',
);

/// The Fassung with the example's lines from [first] on, for [portions],
/// and the estimate of exactly these lines.
RecipeVersion _version({int first = 0, int portions = 2}) {
  final lines = _lines.sublist(first);
  return cookVersion(
    id: 'v-1',
    portions: portions,
    ingredients: lines,
    originals: [for (final _ in lines) null],
    estimate: RecipeEstimate(
      kcal: 100,
      fat: 1,
      carbs: 1,
      protein: 1,
      portions: portions,
      linesKey: recipeLinesKey(lines),
      createdAt: kochmodusNow,
      lines: [
        for (final kcal in _kcal.sublist(first))
          RecipeLineNutrition(kcal: kcal, fat: 1, carbs: 1, protein: 1),
      ],
    ),
  );
}

void main() {
  for (final (what, changed) in [
    ('without its first line', _version(first: 1)),
    ('for other portions', _version(portions: 4)),
  ]) {
    test('P48: the Fassung is saved $what while it is cooked: no row shows '
        'the value of another line', () async {
      final household = await VersionCookingHarness.open();
      await household.save(_version());
      await household.openPage(_target);
      List<double?> shown() => [
        for (final line in household.view(_target)!.lines)
          line.values?.facts.kcal,
      ];
      await household.cook.runs.create(household.view(_target)!.run);
      await household.settle();
      expect(shown(), _kcal);

      await household.save(changed);
      await household.settle();

      expect(shown(), [null, null, null]);
    });
  }
}
