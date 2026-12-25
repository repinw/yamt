import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/domain/inventory_amount_parser.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/recipes/domain/template_ingredient_requirement.dart';

import 'version_cooking_harness.dart';

// F22: what a Fassung says about the weight of one piece reaches the cooking:
// the cooking weighs "2 Zwiebeln" with the piece weight of the Fassung.
void main() {
  test('F22: the piece weight of a Fassung is the piece weight of the '
      'cooking line', () async {
    final household = await VersionCookingHarness.open();
    await household.save(
      cookVersion(
        id: 'v-zwiebel',
        ingredients: const ['2 Zwiebeln', '200 g Reis'],
        amountConversions: const {
          '2 Zwiebeln': RecipeIngredientAmountConversion(
            amountPerPiece: 90,
            unit: InventoryAmountUnit.gram,
          ),
        },
      ),
    );
    const target = KochmodusTarget.recipe(
      recipeId: versionCookingRecipeId,
      versionId: 'v-zwiebel',
    );

    await household.openPage(target);

    final run = household.view(target)!.run;
    expect(
      run.lineOf('line-0')!.conversion,
      const CookLineConversion(
        amountPerPiece: 90,
        unit: TemplateIngredientUnit.gram,
      ),
    );
    expect(run.lineOf('line-1')!.conversion, isNull);
  });

  test('F22: the Original keeps its own piece weights', () async {
    final household = await VersionCookingHarness.open();
    await household.save(
      cookVersion(
        id: 'v-zwiebel',
        ingredients: const ['2 Zwiebeln'],
        originals: const [null],
        amountConversions: const {
          '2 Zwiebeln': RecipeIngredientAmountConversion(
            amountPerPiece: 90,
            unit: InventoryAmountUnit.gram,
          ),
        },
      ),
    );
    const original = KochmodusTarget.recipe(recipeId: versionCookingRecipeId);

    await household.openPage(original);

    final run = household.view(original)!.run;
    expect(
      run.lines.map((line) => line.conversion),
      everyElement(isNull),
      reason: 'The Original has no piece weight of the Fassung.',
    );
  });
}
