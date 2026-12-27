import 'dart:async';
import 'dart:developer' show log;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/auth/data/auth_service.dart';
import 'package:yamt/features/cookbook_new/application/recipe_version_service.dart';
import 'package:yamt/features/cookbook_new/domain/cookbook_overview.dart';
import 'package:yamt/features/inventory/application/inventory_items.dart';
import 'package:yamt/features/inventory/application/prepared_meal_template_writer.dart';
import 'package:yamt/features/inventory/application/prepared_meal_templates.dart';
import 'package:yamt/features/inventory/application/prepared_meals.dart';
import 'package:yamt/features/inventory/application/recipe_versions.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/inventory/domain/recipe_version.dart';
import 'package:yamt/features/recipes/application/cook_run_providers.dart';
import 'package:yamt/features/recipes/data/recipe_ai_picture_repository.dart';
import 'package:yamt/features/recipes/data/recipe_last_cook_repository.dart';
import 'package:yamt/features/recipes/domain/recipe_ai_picture.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

part 'cookbook_controller.g.dart';

/// Holds the Kochbuch overview and rebuilds it when cook runs, templates, or
/// meals change.
@riverpod
class CookbookController extends _$CookbookController {
  @override
  Future<CookbookOverview> build() async {
    // Start all loads before awaiting one, so they run side by side.
    final runsFuture = ref.watch(cookRunsProvider.future)..ignore();
    final templatesFuture = ref.watch(preparedMealTemplatesProvider.future)
      ..ignore();
    final mealsFuture = ref.watch(preparedMealsProvider.future)..ignore();
    final userId = ref.watch(authStateChangesProvider).asData?.value?.uid;
    final now = ref.watch(clockProvider)();
    final runs = await runsFuture;
    final templates = await templatesFuture;
    final meals = await mealsFuture;
    return CookbookOverview.fromMeals(
      runs: runs,
      userId: userId,
      now: now,
      savedTemplates: templates,
      meals: meals,
    );
  }

  /// Loads the cook runs, templates, and meals again after a failure.
  void retry() {
    ref
      ..invalidate(cookRunsProvider)
      ..invalidate(preparedMealTemplatesProvider)
      ..invalidate(preparedMealsProvider)
      ..invalidate(inventoryItemsProvider)
      ..invalidate(allRecipeVersionsProvider);
  }

  /// Removes the saved Vorlage or recipe [template] from the Kochbuch, with
  /// its versions. Its images stay, and meals cooked from it stay in the
  /// Vorrat. The versions are deleted in the background; when they cannot be
  /// read or deleted, only the recipe goes. Returns whether it worked.
  Future<bool> remove(PreparedMeal template) =>
      _write('remove', (writer) async {
        // Read ahead: the controller may be gone after an await.
        final service = _versionService();
        final removed = ref.read(removedRecipeVersionsProvider).byRecipe;
        await writer.delete(template.id);
        // What else belongs to a removed recipe goes here too. Not awaited:
        // reading the versions asks the server, which may take long.
        if (service != null) {
          removed[template.id] = service.deleteOfRecipe(template.id).catchError(
            (Object error, StackTrace stackTrace) {
              _logVersionsFailure(error, stackTrace);
              return const <RecipeVersion>[];
            },
          );
        }
      });

  /// Saves [template] back as [remove] found it: the same id and content,
  /// with its image references and its versions. A failure of the versions is
  /// only logged. Returns whether it worked.
  Future<bool> restore(PreparedMeal template) => _write('restore', (
    writer,
  ) async {
    final service = _versionService();
    final removed = ref.read(removedRecipeVersionsProvider).byRecipe;
    await writer.restore(template);
    if (removed.remove(template.id) case final deletion? when service != null) {
      // After the deletion, which would else take them again.
      final versions = await deletion;
      try {
        await service.restore(versions);
      } on Object catch (error, stackTrace) {
        _logVersionsFailure(error, stackTrace);
      }
    }
  });

  // `null` when it cannot be made, so the recipe is still removed or restored.
  RecipeVersionService? _versionService() {
    try {
      return ref.read(recipeVersionServiceProvider);
    } on Object catch (error, stackTrace) {
      _logVersionsFailure(error, stackTrace);
      return null;
    }
  }

  void _logVersionsFailure(Object error, StackTrace stackTrace) => log(
    'Failed to delete or restore the versions of the recipe.',
    name: 'CookbookController',
    error: error,
    stackTrace: stackTrace,
  );

  /// Marks the recipe [template] as a favourite for the whole household
  /// (stored as `pinned`), or takes the mark off. Returns whether it worked.
  Future<bool> setPinned(PreparedMeal template, {required bool pinned}) =>
      _write('pin', (writer) => writer.setPinned(template, pinned: pinned));

  /// Deletes the last cookings of the removed recipe [recipeId] in the
  /// background and returns what writes them back, for the same undo. A
  /// failure is only logged: it costs the values of the last cookings.
  Future<void> Function() removeLastCooks(String recipeId) {
    final repository = ref.read(recipeLastCookRepositoryProvider);
    void failed(Object error, StackTrace stackTrace) => log(
      'Failed to delete or restore the last cookings.',
      name: 'CookbookController',
      error: error,
      stackTrace: stackTrace,
    );
    final removed = repository.deleteOfRecipe(recipeId).catchError((
      Object error,
      StackTrace stackTrace,
    ) {
      failed(error, stackTrace);
      return const <RecipeLastCook>[];
    });
    return () async {
      try {
        await repository.restore(await removed);
      } on Object catch (error, stackTrace) {
        failed(error, stackTrace);
      }
    };
  }

  /// Deletes what is kept about the AI picture of the removed recipe
  /// [recipeId] in the background and returns what writes it back, for the
  /// same undo. The undo waits for no server: it only queues the write, and
  /// before the document was read there is nothing to write. A failure is
  /// only logged; nothing is deleted when the read fails.
  Future<void> Function() removeAiPicture(String recipeId) {
    final repository = ref.read(recipeAiPictureRepositoryProvider);
    void failed(Object error, StackTrace stackTrace) => log(
      'Failed to delete or restore the AI picture of a recipe.',
      name: 'CookbookController',
      error: error,
      stackTrace: stackTrace,
    );
    var undone = false;
    RecipeAiPicture? removed;
    unawaited(() async {
      try {
        final picture = await repository.load(recipeId);
        if (picture == null || undone) return;
        repository.delete(recipeId);
        removed = picture;
      } on Object catch (error, stackTrace) {
        failed(error, stackTrace);
      }
    }());
    return () async {
      undone = true;
      final picture = removed;
      if (picture == null) return;
      try {
        await repository.restore(recipeId, picture);
      } on Object catch (error, stackTrace) {
        failed(error, stackTrace);
      }
    };
  }

  Future<bool> _write(
    String action,
    Future<void> Function(PreparedMealTemplateWriter writer) write,
  ) async {
    // The undo may run after the Kochbuch closed.
    final link = ref.keepAlive();
    try {
      await write(ref.read(preparedMealTemplateWriterProvider));
      return true;
    } on Object catch (error, stackTrace) {
      log(
        'Failed to $action the template.',
        name: 'CookbookController',
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    } finally {
      link.close();
    }
  }
}
