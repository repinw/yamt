import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/local_image_store.dart';
import 'package:yamt/core/data/local_image_store_provider.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/cookbook_new/application/recipe_draft_service.dart';
import 'package:yamt/features/inventory/data/'
    'prepared_meal_template_repository.dart';

import '../../../helpers/fake_prepared_meal_template_repository.dart';
import '../../../support/prepared_meal_test_data.dart';

class _NoImages implements LocalImageStore {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  test('an edit of a pinned recipe keeps the pin', () async {
    final pinned = preparedMealTestData(id: 'soup').copyWith(
      name: 'Soup',
      recipeIngredients: const ['200 g Mehl'],
      recipeInstructions: const ['Mischen'],
      pinned: true,
    );
    final templates = FakePreparedMealTemplateRepository(templates: [pinned]);
    final container = ProviderContainer(
      overrides: [
        clockProvider.overrideWithValue(() => DateTime.utc(2026, 12, 24)),
        preparedMealTemplateRepositoryProvider.overrideWithValue(templates),
        localImageStoreProvider.overrideWithValue(_NoImages()),
      ],
    );
    addTearDown(container.dispose);

    await container
        .read(recipeDraftServiceProvider)
        .saveNameAndPhoto('soup', name: 'Stew');

    expect(templates.templates.single.name, 'Stew');
    expect(templates.templates.single.isPinned, isTrue);
  });
}
