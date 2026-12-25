import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/local_image_asset_ref.dart';
import 'package:yamt/core/data/local_image_store.dart';
import 'package:yamt/core/data/local_image_store_provider.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/cookbook_new/application/recipe_draft_service.dart';
import 'package:yamt/features/cookbook_new/domain/recipe_editor_draft.dart';
import 'package:yamt/features/inventory/data/'
    'prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';

import '../../../helpers/fake_prepared_meal_template_repository.dart';

final _now = DateTime.utc(2026, 12, 4, 12);

class _FakeImageStore implements LocalImageStore {
  final saved = <LocalImageRef, Uint8List>{};

  @override
  Future<void> saveBytes({
    required LocalImageRef imageRef,
    required Uint8List bytes,
  }) async => saved[imageRef] = bytes;

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

({
  RecipeDraftService service,
  FakePreparedMealTemplateRepository templates,
  _FakeImageStore images,
})
_setup({List<PreparedMeal> recipes = const []}) {
  final templates = FakePreparedMealTemplateRepository(templates: recipes);
  final images = _FakeImageStore();
  final container = ProviderContainer(
    overrides: [
      clockProvider.overrideWithValue(() => _now),
      preparedMealTemplateRepositoryProvider.overrideWithValue(templates),
      localImageStoreProvider.overrideWithValue(images),
    ],
  );
  addTearDown(container.dispose);
  return (
    service: container.read(recipeDraftServiceProvider),
    templates: templates,
    images: images,
  );
}

RecipeEditorDraft _newDraft() =>
    const RecipeEditorDraft(portions: 3)
        .copyWith(name: '  Suppe ')
        .withAddedLines(.ingredients, [' 200 g Mehl ', 'Salz'])
        .withAddedLines(.steps, ['Mischen']);

void main() {
  group('save a new recipe', () {
    test('writes a trimmed recipe and returns its id', () async {
      final setup = _setup();

      final id = await setup.service.save(_newDraft());

      final saved = setup.templates.templates.single;
      expect(saved.id, id);
      expect(saved.id, isNotEmpty);
      expect(saved.name, 'Suppe');
      expect(saved.recipeIngredients, ['200 g Mehl', 'Salz']);
      expect(saved.recipeInstructions, ['Mischen']);
      expect(saved.totalPortions, 3);
      expect(saved.remainingPortions, 3);
      expect(saved.createdAt, _now);
      expect(saved.imageAssetId, isNull);
      expect(setup.images.saved, isEmpty);
    });

    test('stores the picked photo and links it', () async {
      final setup = _setup();
      final bytes = Uint8List.fromList([9, 8, 7]);

      final id = await setup.service.save(_newDraft().copyWith(photo: bytes));

      final saved = setup.templates.templates.single;
      expect(saved.id, id);
      expect(saved.imageAssetId, isNotNull);
      expect(setup.images.saved, {
        localImageAssetRef(saved.imageAssetId!): bytes,
      });
    });

    test('keeps the link of the page it came from', () async {
      final setup = _setup();

      await setup.service.save(
        _newDraft().copyWith(recipeUrl: 'https://example.com/suppe'),
      );

      expect(
        setup.templates.templates.single.recipeUrl,
        'https://example.com/suppe',
      );
    });

    test('throws when the write fails and saves nothing', () async {
      final setup = _setup();
      setup.templates.failWrites = true;

      await expectLater(setup.service.save(_newDraft()), throwsStateError);

      expect(setup.templates.templates, isEmpty);
    });
  });
}
