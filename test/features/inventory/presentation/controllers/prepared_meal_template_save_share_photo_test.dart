// `PreparedMealTemplateSaveController.shareRecipePhoto`: the photo the cook
// gave a meal also becomes the picture of the recipe whose last cooking made
// the meal (FF3, diary RF1); a failure is only logged.
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/application/recipe_picture_service.dart';
import 'package:yamt/features/inventory/data/recipe_photo_repository.dart';
import 'package:yamt/features/inventory/presentation/controllers/prepared_meal_template_save_controller.dart';

import '../../../../helpers/fake_firebase_storage.dart';
import '../../../../helpers/fake_prepared_meal_repository.dart';
import '../../../../helpers/fake_prepared_meal_template_repository.dart';
import '../../../../support/prepared_meal_test_data.dart';
import '../../../recipes/last_cook/last_cook_harness.dart';

void main() {
  final bytes = Uint8List.fromList([1, 2, 3]);
  late LastCookHarness cooks;
  late FakePreparedMealTemplateRepository templates;
  late FakePreparedMealRepository meals;
  late FakeFirebaseStorage storage;

  setUp(() async {
    cooks = await LastCookHarness.open();
    storage = FakeFirebaseStorage();
    templates = FakePreparedMealTemplateRepository(
      templates: [preparedMealTestData(id: 'r1', name: 'Linsensuppe')],
    );
    meals = FakePreparedMealRepository(
      meals: [
        preparedMealTestData(id: 'c1-m'),
        preparedMealTestData(id: 'loose'),
      ],
    );
    await cooks.save(cooks.model('r1', cookedAt: DateTime.utc(2026, 12)));
  });

  PreparedMealTemplateSaveController controller() {
    final container = ProviderContainer(
      overrides: [
        recipePictureServiceProvider.overrideWithValue(
          RecipePictureService(
            templates: templates,
            lastCooks: cooks.repository,
            meals: meals,
            photos: RecipePhotoRepository(storage: storage, householdId: 'h1'),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    final subscription = container.listen(
      preparedMealTemplateSaveControllerProvider,
      (_, _) {},
    );
    addTearDown(subscription.close);
    return container.read(preparedMealTemplateSaveControllerProvider.notifier);
  }

  test('the photo of a meal that a last cooking made becomes the recipe '
      'picture', () async {
    await controller().shareRecipePhoto('c1-m', bytes);

    final recipe = templates.templates.single;
    expect(recipe.imageUrl, startsWith('https://example.test/households/h1/'));
    expect(storage.uploads, hasLength(1));
    expect(storage.contents[storage.uploads.single], bytes);
  });

  test('a meal that no last cooking made changes no recipe', () async {
    await controller().shareRecipePhoto('loose', bytes);

    expect(templates.templates.single.imageUrl, isNull);
    expect(storage.uploads, isEmpty);
  });

  test('a failing upload is swallowed: nothing throws, the recipe stays as it '
      'was', () async {
    storage.uploadError = StateError('no network');

    await expectLater(controller().shareRecipePhoto('c1-m', bytes), completes);

    expect(templates.templates.single.imageUrl, isNull);
  });
}
