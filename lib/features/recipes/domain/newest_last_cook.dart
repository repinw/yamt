import 'package:collection/collection.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

/// The one cooked last of [lastCooks] for every recipe, by recipe id. A
/// Fassung kept from a cooking has a record of the same time; of those, the
/// same one is taken each time: the Original's, else "Wie letztes Mal"'s, else
/// that of the lowest version id.
Map<String, RecipeLastCook> newestLastCookPerRecipe(
  Iterable<RecipeLastCook> lastCooks,
) {
  String rank(RecipeLastCook last) => switch (last.versionId) {
    null => '0',
    lastCookVersionId => '1',
    final id => '2$id',
  };
  return {
    // The last one of a recipe wins.
    for (final last in lastCooks.sorted((a, b) {
      final byTime = a.cookedAt.compareTo(b.cookedAt);
      return byTime != 0 ? byTime : rank(b).compareTo(rank(a));
    }))
      last.recipeId: last,
  };
}
