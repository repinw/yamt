import 'package:yamt/features/inventory/domain/recipe_ai_assignment.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/cook_run_line.dart';

/// The id the start service gives recipe line [index] of a run.
String cookRecipeLineId(int index) => '$_prefix$index';

const _prefix = 'line-';

/// The AI [assignment] of the recipe that [run] cooks, or `null` while there
/// is none or it was made for other ingredient lines or steps than the run
/// holds. Only such an assignment may be read; without it no step names a
/// line.
RecipeAiAssignment? cookAssignmentOf(
  CookRun run,
  RecipeAiAssignment? assignment,
) {
  if (assignment == null) return null;
  final count = run.lines
      .where((line) => line.origin == CookLineOrigin.recipe)
      .length;
  final lines = [
    for (var index = 0; index < count; index++)
      run.lineOf(cookRecipeLineId(index))?.text,
  ];
  return lines.contains(null) ||
          !assignment.isFor(lines.nonNulls.toList(), run.steps)
      ? null
      : assignment;
}
