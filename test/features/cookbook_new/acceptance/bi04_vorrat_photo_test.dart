// BI4: a photo given in the Vorrat to the cooked meal of the recipe's last
// cooking becomes the recipe picture; a photo given to a meal of an older
// cooking leaves the recipe as it was.
//
// Red for the right reason today: the recipe has no photo afterwards (the
// photo stays at the meal).
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/features/household/application/household_data_scope.dart';
import 'package:yamt/features/inventory/data/prepared_meal_template_repository.dart';
import 'package:yamt/features/recipes/data/recipe_last_cook_repository.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

import '../../../helpers/fake_prepared_meal_template_repository.dart';
import '../../inventory/acceptance/acceptance_harness.dart' show settle;
import '../../inventory/acceptance/meal_edit_harness.dart';
import '../../inventory/acceptance/rueckfrage_harness.dart';
import '../../kochmodus/application/cook_services_harness.dart';
import 'acceptance_harness.dart' show acceptanceNow, savedRecipe;
import 'ki_harness.dart' show hasOwnPhoto;
import 'picture_fakes.dart';

/// Opens the editor of the meal "meal-1"; the last cooking of the recipe
/// "linsensuppe" made [lastMeal].
Future<FakePreparedMealTemplateRepository> _open(
  WidgetTester tester, {
  required String lastMeal,
}) async {
  final fakes = PictureFakes();
  final kitchen = await CookHarness.open();
  final templates = FakePreparedMealTemplateRepository(
    templates: [savedRecipe(id: 'linsensuppe', name: 'Linsensuppe')],
  );
  final scope = (
    householdId: 'h1',
    firestore: kitchen.firestore,
    cipher: kitchen.cipher,
  );
  final lastCooks = RecipeLastCookRepository(scope: scope);
  await tester.runAsync(() async {
    await lastCooks.save(
      RecipeLastCook(
        recipeId: 'linsensuppe',
        versionId: null,
        cookedAt: acceptanceNow,
        cookingId: 'c2',
        runPortions: 1,
        meals: [
          RecipeLastCookMeal(mealId: lastMeal, portions: 1, inPieces: false),
        ],
        total: const NutritionFacts(kcal: 700),
        lines: const [],
      ),
    );
    for (var i = 0; i < 5; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
  });
  await pumpLinsensuppe(
    tester,
    overrides: [
      ...fakes.overrides,
      householdDataScopeProvider.overrideWithValue(scope),
      recipeLastCookRepositoryProvider.overrideWithValue(lastCooks),
      preparedMealTemplateRepositoryProvider.overrideWithValue(templates),
    ],
  );
  await openEditor(tester);
  await tester.tap(find.byKey(const Key('prepared_meal_edit_picture')));
  await settle(tester);
  await tester.tap(find.byKey(const Key('prepared_meal_edit_picture_file')));
  await settle(tester);
  await saveEditor(tester);
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await settle(tester);
  return templates;
}

void main() {
  testWidgets('BI4: a photo given to the meal of the last cooking is the '
      'recipe picture', (tester) async {
    final templates = await _open(tester, lastMeal: 'meal-1');

    expect(hasOwnPhoto(templates.templates.single), isTrue);
  });

  testWidgets('BI4: a photo given to a meal of an older cooking leaves the '
      'recipe as it was', (tester) async {
    final templates = await _open(tester, lastMeal: 'meal-newer');

    expect(hasOwnPhoto(templates.templates.single), isFalse);
    expect(templates.templates.single.imageUrl, isNull);
  });
}
