import 'package:collection/collection.dart';
import 'package:meta/meta.dart';
import 'package:riverpod/riverpod.dart' show ProviderListenableSelect;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/cookbook_new/application/last_time_answers.dart';
import 'package:yamt/features/cookbook_new/domain/cooked_recipe.dart';
import 'package:yamt/features/cookbook_new/domain/last_time.dart';
import 'package:yamt/features/cookbook_new/domain/opening_version.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_ingredient_lines.dart';
import 'package:yamt/features/cookbook_new/domain/running_last_time.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_controller.dart';
import 'package:yamt/features/inventory/application/prepared_meal_templates.dart';
import 'package:yamt/features/inventory/application/recipe_versions.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/recipe_difference.dart';
import 'package:yamt/features/inventory/domain/recipe_version.dart';
import 'package:yamt/features/recipes/application/cook_run_providers.dart';
import 'package:yamt/features/recipes/application/recipe_last_cook_providers.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/newest_last_cook.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

part 'shown_recipe.g.dart';

/// What the recipe page shows of a recipe.
@immutable
class ShownRecipe {
  /// Creates what shows of [saved].
  const new({
    required this.saved,
    required this.recipe,
    this.version,
    this.versionId,
    this.run,
    this.lastCook,
    this.lastTime,
  });

  /// The stored recipe, the Original, which removing, a Vorlage, and the
  /// editor need.
  final PreparedMeal saved;

  /// The recipe with the lines, steps, and portions to show: of [run]
  /// ([cookedRecipe]), else of [version], else [saved]. Never save it: it
  /// would overwrite the Original.
  final PreparedMeal recipe;

  /// The shown Fassung; `null` for the Original, and for a cooking whose
  /// Fassung is gone.
  final RecipeVersion? version;

  /// The id of the shown Fassung, `null` for the Original,
  /// [lastCookVersionId] for "Wie letztes Mal". While a cooking runs, what it
  /// started with, also after that Fassung is gone.
  final String? versionId;

  /// The running cooking of the recipe, if any.
  final CookRun? run;

  /// The cooking whose values the page shows: the shown Fassung's own last
  /// one, the recipe's last one for "Wie letztes Mal". `null` before the
  /// first and while a cooking runs.
  final RecipeLastCook? lastCook;

  /// "Wie letztes Mal", while it shows.
  final LastTimeRecipe? lastTime;

  /// What the shown Fassung changes against the Original; `null` for the
  /// Original.
  RecipeDifference? get difference =>
      lastTime?.difference ??
      (version == null ? null : recipeVersionDifference(saved, version!));

  /// What an estimate of [recipe] is made for.
  String get estimateKey => recipe.estimateKeyOf(versionId);

  /// Whether the AI can give [recipe] the estimate it lacks: the stored
  /// recipe or Fassung still has these lines and portions. A cooking can hold
  /// lines that neither has any more. It is never asked for "Wie letztes
  /// Mal", nor for a Fassung that shows the values of its own cooking.
  bool get needsEstimate {
    if (versionId == lastCookVersionId ||
        (versionId != null && lastCook != null) ||
        !recipe.needsRecipeEstimate) {
      return false;
    }
    return _isStored;
  }

  /// Whether the AI can give the estimate of [recipe] the values per
  /// ingredient line it lacks, so that a cooking counts each line on its own.
  /// Its old values show until then. A Fassung with the values of its own
  /// cooking gets them for its next cooking; "Wie letztes Mal" never does.
  bool get needsLineNutrition =>
      versionId != lastCookVersionId && recipe.lacksLineNutrition && _isStored;

  // Whether the stored recipe or Fassung has these lines and portions.
  bool get _isStored {
    final stored = versionId == null ? saved : version?.applyTo(saved);
    return stored?.recipeEstimateKey == recipe.recipeEstimateKey;
  }
}

/// What the recipe page shows of the recipe [recipeId], or `null` when the
/// recipe is gone. A running cooking shows what it started with; else the
/// chosen Fassung shows, without a choice the Fassung of the last cooking.
/// The Original shows without either, and once the Fassung is gone.
@riverpod
AsyncValue<ShownRecipe?> shownRecipe(Ref ref, String recipeId) {
  final templates = ref.watch(preparedMealTemplatesProvider);
  if (templates case AsyncError(:final error, :final stackTrace)) {
    return AsyncError(error, stackTrace);
  }
  final stored = templates.value;
  if (stored == null) return const AsyncLoading();
  final saved = stored.firstWhereOrNull((meal) => meal.id == recipeId);
  if (saved == null) return const AsyncData(null);
  // A Vorlage has neither a cooking nor Fassungen.
  if (saved.recipeIngredients.isEmpty) {
    return AsyncData(ShownRecipe(saved: saved, recipe: saved));
  }
  final runs = ref.watch(recipeCookRunProvider(recipeId));
  // Cookings that cannot be read show as none.
  if (!runs.hasValue && !runs.hasError) return const AsyncLoading();
  final run = runs.value;
  final records = ref.watch(recipeLastCooksProvider);
  if (!records.hasValue && !records.hasError) return const AsyncLoading();
  final lastCooks = [
    for (final last in records.value ?? const <RecipeLastCook>[])
      if (last.recipeId == recipeId) last,
  ];
  final newest = newestLastCookPerRecipe(lastCooks)[recipeId];
  final versions = ref.watch(recipeVersionsProvider(recipeId));
  final draft = ref.watch(
    recipeControllerProvider(
      recipeId,
    ).select((draft) => (id: draft.versionId, isChosen: draft.isVersionChosen)),
  );
  var versionId = run != null ? run.versionId : draft.id;
  final opensWithLast = run == null && !draft.isChosen && newest != null;
  // The Fassungen say what was cooked, so wait for them.
  if (opensWithLast || versionId != null) {
    if (versions case AsyncError(:final error, :final stackTrace)) {
      return AsyncError(error, stackTrace);
    }
    if (versions.value == null) return const AsyncLoading();
  }
  if (opensWithLast) {
    versionId = openingVersionId(lastCooks, versions.value!);
  }
  LastTimeRecipe? lastTime;
  if (versionId == lastCookVersionId && newest != null) {
    // A running cooking is what its lines say.
    lastTime = run != null
        ? runningLastTime(saved, run, newest)
        : lastTimeRecipe(
            saved,
            newest,
            portions: ref.watch(
              recipeControllerProvider(recipeId)
                  .select((draft) => draft.portions),
            ),
            answers: ref.watch(lastTimeAnswersStateProvider(newest.cookingId)),
          );
  }
  final version =
      lastTime?.version ??
      versions.value?.firstWhereOrNull((version) => version.id == versionId);
  final shownId = run == null ? version?.id : versionId;
  return AsyncData(
    ShownRecipe(
      saved: saved,
      recipe: run == null
          ? version?.applyTo(saved) ?? saved
          : cookedRecipe(saved, run, version),
      version: version,
      versionId: shownId,
      run: run,
      lastCook: run != null
          ? null
          : shownId == lastCookVersionId
          ? newest
          : lastCooks.firstWhereOrNull((last) => last.versionId == shownId),
      lastTime: lastTime,
    ),
  );
}
