import 'package:cryptography/cryptography.dart' show SecretKey;
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:yamt/core/data/payload_cipher.dart';
import 'package:yamt/features/inventory/application/recipe_picture_service.dart';
import 'package:yamt/features/inventory/data/prepared_meal_repository.dart';
import 'package:yamt/features/inventory/data/prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/data/recipe_photo_repository.dart';
import 'package:yamt/features/recipes/data/recipe_ai_picture_repository.dart';
import 'package:yamt/features/recipes/data/recipe_last_cook_repository.dart';

import 'fake_prepared_meal_repository.dart';

/// The ledger of AI recipe pictures as a real repository over a fake
/// Firestore of the household "h1", with the picture service on top of it, for
/// tests of the Rezeptidee that save a recipe and let its picture come.
class FakeRecipePictureLedger {
  /// Creates the ledger; [templates] is the Kochbuch the picture lands in.
  new({
    required PreparedMealTemplateRepository templates,
    PreparedMealRepository? meals,
  }) {
    final scope = (
      householdId: 'h1',
      firestore: firestore,
      cipher: PayloadCipher(SecretKey(List.filled(32, 7))),
    );
    pictures = RecipeAiPictureRepository(scope: scope);
    service = RecipePictureService(
      templates: templates,
      lastCooks: RecipeLastCookRepository(scope: scope),
      meals: meals ?? FakePreparedMealRepository(),
      photos: const RecipePhotoRepository(storage: null, householdId: null),
    );
  }

  /// The database of the household.
  final firestore = FakeFirebaseFirestore();

  /// The ledger.
  late final RecipeAiPictureRepository pictures;

  /// The service that puts a picture onto a recipe.
  late final RecipePictureService service;

  /// The overrides that put the ledger in place of the real one.
  List<Override> get overrides => [
    recipeAiPictureRepositoryProvider.overrideWithValue(pictures),
    recipePictureServiceProvider.overrideWithValue(service),
  ];
}
