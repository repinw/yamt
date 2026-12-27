import 'dart:developer' show log;
import 'dart:typed_data';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:yamt/features/inventory/application/recipe_picture_service.dart';
import 'package:yamt/features/inventory/data/prepared_meal_image_picker.dart';

part 'recipe_photo_controller.g.dart';

const _logName = 'RecipePhotoController';

/// Where the photo of the recipe photo card stands.
enum RecipePhotoStatus {
  /// The card asks for a photo.
  asking,

  /// The photo is being saved.
  saving,

  /// The photo is the picture of the recipe now.
  saved,

  /// The photo could not be saved; it is kept for another try.
  saveFailed,

  /// No photo could be taken.
  pickFailed,
}

/// Takes a photo of the recipe [recipeId] and saves it as its picture.
@riverpod
class RecipePhotoController extends _$RecipePhotoController {
  Uint8List? _photo;

  @override
  RecipePhotoStatus build(String recipeId) => RecipePhotoStatus.asking;

  /// Whether this device can take a photo with a camera.
  bool canUseCamera() =>
      ref.read(preparedMealImagePickerProvider).supportsCamera;

  /// Takes a photo with the [camera] or from the files and saves it. A closed
  /// camera or gallery changes nothing.
  Future<void> addPhoto({required bool camera}) async {
    final picker = ref.read(preparedMealImagePickerProvider);
    // The camera and the upload go on while the card is off screen.
    final link = ref.keepAlive();
    try {
      final Uint8List? photo;
      try {
        photo = camera
            ? await picker.pickFromCamera()
            : await picker.pickFromFile();
      } on PreparedMealImagePickerException catch (error, stackTrace) {
        log(
          'Taking a recipe photo failed.',
          name: _logName,
          error: error,
          stackTrace: stackTrace,
        );
        if (ref.mounted) state = RecipePhotoStatus.pickFailed;
        return;
      }
      if (photo == null || !ref.mounted) return;
      _photo = photo;
      await _save(photo);
    } finally {
      link.close();
    }
  }

  /// Saves the photo again that could not be saved.
  Future<void> retry() async {
    final photo = _photo;
    if (photo == null) return;
    final link = ref.keepAlive();
    try {
      await _save(photo);
    } finally {
      link.close();
    }
  }

  Future<void> _save(Uint8List photo) async {
    final pictures = ref.read(recipePictureServiceProvider);
    state = RecipePhotoStatus.saving;
    var result = RecipePhotoStatus.saved;
    try {
      await pictures.saveOwnPhoto(recipeId, photo);
    } on Object catch (error, stackTrace) {
      log(
        'Saving a recipe photo failed.',
        name: _logName,
        error: error,
        stackTrace: stackTrace,
      );
      result = RecipePhotoStatus.saveFailed;
    }
    if (ref.mounted) state = result;
  }
}
