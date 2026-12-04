import 'package:yamt/features/inventory/domain/recipe_ai_assignment.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';
import 'package:yamt/features/shoppinglist/domain/shopping_shelf.dart';

/// The id the start service gives recipe line [index] of a run.
String cookRecipeLineId(int index) => '$_prefix$index';

const _prefix = 'line-';

/// The AI [assignment] of the recipe that [run] cooks, or `null` while there
/// is none or it was made for other ingredient lines or steps than the run
/// holds. Only such an assignment may be read; without it every line shows
/// the general symbol and no step names a line.
RecipeAiAssignment? cookAssignmentOf(
  CookRun run,
  RecipeAiAssignment? assignment,
) {
  if (assignment == null) return null;
  final recipeLines = run.lines.where(
    (line) => line.origin == CookLineOrigin.recipe,
  );
  if (recipeLines.length > assignment.lines.length) return null;
  final lines = [
    for (var index = 0; index < assignment.lines.length; index++)
      run.lineOf(cookRecipeLineId(index))?.text,
  ];
  return lines.contains(null) ||
          !assignment.isFor(lines.nonNulls.toList(), run.steps)
      ? null
      : assignment;
}

/// The index of the recipe line that has the id [lineId], `null` for a line
/// that is not one.
int? cookRecipeLineIndex(String lineId) => lineId.startsWith(_prefix)
    ? int.tryParse(lineId.substring(_prefix.length))
    : null;

/// The AI's symbol of the line [lineId] by [assignment] (see
/// [cookAssignmentOf]); [ShoppingItemIcon.other], the general symbol, without
/// one and for a line that is not a recipe line.
ShoppingItemIcon cookLineSymbol(RecipeAiAssignment? assignment, String lineId) {
  final index = cookRecipeLineIndex(lineId);
  return assignment == null || index == null || index >= assignment.lines.length
      ? ShoppingItemIcon.other
      : assignment.symbolOf(index);
}
