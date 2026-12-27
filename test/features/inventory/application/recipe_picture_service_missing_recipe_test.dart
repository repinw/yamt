import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/application/recipe_picture_service.dart';
import 'package:yamt/features/inventory/data/recipe_photo_repository.dart';

import '../../../helpers/fake_firebase_storage.dart';
import '../../../helpers/fake_prepared_meal_repository.dart';
import '../../../helpers/fake_prepared_meal_template_repository.dart';
import '../../../support/prepared_meal_test_data.dart';
import '../../recipes/last_cook/last_cook_harness.dart';

void main() {
  final bytes = Uint8List.fromList([1, 2, 3]);

  Future<RecipePictureService> service(
    FakePreparedMealTemplateRepository t,
  ) async => RecipePictureService(
    templates: t,
    lastCooks: (await LastCookHarness.open()).repository,
    meals: FakePreparedMealRepository(),
    photos: RecipePhotoRepository(
      storage: FakeFirebaseStorage(),
      householdId: 'h1',
    ),
  );

  test('the recipe is not on the server: the photo is not saved, so it throws '
      'and the cook can retry', () async {
    final templates = FakePreparedMealTemplateRepository();

    await expectLater(
      (await service(templates)).saveOwnPhoto('r1', bytes),
      throwsA(anything),
    );
  });

  test('the recipe shows another photo now: a silent return', () async {
    final templates = FakePreparedMealTemplateRepository(
      templates: [preparedMealTestData(id: 'r1', imageAssetId: 'other-asset')],
    );

    await (await service(templates))
        .saveOwnPhoto('r1', bytes, replacesAssetId: 'old-asset');

    expect(templates.templates.single.imageUrl, isNull);
  });
}
