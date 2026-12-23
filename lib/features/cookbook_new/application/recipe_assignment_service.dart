import 'dart:async';
import 'dart:developer' show log;

import 'package:collection/collection.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/cookbook_new/application/vorlage_as_recipe.dart';
import 'package:yamt/features/cookbook_new/data/recipe_assignment_repository.dart';
import 'package:yamt/features/cookbook_new/data/recipe_version_repository.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_version.dart';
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
      versions: ref.watch(recipeVersionRepositoryProvider),
      assignments: ref.watch(recipeAssignmentRepositoryProvider),
      runs: ref.watch(recipeAssignmentRunsProvider),
    );

/// Recipe assignment runs.
@Riverpod(keepAlive: true)
RecipeAssignmentRuns recipeAssignmentRuns(Ref ref) => RecipeAssignmentRuns();

/// What this app run knows about recipe assignments, by version, recipe,
/// ingredient lines, and steps. It outlives the short-lived
/// [RecipeAssignmentService], so all its callers share it. Nothing of it is
/// stored.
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

/// Gives a saved recipe, one of its versions, or a Vorlage the AI's assignment
/// of the ingredient lines that each step uses.
class RecipeAssignmentService {
  /// Creates the service.
  const new({
    required this._templates,
    required this._versions,
    required this._assignments,
    required this._runs,
  });

  final PreparedMealTemplateRepository _templates;
  final RecipeVersionRepository _versions;
  final RecipeAssignmentRepository _assignments;
  final RecipeAssignmentRuns _runs;

  /// Assigns the saved recipe [recipeId], or its version [versionId], unless
  /// its assignment already fits its ingredient lines and steps
  /// ([RecipeAssignmentSubject.needsRecipeAssignment]) or this app run got
  /// an answer for them that could not be used. A caller while the same
  /// lines and steps are being assigned joins that ask, so they cost one AI
  /// call. Each version is assigned on its own.
  ///
  /// The answer goes onto the recipe as it is saved then, in a transaction;
  /// for a version only onto the version. It is dropped when the recipe or
  /// version is gone, when the lines or steps changed meanwhile, since that
  /// change assigns again, or when a fitting assignment came first.
  ///
  /// Returns whether the saved recipe or version holds an assignment that
  /// fits it, or has no ingredient lines or no steps to assign: one that was
  /// there, came first, or was saved now. It is `false` when it is gone, its
  /// lines or steps changed meanwhile, or the AI's answer for them could not
  /// be used. Throws when reading, asking, or saving fails.
  Future<bool> assign(String recipeId, {String? versionId}) async {
    var recipe = await _load(recipeId);
    if (recipe != null && versionId != null) {
      final version = await _versions.load(versionId);
      recipe = version?.recipeId == recipeId ? version!.applyTo(recipe) : null;
    }
    return recipe != null && await assignRecipe(recipe, versionId: versionId);
  }

  /// Assigns [version] as the caller just saved it, without reading it back
  /// and without waiting. A failure is logged and leaves the version without
  /// an assignment.
  void assignVersionInBackground(RecipeVersion version) => unawaited(
    _load(version.recipeId)
        .then((recipe) async {
          if (recipe == null) return;
          await assignRecipe(version.applyTo(recipe), versionId: version.id);
        })
        .catchError((Object error, StackTrace stackTrace) {
          log(
            'Assigning the recipe ${version.recipeId} failed.',
            name: 'RecipeAssignmentService',
            error: error,
            stackTrace: stackTrace,
          );
        }),
  );

  /// Assigns [recipe] as it is known to the caller, which spares [assign]'s
  /// read of every recipe; the answer is only saved when the saved recipe, or
  /// its version [versionId], still has these lines and steps. Otherwise as
  /// [assign].
  Future<bool> assignRecipe(PreparedMeal recipe, {String? versionId}) async {
    if (!recipe.needsRecipeAssignment) {
      return true;
    }
    final key = [?versionId, recipe.recipeAssignmentRunKey].join('|');
    if (_runs.unusable.contains(key)) {
      return false;
    }
    return await (_runs.running[key] ??= _askAndSave(recipe, versionId, key)
        .whenComplete(() {
          // Not returned: whenComplete would wait for it, and it is this
          // future.
          unawaited(_runs.running.remove(key));
        }));
  }

  Future<bool> _askAndSave(
    PreparedMeal recipe,
    String? versionId,
    String key,
  ) async {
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
    PreparedMeal? save(PreparedMeal latest) {
      fits = latest.recipeAssignmentRunKey == recipe.recipeAssignmentRunKey;
      return !fits || !latest.needsRecipeAssignment
          ? null
          : latest.copyWith(recipeAiAssignment: answer);
    }

    if (versionId == null) {
      await _templates.update(recipe.id, save);
    } else {
      await _versions.change(
        versionId,
        (latest) => latest.withAiAnswers(recipe, save),
      );
    }
    return fits;
  }

  Future<PreparedMeal?> _load(String recipeId) async =>
      (await _templates.readAll()).firstWhereOrNull((t) => t.id == recipeId);
}
