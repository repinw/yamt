import 'package:yamt/features/cookbook_new/domain/recipe_version.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';

/// [recipe] as the cooking [run] cooks it: the recipe lines, steps, and base
/// portions the cooking started with, never those the recipe or its Fassung
/// have now. The rest comes from [version], the Fassung of the cooking, or
/// from [recipe] for a cooking of the Original. Without the Fassung the
/// cooking names (deleted meanwhile), there is no estimate: the Original's is
/// for other lines. An estimate counts only while it fits the cooking's lines.
PreparedMeal cookedRecipe(
  PreparedMeal recipe,
  CookRun run,
  RecipeVersion? version,
) {
  final base = switch (version) {
    final version? => version.applyTo(recipe),
    null when run.versionId == null => recipe,
    null => recipe.copyWith(recipeEstimate: null, recipeAiAssignment: null),
  };
  return base.copyWith(
    totalPortions: run.basePortions,
    remainingPortions: run.basePortions,
    recipeIngredients: [
      for (final line in run.lines)
        if (line.origin == CookLineOrigin.recipe) line.text,
    ],
    recipeInstructions: run.steps,
  );
}
