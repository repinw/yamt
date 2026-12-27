import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/cookbook_new/domain/cookbook_recipe_order.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/'
    'cookbook_sort_controller.dart';
import 'package:yamt/features/inventory/application/prepared_meal_templates.dart';
import 'package:yamt/features/recipes/application/recipe_last_cook_providers.dart';

part 'cookbook_sorted_recipes.g.dart';

/// The recipes of the Kochbuch in the order it shows them, the one place that
/// order comes from; `null` while the recipes or their last cookings load.
/// Without readable last cookings every recipe counts as never cooked.
@riverpod
List<CookbookRecipe>? cookbookSortedRecipes(Ref ref) {
  final templates = ref.watch(preparedMealTemplatesProvider).value;
  final lastCooks = ref.watch(newestRecipeLastCooksProvider);
  final order = ref.watch(cookbookSortControllerProvider);
  if (templates == null || !(lastCooks.hasValue || lastCooks.hasError)) {
    return null;
  }
  return orderedCookbookRecipes(
    templates: templates,
    lastCooks: lastCooks.value ?? const {},
    order: order,
  );
}

/// The recipes of the two rows of cards above the list: the ones cooked last
/// and the favourites; `null` while the recipes load.
@riverpod
({List<CookbookRecipe> recent, List<CookbookRecipe> favourites})?
cookbookCardRecipes(Ref ref) {
  final recipes = ref.watch(cookbookSortedRecipesProvider);
  return recipes == null
      ? null
      : (
          recent: recentlyCookedRecipes(recipes),
          favourites: favouriteRecipes(recipes),
        );
}
