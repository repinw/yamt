import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/kochmodus/application/cook_run_finish_service.dart';
import 'package:yamt/features/recipes/domain/cook_line_settlement.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_changes.dart';
import 'package:yamt/features/recipes/domain/cook_run_parts.dart';

import '../../../helpers/fake_kitchen_utensil_repository.dart';
import '../../../helpers/fake_prepared_meal_template_repository.dart';
import '../../../helpers/no_last_cook.dart';
import '../../recipes/cook_run_fixtures.dart';
import '../application/cook_services_harness.dart';
import '../kochmodus_fixtures.dart';

// P2: a line "Nicht wiegen" stays in the recipe and in the steps; it is not a
// line that was left out. Free cooking that ends with "Ins Kochbuch" saves
// the recipe: the "Nicht wiegen" line is in it, but not as left out.

void main() {
  test('P2: "Ins Kochbuch" saves a "Nicht wiegen" line as a line of the '
      'recipe, not as left out; a "Weglassen" line stays left out', () async {
    final harness = await CookHarness.open();
    await harness.stock([stockItem('rice', 800)]);
    final templates = FakePreparedMealTemplateRepository();
    final service = CookRunFinishService(
      runs: harness.runs,
      inventory: harness.inventory,
      meals: harness.meals,
      templates: templates,
      clock: () => DateTime.utc(2026, 11, 7, 12),
      lastCook: noLastCook(),
      utensils: FakeKitchenUtensilRepository(),
    );
    final run =
        freeRun([
              textLine('line-0', '2 Eier', settlement: assigned({'rice': 300})),
              textLine('line-1', '1 TL Paprikapulver'),
              textLine(
                'line-2',
                '1 TL Kümmel',
                settlement: const LineIgnored(),
              ),
            ], pots: CookPotsChosen(pots: const [cookPotA], inCans: false))
            .copyWith(
              step: CookRunStep.portion,
              meals: const [
                CookMealDraft(
                  potId: 'pot-a',
                  name: 'Eintopf',
                  count: 4,
                  inPieces: false,
                  grossWeight: 2400,
                ),
              ],
              toCookbook: true,
            )
            .withNotWeighed('line-1');
    await harness.start(run);

    await service.finish('recipe-t1');
    await harness.settle();

    final recipe = templates.templates.single;
    expect(recipe.recipeIngredients, [
      '2 Eier',
      '1 TL Paprikapulver',
      '1 TL Kümmel',
    ]);
    expect(recipe.ignoredRecipeIngredients, ['1 TL Kümmel']);
  });
}
