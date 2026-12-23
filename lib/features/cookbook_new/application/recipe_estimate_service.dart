import 'dart:async';
import 'dart:developer' show log;

import 'package:collection/collection.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/cookbook_new/data/recipe_estimate_repository.dart';
import 'package:yamt/features/cookbook_new/data/recipe_version_repository.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_ingredient_lines.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_version.dart';
import 'package:yamt/features/inventory/data/'
    'prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';

part 'recipe_estimate_service.g.dart';

/// Recipe estimate service.
@riverpod
RecipeEstimateService recipeEstimateService(Ref ref) => RecipeEstimateService(
  templates: ref.watch(preparedMealTemplateRepositoryProvider),
  versions: ref.watch(recipeVersionRepositoryProvider),
  estimates: ref.watch(recipeEstimateRepositoryProvider),
  clock: ref.watch(clockProvider),
  runs: ref.watch(recipeEstimateRunsProvider),
);

/// Recipe estimate runs.
@Riverpod(keepAlive: true)
RecipeEstimateRuns recipeEstimateRuns(Ref ref) => RecipeEstimateRuns();

/// What this app run knows about recipe estimates, by version, recipe,
/// portions, and lines. It outlives the short-lived [RecipeEstimateService], so
/// all its callers share it. Nothing of it is stored.
class RecipeEstimateRuns {
  /// The estimates running now, which a caller for the same key joins.
  final running = <String, Future<bool>>{};

  /// The keys whose AI answer could not be used, which are not asked again
  /// in this app run. A changed line or portion count is a new key.
  final unusable = <String>{};
}

/// Gives a saved recipe, or one of its versions, the AI's rough nutrition per
/// portion and a weight per ingredient line, so the cook can plan before any
/// Vorrat food is assigned.
class RecipeEstimateService {
  /// Creates the service.
  const new({
    required this._templates,
    required this._versions,
    required this._estimates,
    required this._clock,
    required this._runs,
  });

  final PreparedMealTemplateRepository _templates;
  final RecipeVersionRepository _versions;
  final RecipeEstimateRepository _estimates;
  final DateTime Function() _clock;
  final RecipeEstimateRuns _runs;

  /// Estimates the saved recipe [recipeId], or its version [versionId], unless
  /// its estimate already fits its ingredient lines and portions
  /// ([RecipeIngredientLines.needsRecipeEstimate]) or this app run got an
  /// answer for them that could not be used. A caller while the same lines
  /// and portions are being estimated joins that estimate, so they cost one
  /// AI call. Each version is estimated on its own.
  ///
  /// The answer goes onto the recipe as it is saved then, in a transaction,
  /// keeping the weights the cook typed; for a version only onto the version.
  /// It is dropped when the recipe or version is gone, when the lines or
  /// portions changed meanwhile, since that change estimates again, or when a
  /// fitting estimate came first.
  ///
  /// Returns whether the saved recipe or version holds an estimate that fits
  /// it: one that was there, came first, or was saved now. It is `false` when
  /// it is gone, its lines or portions changed meanwhile, or the AI's answer
  /// for them could not be used.
  /// Throws when reading, estimating, or saving fails.
  Future<bool> estimate(String recipeId, {String? versionId}) async {
    var recipe = await _load(recipeId);
    if (recipe != null && versionId != null) {
      final version = await _versions.load(versionId);
      recipe = version?.recipeId == recipeId ? version!.applyTo(recipe) : null;
    }
    return recipe != null && await _estimate(recipe, versionId);
  }

  Future<bool> _estimate(PreparedMeal recipe, String? versionId) async {
    if (!recipe.needsRecipeEstimate) {
      return true;
    }
    final key = [?versionId, recipe.recipeEstimateKey].join('|');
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
    final RecipeEstimateAnswer answer;
    try {
      answer = await _estimates.loadEstimate(
        name: recipe.name,
        portions: recipe.totalPortions,
        lines: recipe.recipeIngredients,
        now: _clock(),
      );
    } on FormatException {
      _runs.unusable.add(key);
      rethrow;
    }
    // Set on each try of the transaction, which may run the change again.
    var fits = false;
    PreparedMeal? save(PreparedMeal latest) {
      fits = latest.recipeEstimateKey == recipe.recipeEstimateKey;
      return !fits || latest.fittingRecipeEstimate != null
          ? null
          : latest.withRecipeEstimate(answer.estimate, answer.weights);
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

  /// Starts [estimate] without waiting for it. A failure is logged and
  /// leaves the recipe without an estimate; the cook is not told.
  void estimateInBackground(String recipeId, {String? versionId}) =>
      _inBackground(recipeId, estimate(recipeId, versionId: versionId));

  /// As [estimateInBackground] for [version] as the caller just saved it,
  /// without reading it back.
  void estimateVersionInBackground(RecipeVersion version) => _inBackground(
    version.recipeId,
    _load(version.recipeId).then(
      (recipe) async =>
          recipe != null &&
          await _estimate(version.applyTo(recipe), version.id),
    ),
  );

  void _inBackground(String recipeId, Future<bool> estimating) => unawaited(
    estimating.then<void>(
      (_) {},
      onError: (Object error, StackTrace stackTrace) => log(
        'Estimating the recipe $recipeId failed.',
        name: 'RecipeEstimateService',
        error: error,
        stackTrace: stackTrace,
      ),
    ),
  );

  Future<PreparedMeal?> _load(String recipeId) async =>
      (await _templates.readAll()).firstWhereOrNull((t) => t.id == recipeId);
}
