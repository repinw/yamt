import 'dart:math' show max;

import 'package:collection/collection.dart';
import 'package:yamt/features/cookbook_new/domain/last_time.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_version.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';

/// The portions that the amounts in [steps] are written for. A cooking [run]
/// of the Original keeps those it started with. Else they are the
/// [original]'s while the steps are its own, else those of the steps "Wie
/// letztes Mal" ([lastTime]) took over, else those of the Fassung [version].
int stepTextPortions({
  required PreparedMeal original,
  required List<String> steps,
  RecipeVersion? version,
  LastTimeRecipe? lastTime,
  CookRun? run,
}) {
  if (run != null && run.versionId == null) return run.basePortions;
  final originalPortions = max(1, original.totalPortions);
  if (const ListEquality<String>().equals(steps, original.recipeInstructions)) {
    return originalPortions;
  }
  return lastTime?.textPortions ?? version?.portions ?? originalPortions;
}
