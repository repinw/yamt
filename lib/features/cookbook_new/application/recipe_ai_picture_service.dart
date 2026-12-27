import 'dart:developer' show log;

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/ai_chef/data/ai_chef_image_generator.dart';
import 'package:yamt/features/ai_chef/data/ai_chef_repository.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_picture_prompt.dart';
import 'package:yamt/features/inventory/application/recipe_picture_service.dart';
import 'package:yamt/features/inventory/data/prepared_meal_image_picker.dart';
import 'package:yamt/features/inventory/data/'
    'prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/recipes/data/recipe_ai_picture_repository.dart';
import 'package:yamt/features/recipes/domain/recipe_ai_picture.dart';

part 'recipe_ai_picture_service.g.dart';

/// The service that gets one recipe its AI picture. It holds what it writes
/// to, so a picture under way ends in the household it started in.
@riverpod
RecipeAiPictureService recipeAiPictureService(Ref ref) =>
    RecipeAiPictureService(
      templates: ref.watch(preparedMealTemplateRepositoryProvider),
      ledger: ref.watch(recipeAiPictureRepositoryProvider),
      covers: ref.watch(aiChefRepositoryProvider),
      images: ref.watch(aiChefImageGeneratorProvider),
      pictures: ref.watch(recipePictureServiceProvider),
      clock: ref.watch(clockProvider),
    );

/// What a look at a recipe came to.
enum RecipeAiPictureResult {
  /// Nothing to pay for: the recipe has a picture, got one that was made
  /// before, or none may be made now.
  done,

  /// A picture was paid for and saved.
  made,

  /// A picture was paid for or asked of the AI, and there is none.
  failed,

  /// The server does not have the recipe yet.
  notThereYet,
}

/// Gets a recipe without a picture one made by the AI. Every picture costs
/// money, so it asks in this order what there is already, and pays only after
/// the server counted the try.
class RecipeAiPictureService {
  /// Creates the service.
  const new({
    required this._templates,
    required this._ledger,
    required this._covers,
    required this._images,
    required this._pictures,
    required this._clock,
  });

  final PreparedMealTemplateRepository _templates;
  final RecipeAiPictureRepository _ledger;
  final FirebaseAiChefRepository _covers;
  final AiChefImageGenerator _images;
  final RecipePictureService _pictures;
  final DateTime Function() _clock;

  /// Looks at the recipe [recipeId] as the server has it and gives it its AI
  /// picture. Throws when a read or a write fails, as it does offline, except
  /// around the paid call, whose failure is [RecipeAiPictureResult.failed].
  Future<RecipeAiPictureResult> run(String recipeId) async {
    PreparedMeal? latest;
    // Reads it from the server and writes nothing.
    await _templates.update(recipeId, (current) {
      latest = current;
      return null;
    });
    final recipe = latest;
    if (recipe == null) return RecipeAiPictureResult.notThereYet;
    if (recipe.imageAssetId != null || recipe.imageUrl != null) {
      return RecipeAiPictureResult.done;
    }
    // A picture that was paid for and never linked is found by its file.
    if (await _covers.loadCoverUrl(recipeId) case final url?) {
      await _keep(recipeId, url);
      return RecipeAiPictureResult.done;
    }
    switch (await _ledger.claim(recipeId, _clock())) {
      case RecipeAiPictureRefused():
        return RecipeAiPictureResult.done;
      case RecipeAiPictureMade(:final url):
        await _pictures.setAiPicture(recipeId, url);
        return RecipeAiPictureResult.done;
      case RecipeAiPictureClaimed():
    }
    final String url;
    try {
      url = await _makeCover(recipe);
    } on Object catch (error, stackTrace) {
      log(
        'Making the picture of the recipe $recipeId failed.',
        name: 'RecipeAiPictureService',
        error: error,
        stackTrace: stackTrace,
      );
      return RecipeAiPictureResult.failed;
    }
    await _keep(recipeId, url);
    return RecipeAiPictureResult.made;
  }

  /// Pays for the picture of [recipe], once, and stores its file.
  Future<String> _makeCover(PreparedMeal recipe) async {
    var picture = await _images.generate(
      recipePicturePrompt(
        lines: recipe.recipeIngredients,
        steps: recipe.recipeInstructions,
      ),
    );
    if (picture.length > maxPreparedMealImageBytes) {
      picture = await optimizePreparedMealImageBytes(picture);
    }
    return await _covers.saveCover(recipeId: recipe.id, bytes: picture);
  }

  Future<void> _keep(String recipeId, String url) async {
    await _ledger.saveUrl(recipeId, url);
    await _pictures.setAiPicture(recipeId, url);
  }
}
