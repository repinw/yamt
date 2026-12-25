import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/cookbook_new/application/recipe_assignment_service.dart';
import 'package:yamt/features/cookbook_new/application/recipe_estimate_service.dart';
import 'package:yamt/features/cookbook_new/data/recipe_version_repository.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_version.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_version_edit.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';

part 'recipe_version_service.g.dart';

/// Recipe version service.
@riverpod
RecipeVersionService recipeVersionService(Ref ref) => RecipeVersionService(
  versions: ref.watch(recipeVersionRepositoryProvider),
  estimates: ref.watch(recipeEstimateServiceProvider),
  assignments: ref.watch(recipeAssignmentServiceProvider),
  clock: ref.watch(clockProvider),
);

/// The versions of the recipes removed in this app run.
@Riverpod(keepAlive: true)
RemovedRecipeVersions removedRecipeVersions(Ref ref) => RemovedRecipeVersions();

/// Keeps the versions of a removed recipe, so the undo can bring them back
/// also after the page that removed it is gone. Nothing of it is stored.
class RemovedRecipeVersions {
  /// The deletions by the id of their recipe, each with the versions it took;
  /// one may still run when the undo comes.
  final byRecipe = <String, Future<List<RecipeVersion>>>{};
}

/// Saves and deletes the cook's own versions of a recipe. None of it writes
/// the recipe itself, the Original.
class RecipeVersionService {
  /// Creates the service.
  const new({
    required this._versions,
    required this._estimates,
    required this._assignments,
    required this._clock,
  });

  final RecipeVersionRepository _versions;
  final RecipeEstimateService _estimates;
  final RecipeAssignmentService _assignments;
  final DateTime Function() _clock;

  /// The versions of the recipe [recipeId], the oldest first.
  Future<List<RecipeVersion>> ofRecipe(String recipeId) async =>
      recipeVersionsOf(await _versions.readAll(), recipeId);

  /// Saves [content] as a new version [name] of [recipe] and returns it. The
  /// AI is asked for what [content] needs, without waiting for it.
  Future<RecipeVersion> saveNew({
    required PreparedMeal recipe,
    required RecipeVersionContent content,
    required String name,
  }) async {
    final now = _clock();
    final version = _version(
      content,
      id: const Uuid().v4(),
      recipeId: recipe.id,
      name: name,
      createdAt: now,
      updatedAt: now,
    );
    await _versions.save(version);
    _askAi(version, content);
    return version;
  }

  /// Saves [content] and [name] onto [version] and returns it, as [saveNew].
  /// Throws a [StateError] when the version is gone, then writes nothing.
  Future<RecipeVersion> saveOnto(
    RecipeVersion version, {
    required RecipeVersionContent content,
    required String name,
  }) async {
    final changed = await _change(
      version.id,
      (stored) => _version(
        content,
        id: stored.id,
        recipeId: stored.recipeId,
        name: name,
        createdAt: stored.createdAt,
        updatedAt: _clock(),
      ),
    );
    _askAi(changed, content);
    return changed;
  }

  /// Writes only the [name] onto [version] as it is stored now, so what came
  /// meanwhile stays, and returns it. Throws as [saveOnto].
  Future<RecipeVersion> rename(RecipeVersion version, String name) =>
      _change(version.id, (stored) => stored.renamed(name, _clock()));

  Future<RecipeVersion> _change(
    String id,
    RecipeVersion Function(RecipeVersion stored) change,
  ) async {
    RecipeVersion? changed;
    await _versions.change(id, (stored) => changed = change(stored));
    return changed ?? (throw StateError('The recipe version $id is gone.'));
  }

  /// Deletes [version]; what else belongs to one version goes here too.
  Future<void> delete(RecipeVersion version) => _versions.delete([version.id]);

  /// Deletes every version of the recipe [recipeId] and returns them for
  /// [restore]; what else belongs to the versions of a recipe goes here too.
  /// It asks the server for them, as the local cache may hold only some.
  Future<List<RecipeVersion>> deleteOfRecipe(String recipeId) async {
    final versions = recipeVersionsOf(
      await _versions.readAllFromServer(),
      recipeId,
    );
    if (versions.isNotEmpty) {
      await _versions.delete([for (final version in versions) version.id]);
    }
    return versions;
  }

  /// Writes the deleted [versions] back as they were.
  Future<void> restore(List<RecipeVersion> versions) async {
    for (final version in versions) {
      await _versions.save(version);
    }
  }

  void _askAi(RecipeVersion version, RecipeVersionContent content) {
    if (content.needsEstimate) {
      _estimates.estimateVersionInBackground(version);
    }
    if (content.needsAssignment) {
      _assignments.assignVersionInBackground(version);
    }
  }

  RecipeVersion _version(
    RecipeVersionContent content, {
    required String id,
    required String recipeId,
    required String name,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) => RecipeVersion(
    id: id,
    recipeId: recipeId,
    name: name,
    createdAt: createdAt,
    updatedAt: updatedAt,
    portions: content.portions,
    ingredients: content.ingredients,
    originals: content.originals,
    steps: content.steps,
    ignoredIngredients: content.ignoredIngredients,
    lineWeights: content.lineWeights,
    amountConversions: content.amountConversions,
    estimate: content.estimate,
    assignment: content.assignment,
  );
}
