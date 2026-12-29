import 'package:collection/collection.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/recipes/data/recipe_last_cook_repository.dart';
import 'package:yamt/features/recipes/domain/newest_last_cook.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

part 'recipe_last_cook_providers.g.dart';

/// Watches the last cookings of the household. The one listener that the
/// providers below share.
@riverpod
Stream<List<RecipeLastCook>> recipeLastCooks(Ref ref) =>
    ref.watch(recipeLastCookRepositoryProvider).watchAll();

/// The last cooking of each recipe, of whichever version was cooked last, by
/// recipe id.
@riverpod
Future<Map<String, RecipeLastCook>> newestRecipeLastCooks(Ref ref) async =>
    newestLastCookPerRecipe(await ref.watch(recipeLastCooksProvider.future));

/// The own last cooking of the version [versionId] of the recipe [recipeId],
/// `null` for the original; `null` while that version was never cooked.
@riverpod
Future<RecipeLastCook?> recipeLastCook(
  Ref ref,
  String recipeId,
  String? versionId,
) async {
  final lastCooks = await ref.watch(recipeLastCooksProvider.future);
  return lastCooks.firstWhereOrNull(
    (last) => last.recipeId == recipeId && last.versionId == versionId,
  );
}

/// Whether the version [versionId] of the recipe [recipeId], `null` for the
/// original, has values of its own last cooking; `false` while they load.
@riverpod
bool hasCookedRecipeValues(Ref ref, String recipeId, String? versionId) =>
    ref
        .watch(recipeLastCooksProvider)
        .value
        ?.any(
          (last) => last.isOf(recipeId, versionId) && last.total.kcal != null,
        ) ??
    false;

/// The recipe whose last cooking made the meal [mealId]; `null` for every
/// other meal, such as one of an older cooking or a combined one.
@riverpod
String? recipeOfLastCookedMeal(Ref ref, String mealId) => ref
    .watch(recipeLastCooksProvider)
    .value
    ?.firstWhereOrNull(
      (last) => last.meals.any((meal) => meal.mealId == mealId),
    )
    ?.recipeId;
