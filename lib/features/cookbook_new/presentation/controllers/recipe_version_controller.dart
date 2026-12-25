import 'dart:async';
import 'dart:developer' show log;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/cookbook_new/application/recipe_version_service.dart';
import 'package:yamt/features/cookbook_new/domain/last_time.dart';
import 'package:yamt/features/cookbook_new/domain/last_time_kept.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_version.dart';
import 'package:yamt/features/inventory/application/recipe_last_cook_service.dart';
import 'package:yamt/features/recipes/domain/recipe_last_cook.dart';

part 'recipe_version_controller.g.dart';

/// Keeps "Wie letztes Mal" of the recipe [recipeId] as a Fassung, deletes its
/// Fassungen, and brings them back.
@riverpod
class RecipeVersionController extends _$RecipeVersionController {
  @override
  FutureOr<void> build(String recipeId) {}

  /// Deletes [version]. Returns whether it worked.
  Future<bool> delete(RecipeVersion version) =>
      _write('delete', (service) => service.delete(version));

  /// Writes the deleted [version] back as it was. Returns whether it worked.
  Future<bool> restore(RecipeVersion version) =>
      _write('restore', (service) => service.restore([version]));

  /// Saves [lastTime] as the Fassung [name] and returns it; `null` when that
  /// failed. As cooked, it gets the record of its cooking [last], so it shows
  /// that cooking's values; else it is estimated like any new Fassung.
  Future<RecipeVersion?> keepLastTime({
    required LastTimeRecipe lastTime,
    required RecipeLastCook last,
    required String name,
  }) async {
    RecipeVersion? saved;
    final lastCooks = ref.read(recipeLastCookServiceProvider);
    final kept = await _write('keep', (service) async {
      final version = await service.saveNew(
        recipe: lastTime.original,
        content: lastTime.keptContent,
        name: name,
      );
      if (lastTime.asCooked) {
        await lastCooks.keepAs(
          recipeId: last.recipeId,
          cookedVersionId: last.versionId,
          cookingId: last.cookingId,
          versionId: version.id,
        );
      }
      saved = version;
    });
    return kept ? saved : null;
  }

  Future<bool> _write(
    String action,
    Future<void> Function(RecipeVersionService service) write,
  ) async {
    // The undo may run after the recipe page closed.
    final link = ref.keepAlive();
    try {
      state = const AsyncLoading();
      final result = await AsyncValue.guard(
        () => write(ref.read(recipeVersionServiceProvider)),
      );
      if (result case AsyncError(:final error, :final stackTrace)) {
        log(
          'Failed to $action a Fassung of the recipe $recipeId.',
          name: 'RecipeVersionController',
          error: error,
          stackTrace: stackTrace,
        );
      }
      if (ref.mounted) state = result;
      return !result.hasError;
    } finally {
      link.close();
    }
  }
}
