import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/provider/clock_provider.dart';
import 'package:yamt/features/inventory/data/prepared_meal_recipe_importer.dart';
import 'package:yamt/features/inventory/data/prepared_meal_template_repository.dart';
import 'package:yamt/features/meal_templates/presentation/controllers/meal_template_import_save_controller.dart';

import '../../../../helpers/fake_prepared_meal_template_repository.dart';
import '../../../../support/prepared_meal_test_data.dart';

void main() {
  final fixedNow = DateTime.utc(2026, 12, 9, 10);
  final stored = preparedMealTestData(id: 'stored', name: 'Stored');
  const recipe = PreparedMealRecipeImport(
    recipeUrl: 'https://example.com/rezepte/pasta',
    title: 'Pasta',
    servings: 2,
    ingredients: ['200 g Nudeln'],
    instructions: ['Kochen.'],
  );

  ({
    FakePreparedMealTemplateRepository repo,
    MealTemplateImportSaveController controller,
  })
  start() {
    final repo = FakePreparedMealTemplateRepository(templates: [stored]);
    final container = ProviderContainer(
      overrides: [
        preparedMealTemplateRepositoryProvider.overrideWithValue(repo),
        clockProvider.overrideWithValue(() => fixedNow),
      ],
    );
    addTearDown(container.dispose);
    final subscription = container.listen(
      mealTemplateImportSaveControllerProvider,
      (_, _) {},
    );
    addTearDown(subscription.close);
    return (
      repo: repo,
      controller: container.read(
        mealTemplateImportSaveControllerProvider.notifier,
      ),
    );
  }

  test('returns the id of the stored template, others untouched', () async {
    final (:repo, :controller) = start();

    final id = await controller.save(
      importedRecipe: recipe,
      name: ' Nudeln ',
      totalPortions: 3,
    );

    expect(id, isNotNull);
    expect(repo.templates, hasLength(2));
    expect(repo.templates, contains(stored));
    final saved = repo.templates.firstWhere((template) => template.id == id);
    expect(saved.name, 'Nudeln');
    expect(saved.totalPortions, 3);
    expect(saved.createdAt, fixedNow);
  });

  test('a failing write returns null and keeps the stored list', () async {
    final (:repo, :controller) = start();
    repo.failWrites = true;

    final id = await controller.save(
      importedRecipe: recipe,
      name: '',
      totalPortions: null,
    );

    expect(id, isNull);
    expect(repo.templates, [stored]);
  });

  test('a recipe without name, title and readable url is null', () async {
    final (:repo, :controller) = start();

    final id = await controller.save(
      importedRecipe: const PreparedMealRecipeImport(
        recipeUrl: 'http://[',
        title: ' ',
        servings: 2,
        ingredients: ['Salz'],
      ),
      name: '',
      totalPortions: null,
    );

    expect(id, isNull);
    expect(repo.writeCount, 0);
    expect(repo.templates, [stored]);
  });
}
