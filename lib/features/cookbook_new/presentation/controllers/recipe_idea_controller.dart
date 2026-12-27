import 'dart:async';
import 'dart:developer' show log;
import 'dart:typed_data';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/ai_chef/data/ai_chef_image_generator.dart';
import 'package:yamt/features/ai_chef/data/ai_chef_repository.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_assignments_controller.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_view_builder.dart';
import 'package:yamt/features/cookbook_new/presentation/models/recipe_view.dart';
import 'package:yamt/features/inventory/application/prepared_meal_template_writer.dart';
import 'package:yamt/features/inventory/application/recipe_picture_service.dart';
import 'package:yamt/features/inventory/data/prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';
import 'package:yamt/features/recipes/application/template_ingredient_parser.dart';
import 'package:yamt/features/recipes/data/recipe_ai_picture_repository.dart';

part 'recipe_idea_controller.g.dart';

/// The picture of the recipe [idea], which comes after its text, and saving
/// the idea to the Kochbuch.
///
/// A picture that fails is not asked for again: every try is a paid call,
/// and the recipe is fine without one. Its generator depends on nothing that
/// changes, so the picture is asked for once per idea.
@Riverpod(retry: _noRetry)
class RecipeIdeaController extends _$RecipeIdeaController {
  Future<PreparedMeal?>? _saving;

  @override
  Future<Uint8List> build(AiChefRecipeIdea idea) =>
      ref.watch(aiChefImageGeneratorProvider).generate(idea.imagePrompt);

  /// Saves the idea as a new recipe of the Kochbuch, with its estimate, and
  /// returns it; `null` when saving failed. A call while a save runs, or
  /// after one succeeded, gets that save: the idea becomes one recipe. The
  /// picture is not waited for: it goes onto the saved recipe when it comes,
  /// also after the window closed.
  Future<PreparedMeal?> save() => _saving ??= _save().then((saved) {
    if (saved == null) _saving = null;
    return saved;
  });

  Future<PreparedMeal?> _save() async {
    final templates = ref.read(preparedMealTemplateRepositoryProvider);
    final covers = ref.read(aiChefRepositoryProvider);
    final writer = ref.read(preparedMealTemplateWriterProvider);
    final aiPictures = ref.read(recipeAiPictureRepositoryProvider);
    final pictures = ref.read(recipePictureServiceProvider);
    final now = ref.read(clockProvider)();
    final link = ref.keepAlive();
    final PreparedMeal saved;
    try {
      final recipeId = const Uuid().v4();
      // The try of its picture is queued before the recipe: a phone that sees
      // the recipe sees the try and pays for no second picture.
      await aiPictures.startSaved(recipeId, now);
      saved = await writer.addFromMeal(idea.recipe, id: recipeId);
    } on Object catch (error, stackTrace) {
      log(
        'Saving the recipe idea failed.',
        name: 'RecipeIdeaController',
        error: error,
        stackTrace: stackTrace,
      );
      link.close();
      return null;
    }
    ref
        .read(recipeAssignmentsControllerProvider.notifier)
        .assignSaved(saved.id)
        .ignore();
    unawaited(
      _addPicture(
        saved.id,
        templates: templates,
        covers: covers,
        aiPictures: aiPictures,
        pictures: pictures,
      ).whenComplete(link.close),
    );
    return saved;
  }

  // Stores the picture once it is there and puts it on the saved recipe
  // [recipeId]. Nothing is stored when the recipe is gone by then, as after
  // "Rückgängig". A failure leaves the recipe without a picture.
  Future<void> _addPicture(
    String recipeId, {
    required PreparedMealTemplateRepository templates,
    required FirebaseAiChefRepository covers,
    required RecipeAiPictureRepository aiPictures,
    required RecipePictureService pictures,
  }) async {
    bool has(List<PreparedMeal> all) =>
        all.any((template) => template.id == recipeId);
    try {
      // The save commits in the background, so the recipe shows a moment
      // after it returned. Wait for it; only then "not there" means gone.
      await _appeared(templates.watchAll(), has);
      final bytes = await future;
      if (!has(await templates.readAll())) {
        return;
      }
      final url = await covers.saveCover(recipeId: recipeId, bytes: bytes);
      await aiPictures.saveUrl(recipeId, url);
      await pictures.setAiPicture(recipeId, url);
    } on Object catch (error, stackTrace) {
      log(
        'Adding the picture to the recipe idea failed.',
        name: 'RecipeIdeaController',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}

/// The recipe of [idea] as the recipe page shows it, for its own portions,
/// without any Vorrat item: an idea claims nothing about the Vorrat
/// ([buildRecipeView]).
@riverpod
RecipeView recipeIdeaView(Ref ref, AiChefRecipeIdea idea, String localeCode) =>
    buildRecipeView(
      recipeId: idea.recipe.id,
      templates: AsyncData([idea.recipe]),
      items: const AsyncData([]),
      parser: ref.watch(templateIngredientParserProvider),
      localeCode: localeCode,
      portions: null,
    ).requireValue!;

Duration? _noRetry(int retryCount, Object error) => null;

// Completes once [templates] emit a list that [has] the recipe; throws a
// [TimeoutException] when none did within [_appearTimeout] in total, a
// [StateError] when the stream ends without it, or the stream's error. The
// subscription ends either way.
Future<void> _appeared(
  Stream<List<PreparedMeal>> templates,
  bool Function(List<PreparedMeal>) has,
) async {
  final appeared = Completer<void>();
  final subscription = templates.listen(
    (all) {
      if (has(all) && !appeared.isCompleted) appeared.complete();
    },
    onError: (Object error, StackTrace stackTrace) {
      if (!appeared.isCompleted) appeared.completeError(error, stackTrace);
    },
    onDone: () {
      if (!appeared.isCompleted) {
        appeared.completeError(StateError('The recipes ended without it'));
      }
    },
  );
  try {
    await appeared.future.timeout(_appearTimeout);
  } finally {
    await subscription.cancel();
  }
}

const _appearTimeout = Duration(seconds: 30);
