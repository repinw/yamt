// The example of the criteria ZS1 to ZS5: "Hack-Spitzkohl-Pfanne mit Reis"
// for 4 portions with the values of each whole line.
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/recipe_estimate.dart';

import 'version_fixtures.dart';

const panLines = [
  '500 g Rinderhack',
  '800 g Spitzkohl',
  '200 g Möhren',
  '1 Zwiebel',
  '2 Knoblauchzehen',
  '240 g Reis (roh)',
  '10 g Öl',
  '2 TL Paprikapulver',
  '1 TL Kümmel',
];

/// kcal, fat, carbs, and protein of each whole line.
const panLineValues = [
  [1250, 100, 0, 86],
  [200, 2, 32, 12],
  [80, 1, 16, 2],
  [28, 0, 5, 1],
  [8, 0, 2, 0],
  [840, 2, 186, 17],
  [90, 10, 0, 0],
  [18, 1, 2, 1],
  [10, 0, 1, 1],
];

/// The estimate of the example: with the values per line, or with
/// [hasLines] off the old one of only "≈ 675 kcal" F 29 KH 62 E 41.
RecipeEstimate panEstimate({bool hasLines = true}) {
  double perPortion(int value) =>
      panLineValues.fold<int>(0, (sum, line) => sum + line[value]) / 4;
  return RecipeEstimate(
    kcal: hasLines ? perPortion(0) : 675,
    fat: hasLines ? perPortion(1) : 29,
    carbs: hasLines ? perPortion(2) : 62,
    protein: hasLines ? perPortion(3) : 41,
    portions: 4,
    linesKey: recipeLinesKey(panLines),
    createdAt: versionNow,
    lines: !hasLines
        ? null
        : [
            for (final line in panLineValues)
              RecipeLineNutrition(
                kcal: line[0].toDouble(),
                fat: line[1].toDouble(),
                carbs: line[2].toDouble(),
                protein: line[3].toDouble(),
              ),
          ],
  );
}

/// The example recipe; its id is that of the other example (`recipeId`).
PreparedMeal panRecipe({bool hasLines = true}) => originalRecipe().copyWith(
  recipeIngredients: panLines,
  ignoredRecipeIngredients: const <String>[],
  recipeEstimate: panEstimate(hasLines: hasLines),
);
