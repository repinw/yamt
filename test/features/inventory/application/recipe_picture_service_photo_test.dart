import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/inventory/application/recipe_picture_service.dart';
import 'package:yamt/features/inventory/data/recipe_photo_repository.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';

import '../../../helpers/fake_firebase_storage.dart';
import '../../../helpers/fake_prepared_meal_repository.dart';
import '../../../helpers/fake_prepared_meal_template_repository.dart';
import '../../../support/prepared_meal_test_data.dart';
import '../../recipes/last_cook/last_cook_harness.dart';

const _aiUrl = 'https://example.test/households/h1/recipes/r1/images/cover.jpg';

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
  late FakeFirebaseStorage storage;
  final bytes = Uint8List.fromList([1, 2, 3]);

  setUp(() async {
    cooks = await LastCookHarness.open();
    storage = FakeFirebaseStorage();
  });

  RecipePictureService service() => RecipePictureService(
    templates: templates,
    lastCooks: cooks.repository,
    meals: meals,
    photos: RecipePhotoRepository(storage: storage, householdId: 'h1'),
  );

  Future<void> cooked(String cookingId, {String? version}) => cooks.save(
    cooks.model(
      'r1',
      versionId: version,
      cookedAt: DateTime.utc(2026, 12),
      cookingId: cookingId,
    ),
  );

  PreparedMeal meal(String id) =>
      meals.meals.firstWhere((candidate) => candidate.id == id);

  group('saveOwnPhoto', () {
    test('uploads next to the cover and never as the cover; recipe and the '
        'meals of its cookings show it', () async {
      templates = FakePreparedMealTemplateRepository(templates: [_recipe()]);
      meals = FakePreparedMealRepository(
        meals: [_meal('c1-m'), _meal('c2-m'), _meal('other-m')],
      );
      await cooked('c1');
      await cooked('c2', version: 'v2');

      await service().saveOwnPhoto('r1', bytes);

      final path = storage.uploads.single;
      expect(path, startsWith('households/h1/recipes/r1/images/photo-'));
      expect(path, isNot(endsWith('cover.jpg')));
      final url = templates.templates.single.imageUrl;
      expect(url, 'https://example.test/$path');
      expect(meal('c1-m').imageUrl, url);
      expect(meal('c2-m').imageUrl, url);
      expect(meal('other-m').imageUrl, isNull);
    });

    test('an own photo replaces the AI picture, on the meals too', () async {
      templates = FakePreparedMealTemplateRepository(
        templates: [_recipe(imageUrl: _aiUrl)],
      );
      meals = FakePreparedMealRepository(
        meals: [_meal('c1-m', imageUrl: _aiUrl)],
      );
      await cooked('c1');

      await service().saveOwnPhoto('r1', bytes);

      final url = templates.templates.single.imageUrl;
      expect(url, isNot(_aiUrl));
      expect(meal('c1-m').imageUrl, url);
    });

    test('a meal that the photo comes from keeps its own', () async {
      templates = FakePreparedMealTemplateRepository(templates: [_recipe()]);
      meals = FakePreparedMealRepository(
        meals: [_meal('c1-m', imageAssetId: 'asset-1')],
      );
      await cooked('c1');

      await service().saveOwnPhoto('r1', bytes, sourceMealId: 'c1-m');

      expect(meal('c1-m').imageAssetId, 'asset-1');
      expect(meal('c1-m').imageUrl, isNull);
      expect(templates.templates.single.imageUrl, isNotNull);
    });

    test('with replacesAssetId the recipe gets the link while it still shows '
        'that local photo', () async {
      templates = FakePreparedMealTemplateRepository(
        templates: [_recipe(imageAssetId: 'asset-1')],
      );
      meals = FakePreparedMealRepository();

      await service().saveOwnPhoto('r1', bytes, replacesAssetId: 'asset-1');

      final recipe = templates.templates.single;
      expect(recipe.imageUrl, isNotNull);
      expect(recipe.imageAssetId, 'asset-1', reason: 'the local photo stays');
    });

    test('with replacesAssetId the recipe is left alone once another photo '
        'is on it', () async {
      templates = FakePreparedMealTemplateRepository(
        templates: [_recipe(imageAssetId: 'asset-2')],
      );
      meals = FakePreparedMealRepository(meals: [_meal('c1-m')]);
      await cooked('c1');

      await service().saveOwnPhoto('r1', bytes, replacesAssetId: 'asset-1');

      expect(templates.templates.single.imageUrl, isNull);
      expect(meal('c1-m').imageUrl, isNull);
    });

    test('a failed upload throws and changes nothing', () async {
      templates = FakePreparedMealTemplateRepository(templates: [_recipe()]);
      meals = FakePreparedMealRepository(meals: [_meal('c1-m')]);
      await cooked('c1');
      storage.uploadError = Exception('offline');

      await expectLater(service().saveOwnPhoto('r1', bytes), throwsException);

      expect(templates.templates.single.imageUrl, isNull);
      expect(meal('c1-m').imageUrl, isNull);
    });

    test('a failed write of the recipe throws', () async {
      templates = FakePreparedMealTemplateRepository(templates: [_recipe()])
        ..failWrites = true;
      meals = FakePreparedMealRepository();

      await expectLater(service().saveOwnPhoto('r1', bytes), throwsA(anything));
    });

    test('a signed-out repository throws before anything is written', () async {
      templates = FakePreparedMealTemplateRepository(templates: [_recipe()]);
      meals = FakePreparedMealRepository();
      final signedOut = RecipePictureService(
        templates: templates,
        lastCooks: cooks.repository,
        meals: meals,
        photos: const RecipePhotoRepository(storage: null, householdId: null),
      );

      await expectLater(signedOut.saveOwnPhoto('r1', bytes), throwsStateError);
      expect(templates.templates.single.imageUrl, isNull);
    });
  });

  group('saveOwnPhotoOfMeal', () {
    test('the meal of a last cooking: its photo becomes the picture of the '
        'recipe, the meal keeps its own', () async {
      templates = FakePreparedMealTemplateRepository(templates: [_recipe()]);
      meals = FakePreparedMealRepository(
        meals: [
          _meal('c1-m', imageAssetId: 'asset-1'),
          _meal('c2-m'),
        ],
      );
      await cooked('c1');
      await cooked('c2', version: 'v2');

      await service().saveOwnPhotoOfMeal('c1-m', bytes);

      final url = templates.templates.single.imageUrl;
      expect(url, isNotNull);
      expect(meal('c1-m').imageAssetId, 'asset-1');
      expect(meal('c2-m').imageUrl, url);
    });

    test('a meal of an older cooking changes no recipe and uploads '
        'nothing', () async {
      templates = FakePreparedMealTemplateRepository(templates: [_recipe()]);
      meals = FakePreparedMealRepository(meals: [_meal('c1-m'), _meal('c2-m')]);
      await cooked('c1');
      // The next cooking of the same version takes the place of the first.
      await cooked('c2');

      await service().saveOwnPhotoOfMeal('c1-m', bytes);

      expect(storage.uploads, isEmpty);
      expect(templates.templates.single.imageUrl, isNull);
      expect(meal('c2-m').imageUrl, isNull);
    });

    test('a meal that no cooking knows changes nothing', () async {
      templates = FakePreparedMealTemplateRepository(templates: [_recipe()]);
      meals = FakePreparedMealRepository(meals: [_meal('free-m')]);

      await service().saveOwnPhotoOfMeal('free-m', bytes);

      expect(storage.uploads, isEmpty);
      expect(templates.templates.single.imageUrl, isNull);
    });
  });
}
