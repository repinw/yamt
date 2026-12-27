import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/'
    'cookbook_controller.dart';
import 'package:yamt/features/inventory/data/'
    'prepared_meal_template_repository.dart';

import '../../../../helpers/fake_prepared_meal_template_repository.dart';
import '../../../../support/prepared_meal_test_data.dart';

void main() {
  final recipe = preparedMealTestData(id: 'soup').copyWith(name: 'Soup');

  ({ProviderContainer container, FakePreparedMealTemplateRepository repo})
  start() {
    final repo = FakePreparedMealTemplateRepository(templates: [recipe]);
    final container = ProviderContainer(
      overrides: [
        preparedMealTemplateRepositoryProvider.overrideWithValue(repo),
      ],
    );
    addTearDown(container.dispose);
    return (container: container, repo: repo);
  }

  CookbookController controller(ProviderContainer container) =>
      container.read(cookbookControllerProvider.notifier);

  test('pins and unpins the recipe and answers true', () async {
    final (:container, :repo) = start();

    expect(await controller(container).setPinned(recipe, pinned: true), isTrue);
    expect(repo.templates.single.isPinned, isTrue);

    expect(
      await controller(container)
          .setPinned(repo.templates.single, pinned: false),
      isTrue,
    );
    expect(repo.templates.single.isPinned, isFalse);
  });

  test('a failing write answers false and keeps the recipe unpinned', () async {
    final (:container, :repo) = start();
    repo.failWrites = true;

    expect(
      await controller(container).setPinned(recipe, pinned: true),
      isFalse,
    );
    expect(repo.templates.single.isPinned, isFalse);
  });
}
