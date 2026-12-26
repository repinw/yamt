import 'package:collection/collection.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/provider/ref_while_alive.dart';
import 'package:yamt/core/utils/log_failure.dart';
import 'package:yamt/features/cookbook_new/application/recipe_version_service.dart';
import 'package:yamt/features/cookbook_new/application/recipe_versions.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_version.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_version_names.dart';
import 'package:yamt/features/inventory/application/recipe_last_cook_service.dart';
import 'package:yamt/features/kochmodus/application/cook_recipe_source.dart';
import 'package:yamt/features/kochmodus/domain/cooking_keep.dart';
import 'package:yamt/features/kochmodus/presentation/models/kochmodus_target.dart';
import 'package:yamt/features/recipes/application/recipe_last_cook_providers.dart';
import 'package:yamt/features/recipes/data/cook_run_repository.dart';
import 'package:yamt/features/recipes/domain/cook_run.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

part 'kochmodus_keep_controller.g.dart';

const _logName = 'KochmodusKeepController';

/// The card "Als Fassung merken?": what the finished cooking `run` can be kept
/// as and, once it is, the name it was saved under.
typedef KochmodusKeep = ({CookRun run, CookingKeep offer, String? savedAs});

/// The end screen's card "Als Fassung merken?" of the cooking of [target];
/// `null` without one.
@riverpod
class KochmodusKeepController extends _$KochmodusKeepController {
  @override
  KochmodusKeep? build(KochmodusTarget target) => null;

  /// Reads what the cooking [shown] can be kept as, from the run as stored:
  /// the page may not show the last weighing yet. Call it before the run is
  /// finished, which records this cooking over the one "Wie letztes Mal"
  /// started from. A failure only logs: the cooking finishes without a card.
  Future<void> prepare(CookRun shown) async {
    state = null;
    final recipeId = shown.recipeId;
    if (shown.kind != CookRunKind.recipe || recipeId == null) return;
    final link = ref.keepAlive();
    try {
      final runs = ref.read(cookRunRepositoryProvider);
      await runs.pending;
      final run = await runs.load(shown.id) ?? shown;
      final recipe = await ref.whileAlive(
        cookRecipeTemplateProvider(recipeId).future,
        (recipe) => recipe,
      );
      if (recipe == null || !ref.mounted) return;
      RecipeLastCook? last;
      if (run.versionId == lastCookVersionId) {
        last = (await ref.whileAlive(
          newestRecipeLastCooksProvider.future,
          (newest) => newest,
        ))[recipeId];
        if (last == null || !ref.mounted) return;
      }
      // Only a cooking of a named Fassung needs the Fassungen.
      final versionId = run.versionId;
      final version = versionId == null || versionId == lastCookVersionId
          ? null
          : (await _versionsOf(recipeId))
                .firstWhereOrNull((version) => version.id == versionId);
      final offer = cookingKeep(
        run: run,
        recipe: recipe,
        version: version,
        last: last,
      );
      if (offer != null && ref.mounted) {
        state = (run: run, offer: offer, savedAs: null);
      }
    } on Object catch (error, stackTrace) {
      logFailure('Failed to offer a Fassung.', _logName, error, stackTrace);
    } finally {
      link.close();
    }
  }

  Future<List<RecipeVersion>> _versionsOf(String recipeId) => ref.whileAlive(
    recipeVersionsProvider(recipeId).future,
    (versions) => versions,
  );

  /// "Nur dieses Mal": the card goes, nothing is saved.
  void skip() => state = null;

  /// The names of the recipe's own Fassungen as they are now; none when they
  /// cannot be read. [save] reads them itself.
  Future<List<String>> names() async {
    final recipeId = state?.offer.recipe.id;
    if (recipeId == null) return const [];
    try {
      return [for (final version in await _versionsOf(recipeId)) version.name];
    } on Object catch (error, stackTrace) {
      logFailure('Failed to read the Fassungen.', _logName, error, stackTrace);
      return const [];
    }
  }

  /// Saves the offered Fassung as [name], with this cooking's record as its
  /// own.
  Future<RecipeVersionSaveResult> save(String name) async {
    final keep = state;
    if (keep == null) return RecipeVersionSaveResult.failed;
    final recipe = keep.offer.recipe;
    final link = ref.keepAlive();
    try {
      // Another member may have deleted the recipe or taken the name.
      final stored = await ref.whileAlive(
        cookRecipeTemplateProvider(recipe.id).future,
        (stored) => stored,
      );
      if (stored == null || !ref.mounted) return RecipeVersionSaveResult.failed;
      // A failed read saves nothing: the name could be taken.
      final taken = [
        for (final version in await _versionsOf(recipe.id)) version.name,
      ];
      if (recipeVersionNameTaken(name, taken, reserved: const [])) {
        return RecipeVersionSaveResult.nameTaken;
      }
      if (!ref.mounted) return RecipeVersionSaveResult.failed;
      final lastCooks = ref.read(recipeLastCookServiceProvider);
      final version = await ref.whileAlive(
        recipeVersionServiceProvider,
        (service) => service.saveNew(
          recipe: recipe,
          content: keep.offer.content,
          name: name,
        ),
      );
      await lastCooks.keepAs(
        recipeId: recipe.id,
        cookedVersionId: keep.run.versionId,
        cookingId: keep.run.cookingId,
        versionId: version.id,
      );
      if (ref.mounted) {
        state = (run: keep.run, offer: keep.offer, savedAs: version.name);
      }
      return RecipeVersionSaveResult.saved;
    } on Object catch (error, stackTrace) {
      logFailure('Failed to save a Fassung.', _logName, error, stackTrace);
      return RecipeVersionSaveResult.failed;
    } finally {
      link.close();
    }
  }
}
