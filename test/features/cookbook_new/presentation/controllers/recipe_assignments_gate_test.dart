import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yamt/core/data/app_version_config_repository.dart';
import 'package:yamt/core/domain/app_update_status.dart';
import 'package:yamt/features/cookbook_new/application/recipe_assignment_service.dart';
import 'package:yamt/features/cookbook_new/data/recipe_assignment_repository.dart';
import 'package:yamt/features/cookbook_new/presentation/controllers/recipe_assignments_controller.dart';
import 'package:yamt/features/inventory/data/prepared_meal_template_repository.dart';
import 'package:yamt/features/inventory/domain/prepared_meal.dart';

import '../../../../helpers/fake_prepared_meal_template_repository.dart';
import '../../../../helpers/fake_recipe_assignment_client.dart';

PreparedMeal _recipe(String id) => PreparedMeal(
  id: id,
  name: 'Rezept $id',
  totalPortions: 2,
  remainingPortions: 2,
  totalKcal: 0,
  totalProtein: 0,
  totalCarbs: 0,
  totalFat: 0,
  createdAt: DateTime.utc(2026, 11),
  updatedAt: DateTime.utc(2026, 11),
  components: const [],
  recipeIngredients: const ['1 Zwiebel'],
  recipeInstructions: const ['Schneiden.'],
);

Future<void> _until(bool Function() condition) async {
  for (var i = 0; i < 400 && !condition(); i += 1) {
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
  expect(condition(), isTrue);
}

Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 80));

({
  ProviderContainer container,
  FakePreparedMealTemplateRepository templates,
  FakeRecipeAssignmentClient client,
  StreamController<AppUpdateStatus> status,
})
_setup(List<PreparedMeal> recipes) {
  final templates = FakePreparedMealTemplateRepository(templates: recipes);
  final client = FakeRecipeAssignmentClient();
  final status = StreamController<AppUpdateStatus>();
  addTearDown(status.close);
  final container = ProviderContainer(
    overrides: [
      preparedMealTemplateRepositoryProvider.overrideWithValue(templates),
      recipeAssignmentTemplateClientProvider.overrideWithValue(client.request),
      appUpdateStatusProvider.overrideWith((ref) => status.stream),
    ],
  );
  addTearDown(container.dispose);
  container.listen(recipeAssignmentsControllerProvider, (_, _) {});
  return (
    container: container,
    templates: templates,
    client: client,
    status: status,
  );
}

void main() {
  group('the sweep waits for the update status', () {
    test('does not start while the status has no value', () async {
      final s = _setup([_recipe('a')]);

      await _settle();

      expect(s.client.calls, 0);
    });

    test('starts when the status turns up to date', () async {
      final s = _setup([_recipe('a')]);
      await _settle();

      s.status.add(const AppUpToDate());

      await _until(() => s.client.calls == 1);
    });

    test('does not start when the status failed', () async {
      final s = _setup([_recipe('a')]);

      s.status.addError(StateError('offline'));
      await _settle();

      expect(s.client.calls, 0);
    });

    test('does not start while an update is required, and starts when it '
        'is not', () async {
      final s = _setup([_recipe('a')]);

      s.status.add(const AppUpdateRequired());
      await _settle();
      expect(s.client.calls, 0);

      s.status.add(const AppUpToDate());
      await _until(() => s.client.calls == 1);
    });

    test('stops starting new asks when an update becomes required', () async {
      final s = _setup([_recipe('a')]);
      s.status.add(const AppUpToDate());
      await _until(() => s.client.calls == 1);
      await _until(
        () => s.templates.templates.single.recipeAiAssignment != null,
      );

      s.status.add(const AppUpdateRequired());
      await s.templates.save(_recipe('b'));
      await _settle();

      expect(s.client.calls, 1);
    });

    test('assignSaved works while the status has no value', () async {
      final s = _setup([_recipe('a')]);
      await _settle();

      await s.container
          .read(recipeAssignmentsControllerProvider.notifier)
          .assignSaved('a');

      expect(s.client.calls, 1);
      expect(s.templates.templates.single.recipeAiAssignment, isNotNull);
    });

    test('assignSaved returns quietly when the controller is disposed '
        'while it waits for the recipe', () async {
      final s = _setup(const []);
      final controller = s.container.read(
        recipeAssignmentsControllerProvider.notifier,
      );
      await _settle();

      final done = controller.assignSaved('a');
      await _settle();
      s.container.dispose();

      await done;
      expect(s.client.calls, 0);
    });

    test('the sweep reads no recipe list again', () async {
      final s = _setup([_recipe('a'), _recipe('b')]);
      s.status.add(const AppUpToDate());

      await _until(
        () => s.templates.templates.every((r) => r.recipeAiAssignment != null),
      );
      await _settle();

      expect(s.templates.readAllCount, 0);
    });
  });

  group('RecipeAssignmentService.assignRecipe', () {
    test('assigns the given recipe without reading the recipe list', () async {
      final templates = FakePreparedMealTemplateRepository(
        templates: [_recipe('a')],
      );
      final client = FakeRecipeAssignmentClient();
      final container = ProviderContainer(
        overrides: [
          preparedMealTemplateRepositoryProvider.overrideWithValue(templates),
          recipeAssignmentTemplateClientProvider.overrideWithValue(
            client.request,
          ),
        ],
      );
      addTearDown(container.dispose);

      final done = await container
          .read(recipeAssignmentServiceProvider)
          .assignRecipe(_recipe('a'));

      expect(done, isTrue);
      expect(client.calls, 1);
      expect(templates.readAllCount, 0);
      expect(templates.templates.single.recipeAiAssignment, isNotNull);
    });

    test('saves nothing and returns false when the saved recipe changed '
        'meanwhile', () async {
      final templates = FakePreparedMealTemplateRepository(
        templates: [
          _recipe('a').copyWith(recipeIngredients: ['2 Zwiebeln']),
        ],
      );
      final client = FakeRecipeAssignmentClient();
      final container = ProviderContainer(
        overrides: [
          preparedMealTemplateRepositoryProvider.overrideWithValue(templates),
          recipeAssignmentTemplateClientProvider.overrideWithValue(
            client.request,
          ),
        ],
      );
      addTearDown(container.dispose);

      // The caller still knows the old line.
      final done = await container
          .read(recipeAssignmentServiceProvider)
          .assignRecipe(_recipe('a'));

      expect(done, isFalse);
      expect(templates.templates.single.recipeAiAssignment, isNull);
    });
  });
}
