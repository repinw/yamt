import 'dart:async';
import 'dart:developer' show log;
import 'dart:typed_data';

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
import 'package:yamt/features/inventory/application/recipe_picture_service.dart';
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
  pictures: ref.watch(recipePictureServiceProvider),
);

/// Writes what the recipe editor holds into the Kochbuch, and the name and
/// photo of a saved recipe.
class RecipeDraftService {
  /// Creates the service.
  const new({
    required this._writer,
    required this._templates,
    required this._images,
    required this._clock,
    required this._pictures,
  });

  static const _uuid = Uuid();

  final PreparedMealTemplateWriter _writer;
  final PreparedMealTemplateRepository _templates;
  final LocalImageStore _images;
  final DateTime Function() _clock;
  final RecipePictureService _pictures;

  /// Saves [draft] as a new recipe and returns its id. Throws when it was not
  /// saved.
  ///
  /// A picked photo is kept on this phone, which works offline; its upload for
  /// the household runs on after the save returned, and a failure is only
  /// logged.
  Future<String> save(RecipeEditorDraft draft) async {
    final now = _clock();
    final imageAssetId = await _savePhoto(draft.photo);
    final template = await _writer.addFromMeal(
      draft.newRecipe(now: now, imageAssetId: imageAssetId),
    );
    _sharePhoto(template.id, draft.photo, imageAssetId);
    return template.id;
  }

  /// Writes [name] and the picked [photo] onto the saved recipe [recipeId],
  /// which every Fassung takes them from. Nothing else of the recipe changes.
  /// A picked photo is shared with the household as [save] does it. Throws
  /// when the recipe is gone or was not saved.
  Future<void> saveNameAndPhoto(
    String recipeId, {
    required String name,
    Uint8List? photo,
  }) async {
    final imageAssetId = await _savePhoto(photo);
    final latest = (await _templates.readAll()).firstWhereOrNull(
      (t) => t.id == recipeId,
    );
    if (latest == null) {
      throw StateError('The recipe is gone.');
    }
    final named = latest.copyWith(name: name, updatedAt: _clock());
    final saved = await _templates.save(
      imageAssetId == null
          ? named
          : named.copyWith(imageAssetId: imageAssetId, imageUrl: null),
    );
    if (!saved) {
      throw StateError('The recipe was not saved.');
    }
    _sharePhoto(recipeId, photo, imageAssetId);
  }

  void _sharePhoto(String recipeId, Uint8List? photo, String? imageAssetId) {
    if (photo == null) return;
    unawaited(
      _pictures
          .saveOwnPhoto(recipeId, photo, replacesAssetId: imageAssetId)
          .catchError(
            (Object error, StackTrace stackTrace) => log(
              'Uploading the photo of the recipe $recipeId failed.',
              name: 'RecipeDraftService',
              error: error,
              stackTrace: stackTrace,
            ),
          ),
    );
  }

  /// Stores the picked photo and returns its asset id, or `null` without
  /// one.
  Future<String?> _savePhoto(Uint8List? photo) async {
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
