import 'dart:async';

import 'package:collection/collection.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/cookbook_new/application/vorlage_as_recipe.dart';
import 'package:yamt/features/cookbook_new/data/recipe_assignment_repository.dart';
import 'package:yamt/features/inventory/data/'
    'prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/recipe_ai_assignment.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';

part 'recipe_assignment_service.g.dart';

/// Recipe assignment service.
@riverpod
RecipeAssignmentService recipeAssignmentService(Ref ref) =>
    RecipeAssignmentService(
      templates: ref.watch(preparedMealTemplateRepositoryProvider),
      assignments: ref.watch(recipeAssignmentRepositoryProvider),
      runs: ref.watch(recipeAssignmentRunsProvider),
    );

/// Recipe assignment runs.
@Riverpod(keepAlive: true)
RecipeAssignmentRuns recipeAssignmentRuns(Ref ref) => RecipeAssignmentRuns();

/// What this app run knows about recipe assignments, by recipe, ingredient
/// lines, and steps. It outlives the short-lived [RecipeAssignmentService],
/// so all its callers share it. Nothing of it is stored.
class RecipeAssignmentRuns {
  /// The assignments running now, which a caller for the same key joins.
  final running = <String, Future<bool>>{};

  /// The keys whose AI answer could not be used, which are not asked again
  /// in this app run. A changed line or step is a new key.
  final unusable = <String>{};
}

/// What the AI assigns of a saved recipe or Vorlage.
extension RecipeAssignmentSubject on PreparedMeal {
  /// The ingredient lines, which the AI assigns to the steps and whose foods
  /// get drawn icons: the recipe's own, or one per food of a Vorlage as its
  /// page shows them.
  List<String> get assignmentLines => recipeIngredients.isNotEmpty
      ? recipeIngredients
      : [
          for (final (:line, food: _) in vorlageFoods(
            this,
            const TemplateIngredientParser(),
          ))
            line,
        ];

  /// Whether the recipe has ingredient lines and steps without an
  /// [recipeAiAssignment] made from them. A recipe without steps is never
  /// sent to the AI.
  bool get needsRecipeAssignment {
    final lines = assignmentLines;
    return lines.isNotEmpty &&
        recipeInstructions.isNotEmpty &&
        recipeAiAssignment?.isFor(lines, recipeInstructions) != true;
  }

  /// What an assignment of the recipe is made for: its id, ingredient lines,
  /// and steps. A changed line or step is a new key.
  String get recipeAssignmentRunKey =>
      '$id|${recipeAssignmentKey(assignmentLines, recipeInstructions)}';
}

/// Gives a saved recipe or Vorlage the AI's assignment of the ingredient lines
/// that each step uses.
class RecipeAssignmentService {
  /// Creates the service.
  const new({
    required this._templates,
    required this._assignments,
    required this._runs,
  });

  final PreparedMealTemplateRepository _templates;
  final RecipeAssignmentRepository _assignments;
  final RecipeAssignmentRuns _runs;

  /// Assigns the saved recipe [recipeId] unless its assignment already fits
  /// its ingredient lines and steps
  /// ([RecipeAssignmentSubject.needsRecipeAssignment]) or this app run got
  /// an answer for them that could not be used. A caller while the same
  /// lines and steps are being assigned joins that ask, so they cost one AI
  /// call.
  ///
  /// The answer goes onto the recipe as it is saved then, in a transaction.
  /// It is dropped when the recipe is gone, when the lines or steps changed
  /// meanwhile, since that change assigns again, or when a fitting
  /// assignment came first.
  ///
  /// Returns whether the saved recipe holds an assignment that fits it, or
  /// has no ingredient lines or no steps to assign: one that was there, came
  /// first, or was saved now. It is `false` when the recipe is gone, its lines
  /// or steps changed meanwhile, or the AI's answer for them could not be
  /// used. Throws when reading, asking, or saving fails.
  Future<bool> assign(String recipeId) async {
    final recipe = (await _templates.readAll()).firstWhereOrNull(
      (t) => t.id == recipeId,
    );
    return recipe != null && await assignRecipe(recipe);
  }

  /// Assigns [recipe] as it is known to the caller, which spares [assign]'s
  /// read of every recipe; the answer is only saved when the saved recipe
  /// still has these lines and steps. Otherwise as [assign].
  Future<bool> assignRecipe(PreparedMeal recipe) async {
    if (!recipe.needsRecipeAssignment) {
      return true;
    }
    final key = recipe.recipeAssignmentRunKey;
    if (_runs.unusable.contains(key)) {
      return false;
    }
    return await (_runs.running[key] ??= _askAndSave(recipe, key).whenComplete(
      () {
        // Not returned: whenComplete would wait for it, and it is this
        // future.
        unawaited(_runs.running.remove(key));
      },
    ));
  }

  Future<bool> _askAndSave(PreparedMeal recipe, String key) async {
    final RecipeAiAssignment answer;
    try {
      answer = await _assignments.loadAssignment(
        name: recipe.name,
        lines: recipe.assignmentLines,
        steps: recipe.recipeInstructions,
      );
    } on FormatException {
      _runs.unusable.add(key);
      rethrow;
    }
    // Set on each try of the transaction, which may run the change again.
    var fits = false;
    await _templates.update(recipe.id, (latest) {
      fits = latest.recipeAssignmentRunKey == key;
      return !fits || !latest.needsRecipeAssignment
          ? null
          : latest.copyWith(recipeAiAssignment: answer);
    });
    return fits;
  }
}
