import 'package:meta/meta.dart';
import 'package:yamt/core/domain/local_day_window.dart';
import 'package:yamt/core/domain/nutrition_facts.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_ingredient_lines.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

/// The orders the Kochbuch offers for its recipes, in the order of its menu.
enum CookbookSortOrder {
  /// Cooked last first; never cooked ones below, newest first.
  lastCooked,

  /// The day it came into the Kochbuch, newest first.
  newest,

  /// By name, "Ä" with "A" and "ß" as "ss".
  name,

  /// The fewest kcal per portion first; recipes without kcal last.
  fewestKcal,
}

/// A saved recipe as the Kochbuch list shows it.
@immutable
class CookbookRecipe {
  /// Creates the entry of [meal] with the [lastCook] of whichever of its
  /// versions was cooked last.
  const new({required this.meal, this.lastCook});

  /// The saved recipe.
  final PreparedMeal meal;

  /// The last cooking; `null` while it was never cooked.
  final RecipeLastCook? lastCook;

  /// What one portion holds: that of the last cooking, else the estimate;
  /// `null` without either. Unknown nutrients are `null`.
  NutritionFacts? get portionValues {
    if (lastCook case final last?) return last.perPortion;
    final estimate = meal.fittingRecipeEstimate;
    return estimate == null
        ? null
        : NutritionFacts(
            kcal: estimate.kcal,
            protein: estimate.protein,
            carbs: estimate.carbs,
            fat: estimate.fat,
          );
  }

  /// Whether [portionValues] are a guess, shown with "≈".
  bool get isEstimated =>
      portionValues != null && (lastCook?.isEstimated ?? true);
}

/// The recipes of [templates] in [order], favourites among the others. A
/// template without recipe ingredients is a Vorlage and no recipe.
/// [lastCooks] holds the last cooking per recipe id.
List<CookbookRecipe> orderedCookbookRecipes({
  required Iterable<PreparedMeal> templates,
  required Map<String, RecipeLastCook> lastCooks,
  required CookbookSortOrder order,
}) {
  final recipes = [
    for (final meal in templates)
      if (meal.recipeIngredients.isNotEmpty)
        CookbookRecipe(meal: meal, lastCook: lastCooks[meal.id]),
  ];
  return recipes..sort((left, right) => _compare(left, right, order));
}

/// How many recipes [recentlyCookedRecipes] holds at most.
const _recentMost = 10;

/// The [recipes] cooked last, newest cooking first and at most ten; recipes
/// cooked at the same time stand by name.
List<CookbookRecipe> recentlyCookedRecipes(Iterable<CookbookRecipe> recipes) {
  final cooked = recipes.where((recipe) => recipe.lastCook != null).toList()
    ..sort((left, right) {
      final result = right.lastCook!.cookedAt.compareTo(
        left.lastCook!.cookedAt,
      );
      return result != 0 ? result : _byName(left.meal, right.meal);
    });
  return cooked.take(_recentMost).toList();
}

/// The favourites among [recipes] (the stored mark `pinned`), by name.
List<CookbookRecipe> favouriteRecipes(Iterable<CookbookRecipe> recipes) =>
    recipes.where((recipe) => recipe.meal.isPinned).toList()
      ..sort((left, right) => _byName(left.meal, right.meal));

int _compare(
  CookbookRecipe left,
  CookbookRecipe right,
  CookbookSortOrder order,
) {
  final result = switch (order) {
    CookbookSortOrder.lastCooked => _byLastCooked(left, right),
    CookbookSortOrder.newest => _addedDay(right).compareTo(_addedDay(left)),
    CookbookSortOrder.name => 0,
    CookbookSortOrder.fewestKcal => _knownFirst(
      // The rounded kcal, as the rows show them.
      left.portionValues?.kcal?.round(),
      right.portionValues?.kcal?.round(),
      (a, b) => a.compareTo(b),
    ),
  };
  return result != 0 ? result : _byName(left.meal, right.meal);
}

int _byLastCooked(CookbookRecipe left, CookbookRecipe right) {
  final cooked = _knownFirst(
    left.lastCook?.cookedAt,
    right.lastCook?.cookedAt,
    (a, b) => b.compareTo(a),
  );
  return cooked != 0
      ? cooked
      : right.meal.createdAt.compareTo(left.meal.createdAt);
}

// A missing value stands behind every known one.
int _knownFirst<T extends Object>(
  T? left,
  T? right,
  int Function(T left, T right) compare,
) {
  if (left == null) return right == null ? 0 : 1;
  return right == null ? -1 : compare(left, right);
}

DateTime _addedDay(CookbookRecipe recipe) =>
    normalizeLocalDay(recipe.meal.createdAt.toLocal());

int _byName(PreparedMeal left, PreparedMeal right) {
  final result = _sortName(left.name).compareTo(_sortName(right.name));
  return result != 0 ? result : left.id.compareTo(right.id);
}

String _sortName(String name) => name
    .toLowerCase()
    .replaceAll('ä', 'a')
    .replaceAll('ö', 'o')
    .replaceAll('ü', 'u')
    .replaceAll('ß', 'ss');
