import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/'
    'cookbook_sorted_recipes.dart';
import 'package:yamt/features/inventory/application/prepared_meal_templates.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/recipes/application/recipe_last_cook_providers.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

import '../../../../support/prepared_meal_test_data.dart';

PreparedMeal _recipe(String id, String name, DateTime added) =>
    preparedMealTestData(
      id: id,
      name: name,
    ).copyWith(recipeIngredients: const ['200 g Nudeln'], createdAt: added);

RecipeLastCook _cooked(String id) => RecipeLastCook(
  recipeId: id,
  versionId: null,
  cookedAt: DateTime.utc(2026, 12, 20),
  cookingId: 'c',
  runPortions: 1,
  meals: [RecipeLastCookMeal(mealId: 'm', portions: 1, inPieces: false)],
  total: const NutritionFacts(kcal: 351),
  lines: const [],
);

final PreparedMeal _old = _recipe('old', 'Old', DateTime.utc(2026, 1, 1, 12));
final PreparedMeal _fresh = _recipe(
  'fresh',
  'Fresh',
  DateTime.utc(2026, 11, 1, 12),
);

ProviderContainer _container({
  required Future<List<PreparedMeal>> templates,
  required Future<Map<String, RecipeLastCook>> lastCooks,
}) {
  final container = ProviderContainer(
    overrides: [
      preparedMealTemplatesProvider.overrideWith(
        (ref) => Stream.fromFuture(templates),
      ),
      newestRecipeLastCooksProvider.overrideWith((ref) => lastCooks),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

Future<List<String>?> _settled(ProviderContainer container) async {
  container.listen(cookbookSortedRecipesProvider, (_, _) {});
  for (var i = 0; i < 5; i++) {
    await Future<void>.delayed(Duration.zero);
  }
  return container
      .read(cookbookSortedRecipesProvider)
      ?.map((recipe) => recipe.meal.id)
      .toList();
}

void main() {
  test('null while the recipes load', () async {
    final container = _container(
      templates: Completer<List<PreparedMeal>>().future,
      lastCooks: Future.value(const {}),
    );
    expect(await _settled(container), isNull);
  });

  test('null while the last cookings load', () async {
    final container = _container(
      templates: Future.value([_old, _fresh]),
      lastCooks: Completer<Map<String, RecipeLastCook>>().future,
    );
    expect(await _settled(container), isNull);
  });

  test('both loaded: the recipes in the order of the cookings', () async {
    final container = _container(
      templates: Future.value([_fresh, _old]),
      lastCooks: Future.value({'old': _cooked('old')}),
    );
    expect(await _settled(container), ['old', 'fresh']);
  });

  test('last cookings failed: every recipe counts as never cooked', () async {
    final container = _container(
      templates: Future.value([_old, _fresh]),
      lastCooks: Future<Map<String, RecipeLastCook>>.error(
        Exception('unreadable'),
      ),
    );
    final ids = await _settled(container);
    expect(ids, ['fresh', 'old']);
    final recipes = container.read(cookbookSortedRecipesProvider)!;
    expect(recipes.every((recipe) => recipe.lastCook == null), isTrue);
  });
}
