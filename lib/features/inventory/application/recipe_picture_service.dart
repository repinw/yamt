import 'dart:typed_data';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/inventory/data/'
    'prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/data/recipe_photo_repository.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/recipes/data/recipe_last_cook_repository.dart';

part 'recipe_picture_service.g.dart';

/// The service that puts pictures onto recipes.
@riverpod
RecipePictureService recipePictureService(Ref ref) => RecipePictureService(
  templates: ref.watch(preparedMealTemplateRepositoryProvider),
  lastCooks: ref.watch(recipeLastCookRepositoryProvider),
  meals: ref.watch(preparedMealRepositoryProvider),
  photos: ref.watch(recipePhotoRepositoryProvider),
);

/// Puts a picture onto a recipe and onto the meals of its last cookings.
class RecipePictureService {
  /// Creates the service.
  const new({
    required this._templates,
    required this._lastCooks,
    required this._meals,
    required this._photos,
  });

  final PreparedMealTemplateRepository _templates;
  final RecipeLastCookRepository _lastCooks;
  final PreparedMealRepository _meals;
  final RecipePhotoRepository _photos;

  /// Uploads [bytes] as the cook's photo of the recipe [recipeId] and makes
  /// it the picture of the recipe and of the meals of its last cookings. With
  /// [replacesAssetId] this phone already shows the photo under that id, and
  /// the recipe only gets the link while it still does; once it shows another
  /// photo, nothing changes. The meal [sourceMealId] that the photo comes
  /// from keeps its own. Throws when the upload or a write fails, as it does
  /// offline, and a [StateError] when the recipe is not found on the server.
  Future<void> saveOwnPhoto(
    String recipeId,
    Uint8List bytes, {
    String? replacesAssetId,
    String? sourceMealId,
  }) async {
    final url = await _photos.upload(recipeId: recipeId, bytes: bytes);
    var showsAnother = false;
    final written = await _templates.update(recipeId, (latest) {
      showsAnother =
          replacesAssetId != null && latest.imageAssetId != replacesAssetId;
      return showsAnother
          ? null
          : latest.copyWith(
              imageUrl: url,
              imageAssetId: replacesAssetId == null
                  ? null
                  : latest.imageAssetId,
            );
    });
    if (showsAnother) return;
    // Else the photo would count as saved and be lost.
    if (!written) throw StateError('The recipe was not found.');
    await _showOnLastMeals(
      recipeId,
      (meal) => meal.id == sourceMealId
          ? null
          : meal.copyWith(imageUrl: url, imageAssetId: null),
    );
  }

  /// Makes the photo [bytes] that the cook gave the meal [mealId] the picture
  /// of its recipe, as [saveOwnPhoto] does. Does nothing for a meal that no
  /// last cooking made: an older cooking changes no recipe.
  Future<void> saveOwnPhotoOfMeal(String mealId, Uint8List bytes) async {
    // Every record of the cooking is of the same recipe.
    final last = (await _lastCooks.loadOfMeal(mealId)).firstOrNull;
    if (last == null) return;
    await saveOwnPhoto(last.recipeId, bytes, sourceMealId: mealId);
  }

  /// Gives the recipe [recipeId] the AI picture at [url] when it has no
  /// picture, checked on the server, so that a photo of the cook is never
  /// replaced. Its last cooked meals without a picture get it too. Throws
  /// when a read or a write fails, as it does offline.
  Future<void> setAiPicture(String recipeId, String url) async {
    var recipeShowsIt = false;
    await _templates.update(recipeId, (latest) {
      final current = latest.imageUrl;
      recipeShowsIt =
          latest.imageAssetId == null && (current == null || current == url);
      return recipeShowsIt && current == null
          ? latest.copyWith(imageUrl: url)
          : null;
    });
    if (!recipeShowsIt) return;
    await _showOnLastMeals(
      recipeId,
      (meal) => meal.imageUrl != null || meal.imageAssetId != null
          ? null
          : meal.copyWith(imageUrl: url),
    );
  }

  /// Saves what [show] makes of each meal of the last cookings of the recipe
  /// [recipeId]; `null` leaves a meal as it is.
  Future<void> _showOnLastMeals(
    String recipeId,
    PreparedMeal? Function(PreparedMeal meal) show,
  ) async {
    final mealIds = {
      for (final last in await _lastCooks.loadOfRecipe(recipeId))
        for (final meal in last.meals) meal.mealId,
    };
    if (mealIds.isEmpty) return;
    for (final meal in await _meals.readAllForChange()) {
      if (!mealIds.contains(meal.id)) continue;
      final next = show(meal);
      if (next != null && !await _meals.save(next)) {
        throw StateError('The picture of the meal was not saved.');
      }
    }
  }
}
