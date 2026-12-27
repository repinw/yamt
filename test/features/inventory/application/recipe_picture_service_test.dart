import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/application/recipe_picture_service.dart';
import 'package:yamt/features/inventory/data/recipe_photo_repository.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';

import '../../../helpers/fake_prepared_meal_repository.dart';
import '../../../helpers/fake_prepared_meal_template_repository.dart';
import '../../../support/prepared_meal_test_data.dart';
import '../../recipes/last_cook/last_cook_harness.dart';

const _url = 'https://example.test/households/h1/recipes/r1/images/cover.jpg';

PreparedMeal _recipe({String? imageUrl, String? imageAssetId}) =>
    preparedMealTestData(
      id: 'r1',
      imageAssetId: imageAssetId,
    ).copyWith(imageUrl: imageUrl);

PreparedMeal _meal(String id, {String? imageUrl, String? imageAssetId}) =>
    preparedMealTestData(
      id: id,
      imageAssetId: imageAssetId,
    ).copyWith(imageUrl: imageUrl);

void main() {
  late LastCookHarness cooks;
  late FakePreparedMealTemplateRepository templates;
  late FakePreparedMealRepository meals;

  setUp(() async {
    cooks = await LastCookHarness.open();
  });

  RecipePictureService service() => RecipePictureService(
    templates: templates,
    lastCooks: cooks.repository,
    meals: meals,
    photos: const RecipePhotoRepository(storage: null, householdId: null),
  );

  Future<void> cooked(String recipeId, String cookingId, {String? version}) {
    final last = cooks.model(
      recipeId,
      versionId: version,
      cookedAt: DateTime.utc(2026, 12),
      cookingId: cookingId,
    );
    return cooks.save(last);
  }

  test('a recipe without a picture gets the AI picture', () async {
    templates = FakePreparedMealTemplateRepository(templates: [_recipe()]);
    meals = FakePreparedMealRepository();

    await service().setAiPicture('r1', _url);

    expect(templates.templates.single.imageUrl, _url);
  });

  test('an own photo stays, and so do the meals of its cookings', () async {
    templates = FakePreparedMealTemplateRepository(
      templates: [_recipe(imageUrl: 'https://example.test/own.jpg')],
    );
    meals = FakePreparedMealRepository(meals: [_meal('c1-m')]);
    await cooked('r1', 'c1');

    await service().setAiPicture('r1', _url);

    expect(templates.templates.single.imageUrl, 'https://example.test/own.jpg');
    expect(meals.meals.single.imageUrl, isNull);
  });

  test('a local photo stays', () async {
    templates = FakePreparedMealTemplateRepository(
      templates: [_recipe(imageAssetId: 'asset-1')],
    );
    meals = FakePreparedMealRepository();

    await service().setAiPicture('r1', _url);

    expect(templates.templates.single.imageUrl, isNull);
  });

  test(
    'meals of the last cookings without a picture get it, others stay',
    () async {
      templates = FakePreparedMealTemplateRepository(templates: [_recipe()]);
      meals = FakePreparedMealRepository(
        meals: [
          _meal('c1-m'),
          _meal('c2-m', imageUrl: 'https://example.test/meal.jpg'),
          _meal('c3-m', imageAssetId: 'asset-3'),
          _meal('other-m'),
        ],
      );
      await cooked('r1', 'c1');
      await cooked('r1', 'c2', version: 'v2');
      await cooked('r1', 'c3', version: 'v3');

      await service().setAiPicture('r1', _url);

      PreparedMeal meal(String id) =>
          meals.meals.firstWhere((candidate) => candidate.id == id);
      expect(meal('c1-m').imageUrl, _url);
      expect(meal('c2-m').imageUrl, 'https://example.test/meal.jpg');
      expect(meal('c3-m').imageUrl, isNull);
      expect(meal('other-m').imageUrl, isNull, reason: 'not of this recipe');
    },
  );

  test(
    'the same picture again changes nothing and still reaches the meals',
    () async {
      templates = FakePreparedMealTemplateRepository(
        templates: [_recipe(imageUrl: _url)],
      );
      meals = FakePreparedMealRepository(meals: [_meal('c1-m')]);
      await cooked('r1', 'c1');

      await service().setAiPicture('r1', _url);

      expect(templates.templates.single.imageUrl, _url);
      expect(meals.meals.single.imageUrl, _url);
    },
  );

  test('a recipe that is gone gives its meals no picture', () async {
    templates = FakePreparedMealTemplateRepository();
    meals = FakePreparedMealRepository(meals: [_meal('c1-m')]);
    await cooked('r1', 'c1');

    await service().setAiPicture('r1', _url);

    expect(meals.meals.single.imageUrl, isNull);
  });

  test('a failed write of the recipe throws', () async {
    templates = FakePreparedMealTemplateRepository(templates: [_recipe()])
      ..failWrites = true;
    meals = FakePreparedMealRepository();

    await expectLater(service().setAiPicture('r1', _url), throwsStateError);
  });
}
