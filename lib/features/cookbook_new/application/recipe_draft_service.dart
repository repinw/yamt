import 'package:collection/collection.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';
import 'package:yamt/core/data/local_image_asset_ref.dart';
import 'package:yamt/core/data/local_image_store.dart';
import 'package:yamt/core/data/local_image_store_provider.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_editor_draft.dart';
import 'package:yamt/features/inventory/application/'
    'prepared_meal_template_writer.dart';
import 'package:yamt/features/inventory/data/'
    'prepared_meal_template_repository.dart';

part 'recipe_draft_service.g.dart';

/// Recipe draft service.
@riverpod
RecipeDraftService recipeDraftService(Ref ref) => RecipeDraftService(
  writer: ref.watch(preparedMealTemplateWriterProvider),
  templates: ref.watch(preparedMealTemplateRepositoryProvider),
  images: ref.watch(localImageStoreProvider),
  clock: ref.watch(clockProvider),
);

/// Writes what the recipe editor holds into the Kochbuch: the picked photo
/// and the new recipe, or the changes onto the saved one.
class RecipeDraftService {
  /// Creates the service.
  const new({
    required this._writer,
    required this._templates,
    required this._images,
    required this._clock,
  });

  static const _uuid = Uuid();

  final PreparedMealTemplateWriter _writer;
  final PreparedMealTemplateRepository _templates;
  final LocalImageStore _images;
  final DateTime Function() _clock;

  /// Saves [draft]: a new recipe, or its changes onto the saved recipe as it
  /// is now, with everything the editor does not show. Returns the recipe's
  /// id. Throws when the recipe is gone or was not saved.
  Future<String> save(RecipeEditorDraft draft) async {
    final now = _clock();
    final imageAssetId = await _savePhoto(draft);
    final original = draft.original;
    if (original == null) {
      final template = await _writer.addFromMeal(
        draft.newRecipe(now: now, imageAssetId: imageAssetId),
      );
      return template.id;
    }
    // The latest recipe: an estimate or a cook's choices may have arrived
    // since the editor opened.
    final latest = (await _templates.readAll()).firstWhereOrNull(
      (t) => t.id == original.id,
    );
    if (latest == null) {
      throw StateError('The recipe is gone.');
    }
    final saved = await _templates.save(
      draft.editedRecipe(latest, now: now, imageAssetId: imageAssetId),
    );
    if (!saved) {
      throw StateError('The recipe was not saved.');
    }
    return original.id;
  }

  /// Stores the picked photo and returns its asset id, or `null` without
  /// one.
  Future<String?> _savePhoto(RecipeEditorDraft draft) async {
    final photo = draft.photo;
    if (photo == null) {
      return null;
    }
    final imageAssetId = _uuid.v4();
    await _images.saveBytes(
      imageRef: localImageAssetRef(imageAssetId),
      bytes: photo,
    );
    return imageAssetId;
  }
}
