import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';
import 'package:yamt/core/provider/firebase_storage_provider.dart';
import 'package:yamt/features/household/application/household_data_scope.dart';

part 'recipe_photo_repository.g.dart';

const _uuid = Uuid();
const _timeout = Duration(seconds: 30);

/// The recipe photo repository of the active household.
@riverpod
RecipePhotoRepository recipePhotoRepository(Ref ref) => RecipePhotoRepository(
  storage: ref.watch(firebaseStorageProvider),
  householdId: ref.watch(householdDataScopeProvider)?.householdId,
);

/// Stores the photos the cook takes of recipes. Each one is a new file next
/// to the AI picture `cover.jpg` of the recipe, so neither replaces the
/// other.
class RecipePhotoRepository {
  /// Creates the repository; both are `null` while signed out or without a
  /// household key.
  const new({required this._storage, required this._householdId});

  final FirebaseStorage? _storage;
  final String? _householdId;

  /// Uploads [bytes] as a photo of the recipe [recipeId] and returns its
  /// link. Throws a [StateError] when signed out, and the upload's error when
  /// it fails or takes too long, as it does offline.
  Future<String> upload({
    required String recipeId,
    required Uint8List bytes,
  }) async {
    final storage = _storage;
    final householdId = _householdId;
    if (storage == null || householdId == null) {
      throw StateError('No household key or storage for the recipe photo.');
    }
    final photo = storage.ref(
      'households/$householdId/recipes/$recipeId/images/'
      'photo-${_uuid.v4()}.jpg',
    );
    await _put(photo, bytes).timeout(_timeout);
    return await photo.getDownloadURL().timeout(_timeout);
  }

  Future<void> _put(Reference photo, Uint8List bytes) async {
    await photo.putData(bytes, SettableMetadata(contentType: 'image/jpeg'));
  }
}
