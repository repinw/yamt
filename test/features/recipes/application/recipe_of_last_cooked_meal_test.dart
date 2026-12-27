import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/household/application/household_data_scope.dart';
import 'package:yamt/features/recipes/application/recipe_last_cook_providers.dart';

import '../last_cook/last_cook_harness.dart';

void main() {
  late LastCookHarness cooks;
  late ProviderContainer container;

  setUp(() async {
    cooks = await LastCookHarness.open();
    container = ProviderContainer(
      overrides: [
        householdDataScopeProvider.overrideWithValue((
          householdId: 'h1',
          firestore: cooks.firestore,
          cipher: cooks.cipher,
        )),
      ],
    );
    addTearDown(container.dispose);
  });

  Future<String?> recipeOf(String mealId) async {
    // The providers dispose themselves without a listener.
    final recipe = container.listen(
      recipeOfLastCookedMealProvider(mealId),
      (_, _) {},
    );
    addTearDown(recipe.close);
    final cooks = container.listen(recipeLastCooksProvider, (_, _) {});
    addTearDown(cooks.close);
    await container.read(recipeLastCooksProvider.future);
    return recipe.read();
  }

  Future<void> cooked(String recipeId, String cookingId, {String? version}) =>
      cooks.save(
        cooks.model(
          recipeId,
          versionId: version,
          cookedAt: DateTime.utc(2026, 12),
          cookingId: cookingId,
        ),
      );

  test('the meal of a last cooking belongs to its recipe', () async {
    await cooked('r1', 'c1');
    await cooked('r2', 'c2');

    expect(await recipeOf('c1-m'), 'r1');
    expect(await recipeOf('c2-m'), 'r2');
  });

  test('a meal that no last cooking made has no recipe', () async {
    await cooked('r1', 'c1');

    expect(await recipeOf('free-m'), isNull);
  });

  test('before the last cookings are known it is null, never a guess', () {
    final recipe = container.listen(
      recipeOfLastCookedMealProvider('c1-m'),
      (_, _) {},
    );
    addTearDown(recipe.close);

    expect(recipe.read(), isNull);
  });

  test(
    'the meal of an older cooking of the same version has no recipe',
    () async {
      await cooked('r1', 'c1');
      await cooked('r1', 'c2');

      expect(await recipeOf('c1-m'), isNull);
      expect(await recipeOf('c2-m'), 'r1');
    },
  );

  test('another version keeps its own last cooking', () async {
    await cooked('r1', 'c1');
    await cooked('r1', 'c2', version: 'v2');

    expect(await recipeOf('c1-m'), 'r1');
    expect(await recipeOf('c2-m'), 'r1');
  });
}
