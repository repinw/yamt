import 'dart:developer' show log;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/inventory/application/'
    'prepared_meal_cooking_service.dart';
import 'package:yamt/features/inventory/application/'
    'prepared_meal_template_writer.dart';
import 'package:yamt/features/inventory/application/recipe_last_cook_service.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';

part 'cooked_meal_controller.g.dart';

/// Saves the "Gekocht" step of the meal [mealId].
@riverpod
class CookedMealController extends _$CookedMealController {
  @override
  FutureOr<void> build(String mealId) {}

  /// Marks the meal as cooked under [name] with [totalPortions], counted in
  /// pieces when [servedInPieces], and with the pot's
  /// [potTareWeight] and the food's [netWeight] when it was weighed. Returns
  /// the cooked meal, or `null` when it failed.
  Future<PreparedMeal?> save({
    required int totalPortions,
    required bool servedInPieces,
    required int? potTareWeight,
    required int? netWeight,
    String? name,
  }) async {
    final link = ref.keepAlive();
    state = const AsyncLoading();
    try {
      final result = await AsyncValue.guard(
        () => ref
            .read(preparedMealCookingServiceProvider)
            .finishCooking(
              mealId: mealId,
              totalPortions: totalPortions,
              servedInPieces: servedInPieces,
              potTareWeight: netWeight == null ? null : potTareWeight,
              finalNetWeight: netWeight,
              name: name,
            ),
      );
      if (result case AsyncError(:final error, :final stackTrace)) {
        log(
          'Failed to mark the meal as cooked.',
          name: 'CookedMealController',
          error: error,
          stackTrace: stackTrace,
        );
      }
      if (ref.mounted) {
        state = result;
      }
      return result.value;
    } finally {
      link.close();
    }
  }

  /// Saves the cooked [meal] as a cookbook template; a recipe has its last
  /// cooking at once. [recipeId] is its id when the caller needs it. Returns
  /// whether the template was saved.
  Future<bool> addToCookbook(PreparedMeal meal, {String? recipeId}) async {
    final link = ref.keepAlive();
    // Keeps the page's save button off until the template is written.
    state = const AsyncLoading();
    try {
      final lastCooks = ref.read(recipeLastCookServiceProvider);
      final recipe = await ref
          .read(preparedMealTemplateWriterProvider)
          .addFromMeal(meal, id: recipeId);
      // Without ingredient lines it is a Vorlage, which has no last cooking.
      if (recipe.recipeIngredients.isNotEmpty) {
        await lastCooks.recordSavedMeal(recipe: recipe, meal: meal);
      }
      return true;
    } on Object catch (error, stackTrace) {
      log(
        'Failed to add the meal to the cookbook.',
        name: 'CookedMealController',
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    } finally {
      if (ref.mounted) {
        state = const AsyncData(null);
      }
      link.close();
    }
  }

  /// Discards the meal in the pot before its "Gekocht" step and gives its
  /// foods back to the Vorrat. Returns whether it worked.
  Future<bool> discard() async {
    final link = ref.keepAlive();
    state = const AsyncLoading();
    try {
      final result = await AsyncValue.guard(
        () => ref.read(preparedMealCookingServiceProvider).discard(mealId),
      );
      if (result case AsyncError(:final error, :final stackTrace)) {
        log(
          'Failed to discard the meal.',
          name: 'CookedMealController',
          error: error,
          stackTrace: stackTrace,
        );
      }
      if (ref.mounted) {
        state = result;
      }
      return !result.hasError;
    } finally {
      link.close();
    }
  }
}
